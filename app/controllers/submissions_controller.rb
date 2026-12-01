
class SubmissionsController < ApplicationController

  before_action :require_login

before_action :set_writing_task,
              only: [:start, :new, :create, :autosave, :finalize]

before_action :ensure_task_access,
              only: [:start, :new, :create, :autosave, :finalize]

before_action :set_submission,
              only: [:show, :approve, :reject]

before_action :require_admin,
              only: [:approve, :reject]

  # START A WRITING ASSIGNMENT

  def start


    already_submitted = current_user.submissions.find_by(
      writing_task: @writing_task,
      status: %w[pending reviewed]
    )

    if already_submitted
      redirect_to submissions_path,
                  alert: "You have already submitted this assignment."
      return
    end

    time_limit = @writing_task.time_limit_minutes.to_i

    if time_limit <= 0
      redirect_to writing_task_path(@writing_task),
                  alert: "This assignment does not have a valid time limit."
      return
    end

    @submission = current_user.submissions.find_or_initialize_by(
      writing_task: @writing_task,
      status: "draft"
    )

    @submission.content ||= ""

    unless @submission.started_at.present?
      @submission.started_at = Time.current
      @submission.deadline_at = @submission.started_at + time_limit.minutes
    end

    if @submission.save
      redirect_to new_writing_task_submission_path(
        @writing_task,
        submission_id: @submission.id
      )
    else
      redirect_to writing_task_path(@writing_task),
                  alert: "Unable to start your writing assignment."
    end
  end


  # SHOW THE WRITING EDITOR

  def new
    

    @submission = current_user.submissions.find_by!(
      id: params[:submission_id],
      writing_task: @writing_task,
      status: "draft"
    )
  end


  # CREATE A SUBMISSION

  def create
    

    @submission = current_user.submissions.new(submission_params)
    @submission.writing_task = @writing_task
    @submission.status = "pending"
    @submission.submitted_at = Time.current

    if @submission.save
      SubmissionMailer.submitted(@submission).deliver_later

      redirect_to submissions_path,
                  notice: "Your assignment has been submitted successfully. A confirmation email will be sent to your email address."
    else
      render :new, status: :unprocessable_entity
    end
  end


  # AUTOMATICALLY SAVE THE WRITING DRAFT

  def autosave
    

    @submission = current_user.submissions.find_by!(
      id: params[:id],
      writing_task: @writing_task
    )

    unless @submission.status == "draft"
      render json: { status: "already_submitted" },
             status: :unprocessable_entity
      return
    end

    @submission.content = submission_params[:content]

    if @submission.deadline_at.present? &&
       Time.current >= @submission.deadline_at

      @submission.status = "pending"
      @submission.submitted_at = Time.current
      @submission.auto_submitted = true

      if @submission.save(validate: false)
        SubmissionMailer.submitted(@submission).deliver_later

        render json: {
          status: "auto_submitted",
          message: "Your writing time has expired."
        }
      else
        render json: { status: "error" },
               status: :unprocessable_entity
      end

      return
    end

    if @submission.save
      render json: {
        status: "saved",
        saved_at: Time.current.iso8601
      }
    else
      render json: {
        status: "error",
        errors: @submission.errors.full_messages
      }, status: :unprocessable_entity
    end
  end


  # FINALISE A SUBMISSION

  def finalize
    

    @submission = current_user.submissions.find_by!(
      id: params[:id],
      writing_task: @writing_task
    )

    unless @submission.status == "draft"
      render json: {
        status: "already_submitted",
        message: "This assignment has already been submitted."
      }, status: :unprocessable_entity
      return
    end

    @submission.content = submission_params[:content]

    expired = @submission.deadline_at.present? &&
              Time.current >= @submission.deadline_at

    @submission.status = "pending"
    @submission.submitted_at = Time.current
    @submission.auto_submitted = expired

    saved = expired ? @submission.save(validate: false) : @submission.save

    if saved
      SubmissionMailer.submitted(@submission).deliver_later

      render json: {
        status: "submitted",
        auto_submitted: expired,
        message: "Your assignment has been submitted successfully."
      }
    else
      render json: {
        status: "error",
        errors: @submission.errors.full_messages
      }, status: :unprocessable_entity
    end
  end


  # ADMINISTRATOR APPROVES A SUBMISSION

  def approve
    unless @submission.status == "pending"
      redirect_to submission_path(@submission),
                  alert: "This submission has already been reviewed."
      return
    end

    if @submission.update(status: "reviewed")
      redirect_to submission_path(@submission),
                  notice: "Submission approved. $10 has been added to the writer's available earnings."
    else
      redirect_to submission_path(@submission),
                  alert: "Unable to approve this submission."
    end
  end


  # ADMINISTRATOR REJECTS A SUBMISSION

  def reject
    unless @submission.status == "pending"
      redirect_to submission_path(@submission),
                  alert: "This submission has already been reviewed."
      return
    end

    if @submission.update(status: "rejected")
      redirect_to submission_path(@submission),
                  notice: "Submission rejected. The pending earning has been removed from payable earnings."
    else
      redirect_to submission_path(@submission),
                  alert: "Unable to reject this submission."
    end
  end


  # LIST SUBMISSIONS

  def index
    if current_user.admin?
      @submissions = Submission.includes(
        :user,
        :writing_task
      ).order(created_at: :desc)
    else
      @submissions = current_user.submissions.includes(
        :writing_task
      ).order(created_at: :desc)
    end
  end


  # VIEW A SUBMISSION

  def show
    unless current_user.admin? || @submission.user_id == current_user.id
      redirect_to submissions_path,
                  alert: "You are not allowed to view this submission."
    end
  end


  private

  def set_writing_task
    @writing_task = WritingTask.find(params[:writing_task_id])
  end
  
  def ensure_task_access
    unless @writing_task.available_to?(current_user)
      redirect_to writing_tasks_path,
                  alert: "This assignment requires a verified ScribePass account."
    end
  end
  # REQUIRE LOGIN

  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in first."
    end
  end


  # REQUIRE ADMINISTRATOR ACCESS

  def require_admin
    unless current_user&.admin?
      redirect_to dashboard_path,
                  alert: "Administrator access required."
    end
  end


  # FIND SUBMISSION

  def set_submission
    @submission = Submission.find(params[:id])
  end


  # PERMITTED SUBMISSION PARAMETERS

  def submission_params
    params.require(:submission).permit(:content)
  end

end

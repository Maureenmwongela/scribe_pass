class SubmissionsController < ApplicationController

  before_action :require_login
  before_action :set_submission, only: [:show]

  def new
    @writing_task = WritingTask.find(params[:writing_task_id])
    @submission = Submission.new
  end

  def create
    @writing_task = WritingTask.find(params[:writing_task_id])

    @submission = current_user.submissions.new(submission_params)
    @submission.writing_task = @writing_task
    @submission.status = "pending"

    if @submission.save
      SubmissionMailer.submitted(@submission).deliver_later
    
      redirect_to submissions_path,
                  notice: "Your assignment has been submitted successfully. A confirmation email will be sent to your email address."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def index
    if current_user.admin?
      @submissions = Submission.includes(:user, :writing_task).order(created_at: :desc)
    else
      @submissions = current_user.submissions.includes(:writing_task).order(created_at: :desc)
    end
  end

  def show
    unless current_user.admin? || @submission.user_id == current_user.id
      redirect_to submissions_path, alert: "You are not allowed to view this submission."
    end
  end

  private

  def require_login
    unless current_user
      redirect_to login_path, alert: "Please log in first."
    end
  end

  def set_submission
    @submission = Submission.find(params[:id])
  end

  def submission_params
    params.require(:submission).permit(:content)
  end

end
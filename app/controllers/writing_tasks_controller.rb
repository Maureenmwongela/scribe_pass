
class WritingTasksController < ApplicationController

  before_action :require_login
  before_action :require_admin, except: [:index, :show]
  before_action :set_writing_task, only: [:show, :edit, :update, :destroy]

  def index
    if current_user.admin?
      @writing_tasks = WritingTask.all.order(created_at: :desc)
    else
      # Show every published task, including locked membership tasks.
      @writing_tasks = WritingTask.where(
        status: "published"
      ).order(created_at: :desc)
    end
  end

  def show
    unless current_user.admin? || @writing_task.status == "published"
      redirect_to writing_tasks_path,
                  alert: "This assignment is not available."
      return
    end

    # Unverified writers can open the trial task.
    # Other published tasks display a verification lock.
    @membership_locked = !@writing_task.available_to?(current_user)
  end

  def new
    @writing_task = WritingTask.new
    @writing_task.reading_articles.build
  end

  def create
    @writing_task = WritingTask.new(writing_task_params)

    if @writing_task.save
      redirect_to writing_tasks_path,
                  notice: "Writing task created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @writing_task.update(writing_task_params)
      redirect_to writing_tasks_path,
                  notice: "Writing task updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @writing_task.destroy

    redirect_to writing_tasks_path,
                notice: "Writing task deleted successfully."
  end

  private

  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in first."
    end
  end

  def require_admin
    unless current_user&.admin?
      redirect_to dashboard_path,
                  alert: "Administrator access required."
    end
  end

  def set_writing_task
    @writing_task = WritingTask.find(params[:id])
  end

  def writing_task_params
    params.require(:writing_task).permit(
      :title,
      :description,
      :instructions,
      :status,
      :is_trial,
      :article_title,
      :article_url,
      :category,
      :max_words,
      :time_limit_minutes,

      reading_articles_attributes: [
        :id,
        :title,
        :url,
        :category,
        :description,
        :position,
        :_destroy
      ]
    )
  end

end

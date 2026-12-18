
class Submission < ApplicationRecord
  belongs_to :user
  belongs_to :writing_task

  has_one :task_earning, dependent: :restrict_with_error
  has_one :ai_evaluation, dependent: :destroy

  validates :content, presence: true, unless: -> { status == "draft" }

  validates :status, inclusion: {
    in: %w[draft pending reviewed rejected],
    message: "must be draft, pending, reviewed or rejected"
  }

  validate :content_within_word_limit

  after_commit :sync_task_earning,
               if: :saved_change_to_status?

  after_commit :create_ai_evaluation,
               if: -> { saved_change_to_status? && status == "pending" }

  private

  def create_ai_evaluation
    return if user&.admin?

    evaluation = AiEvaluation.create_or_find_by!(submission_id: id) do |record|
      record.status = "queued"
      record.criteria_scores = {}
    end

    AiEvaluationEnqueuer.call(evaluation)
  end


  def content_within_word_limit
    return if status == "draft" || content.blank? || writing_task.nil?

    word_limit = writing_task.max_words || 500
    word_count = content.split.size

    if word_count > word_limit
      errors.add(
        :content,
        "must not exceed #{word_limit} words. Your submission has #{word_count} words."
      )
    end
  end

  def sync_task_earning
    # Administrators authorise payments; they do not earn task rewards.
    return if user&.admin?

    case status
    when "pending"
      TaskEarning.create_or_find_by!(submission_id: id) do |earning|
        earning.user_id = user_id
        earning.amount = TaskEarning::TASK_RATE
        earning.currency = "USD"
        earning.status = "pending_review"
      end

    when "reviewed"
      earning = task_earning

      if earning&.status == "pending_review"
        earning.update!(
          status: "available",
          approved_at: Time.current
        )
      end

    when "rejected"
      earning = task_earning

      if earning&.status == "pending_review"
        earning.update!(status: "rejected")
      end
    end
  end
end

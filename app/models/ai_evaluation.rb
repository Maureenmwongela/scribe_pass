class AiEvaluation < ApplicationRecord
  belongs_to :submission

  STATUSES = %w[queued processing completed failed].freeze

  RECOMMENDATIONS = %w[approve review reject].freeze

  validates :status, inclusion: { in: STATUSES }

  validates :score,
            numericality: {
              only_integer: true,
              greater_than_or_equal_to: 0,
              less_than_or_equal_to: 100
            },
            allow_nil: true

  validates :recommendation,
            inclusion: { in: RECOMMENDATIONS },
            allow_nil: true

  validate :completed_evaluation_has_required_details

  def completed?
    status == "completed"
  end

  def failed?
    status == "failed"
  end
  def evaluator_label
    ai_model.presence || "Unknown evaluator"
  end

  def completed_at
    evaluated_at
  end

  def advisory?
    true
  end
  private

  def completed_evaluation_has_required_details
    return unless completed?

    errors.add(:score, "must be present for a completed evaluation") if score.nil?
    errors.add(:feedback, "must be present for a completed evaluation") if feedback.blank?
    errors.add(:recommendation, "must be present for a completed evaluation") if recommendation.blank?
    errors.add(:evaluated_at, "must be present for a completed evaluation") if evaluated_at.nil?
  end
end
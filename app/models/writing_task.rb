class WritingTask < ApplicationRecord

  has_many :submissions, dependent: :destroy

  has_many :reading_articles,
           -> { order(position: :asc, created_at: :asc) },
           dependent: :destroy

  accepts_nested_attributes_for :reading_articles,
                                allow_destroy: true,
                                reject_if: :all_blank

  validates :title, presence: true
  validates :description, presence: true
  validates :instructions, presence: true

  validates :status, inclusion: {
    in: %w[draft published],
    message: "must be draft or published"
  }

  validates :time_limit_minutes,
            presence: true,
            numericality: {
              only_integer: true,
              greater_than: 0
            }

  validates :is_trial,
            inclusion: { in: [true, false] }

  # Identify the designated trial assignment.

  def trial?
    is_trial == true
  end

  # Identify ordinary paid-membership assignments.

  def membership_task?
    !trial?
  end
  # Check whether a user is allowed to access this task.

  def available_to?(user)
    return false unless user
    return true if user.admin?
    return false unless status == "published"

    trial? || user.can_access_paid_tasks?
  end
  # Only one assignment should be designated as the trial.

  validate :only_one_trial_assignment, if: :trial?

  private

  def only_one_trial_assignment
    existing_trial = WritingTask.where(is_trial: true)
                                 .where.not(id: id)

    if existing_trial.exists?
      errors.add(:is_trial, "There can only be one trial assignment.")
    end
  end

end

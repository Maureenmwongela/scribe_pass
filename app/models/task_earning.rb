
class TaskEarning < ApplicationRecord

  belongs_to :submission
  belongs_to :user

  has_many :withdrawal_request_items, dependent: :restrict_with_error
  has_many :withdrawal_requests, through: :withdrawal_request_items
  TASK_RATE = 10.00

  STATUSES = %w[
    pending_review
    available
    rejected
    paid
  ].freeze

  WITHDRAWAL_STATUSES = %w[
    not_requested
    requested
    approved
    rejected
    paid
  ].freeze

  PAYMENT_METHODS = %w[
    mpesa
    bank
    paypal
  ].freeze

  PAYOUT_CURRENCIES = %w[
    USD
    KES
  ].freeze

  validates :submission_id, uniqueness: true

  validates :amount,
            numericality: { equal_to: TASK_RATE }

  validates :currency,
            inclusion: { in: %w[USD] }

  validates :status,
            inclusion: { in: STATUSES }

  validates :withdrawal_status,
            inclusion: { in: WITHDRAWAL_STATUSES }

  # Actual payment validations

  validates :payout_amount,
            numericality: { greater_than: 0 },
            if: :paid?

  validates :payout_currency,
            inclusion: { in: PAYOUT_CURRENCIES },
            if: :paid?

  validates :paid_via,
            inclusion: { in: PAYMENT_METHODS },
            if: :paid?

  validates :payment_reference,
            presence: true,
            if: :paid?

  validates :paid_at,
            presence: true,
            if: :paid?

  validate :submission_belongs_to_user
  validate :user_must_not_be_admin

  def paid?
    status == "paid"
  end

  private

  def submission_belongs_to_user
    return unless submission && user

    unless submission.user_id == user_id
      errors.add(:user, "must be the owner of the submission")
    end
  end

  def user_must_not_be_admin
    return unless user

    if user.admin?
      errors.add(
        :user,
        "administrator accounts cannot receive writer earnings"
      )
    end
  end

end

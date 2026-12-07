
class WithdrawalRequest < ApplicationRecord
  belongs_to :user

  has_many :withdrawal_request_items,
         dependent: :restrict_with_error
  has_many :task_earnings,
           through: :withdrawal_request_items

  STATUSES = %w[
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

  MINIMUM_WITHDRAWAL = 50.00

  validates :amount,
            numericality: {
              greater_than_or_equal_to: MINIMUM_WITHDRAWAL
            }

  validates :status,
            inclusion: { in: STATUSES }

  validates :payment_method,
            inclusion: { in: PAYMENT_METHODS }

  validates :requested_at, presence: true

  validates :payout_amount,
            numericality: { greater_than: 0 },
            if: :paid?

  validates :payout_currency,
            inclusion: { in: %w[USD KES] },
            if: :paid?

  validates :paid_via,
            inclusion: { in: PAYMENT_METHODS },
            if: :paid?
              validate :paid_via_matches_payment_method, if: :paid?

  validates :payment_reference,
            presence: true,
            if: :paid?

  validates :paid_at, presence: true, if: :paid?

  def paid?
    status == "paid"

  end
  private

  def paid_via_matches_payment_method
    return if paid_via.blank? || payment_method.blank?
    return if paid_via == payment_method

    errors.add(:paid_via, "must match the requested payment method")
  end
end

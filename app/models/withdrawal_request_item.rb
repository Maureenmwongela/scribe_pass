class WithdrawalRequestItem < ApplicationRecord
  belongs_to :withdrawal_request
  belongs_to :task_earning

  validates :task_earning_id,
            uniqueness: {
              scope: :withdrawal_request_id,
              message: "has already been added to this withdrawal request"
            }

  validates :allocated_payout_amount,
            numericality: { greater_than_or_equal_to: 0 },
            allow_nil: true

  validate :earning_belongs_to_same_user

  private

  def earning_belongs_to_same_user
    return unless withdrawal_request && task_earning

    unless withdrawal_request.user_id == task_earning.user_id
      errors.add(
        :task_earning,
        "must belong to the same writer as the withdrawal request"
      )
    end
  end
end
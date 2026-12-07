
require "test_helper"

class WithdrawalRequestItemTest < ActiveSupport::TestCase
  test "valid withdrawal request item" do
    item = withdrawal_request_items(:one)

    assert item.valid?
  end

  test "prevents adding the same earning twice to one request" do
    existing_item = withdrawal_request_items(:one)

    duplicate = WithdrawalRequestItem.new(
      withdrawal_request: existing_item.withdrawal_request,
      task_earning: existing_item.task_earning,
      allocated_payout_amount: 9.99
    )

    assert_not duplicate.valid?

    assert_includes duplicate.errors[:task_earning_id],
                    "has already been added to this withdrawal request"
  end

  test "prevents earnings belonging to another writer" do
    item = WithdrawalRequestItem.new(
      withdrawal_request: withdrawal_requests(:one),
      task_earning: task_earnings(:two),
      allocated_payout_amount: 9.99
    )

    assert_not item.valid?

    assert_includes item.errors[:task_earning],
                    "must belong to the same writer as the withdrawal request"
  end

  test "rejects negative allocated payout amount" do
    item = withdrawal_request_items(:one)
    item.allocated_payout_amount = -1

    assert_not item.valid?

    assert_includes item.errors[:allocated_payout_amount],
                    "must be greater than or equal to 0"
  end

  test "accepts zero allocated payout amount" do
    item = withdrawal_request_items(:one)
    item.allocated_payout_amount = 0

    assert item.valid?
  end
end

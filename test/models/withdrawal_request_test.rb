
require "test_helper"

class WithdrawalRequestTest < ActiveSupport::TestCase
  def setup
    @withdrawal_request = WithdrawalRequest.new(
      user: users(:one),
      amount: 50.00,
      status: "requested",
      payment_method: "mpesa",
      requested_at: Time.current
    )
  end

  test "valid withdrawal request" do
    assert @withdrawal_request.valid?
  end

  test "requires amount of at least 50 dollars" do
    @withdrawal_request.amount = 49.99

    assert_not @withdrawal_request.valid?
    assert_includes @withdrawal_request.errors[:amount],
    "must be greater than or equal to 50.0"
  end

  test "accepts amount of exactly 50 dollars" do
    @withdrawal_request.amount = 50.00

    assert @withdrawal_request.valid?
  end

  test "rejects invalid status" do
    @withdrawal_request.status = "pending"

    assert_not @withdrawal_request.valid?
    assert_includes @withdrawal_request.errors[:status],
                    "is not included in the list"
  end

  test "rejects invalid payment method" do
    @withdrawal_request.payment_method = "cash"

    assert_not @withdrawal_request.valid?
    assert_includes @withdrawal_request.errors[:payment_method],
                    "is not included in the list"
  end

  test "requires requested at date" do
    @withdrawal_request.requested_at = nil

    assert_not @withdrawal_request.valid?
    assert_includes @withdrawal_request.errors[:requested_at],
                    "can't be blank"
  end

  test "paid request requires payout details" do
    @withdrawal_request.status = "paid"

    assert_not @withdrawal_request.valid?

    assert_includes @withdrawal_request.errors[:payout_amount],
                "is not a number"
    assert_includes @withdrawal_request.errors[:payout_currency],
                    "is not included in the list"
    assert_includes @withdrawal_request.errors[:paid_via],
                    "is not included in the list"
    assert_includes @withdrawal_request.errors[:payment_reference],
                    "can't be blank"
    assert_includes @withdrawal_request.errors[:paid_at],
                    "can't be blank"
  end

  test "accepts paid request with valid payout details" do
    @withdrawal_request.status = "paid"
    @withdrawal_request.payout_amount = 50.00
    @withdrawal_request.payout_currency = "USD"
    @withdrawal_request.paid_via = "mpesa"
    @withdrawal_request.payment_reference = "TEST-REF-001"
    @withdrawal_request.paid_at = Time.current

    assert @withdrawal_request.valid?
  end

  test "cannot delete withdrawal request with payment history items" do
    request = withdrawal_requests(:one)

    assert_no_difference("WithdrawalRequestItem.count") do
      assert_not request.destroy
    end

    assert_not request.errors.empty?
  end
  test "paid request requires payment method to match requested method" do
    @withdrawal_request.status = "paid"
    @withdrawal_request.payout_amount = 50.00
    @withdrawal_request.payout_currency = "USD"
    @withdrawal_request.paid_via = "bank"
    @withdrawal_request.payment_reference = "TEST-REF-002"
    @withdrawal_request.paid_at = Time.current

    assert_not @withdrawal_request.valid?

    assert_includes @withdrawal_request.errors[:paid_via],
                    "must match the requested payment method"
  end
end

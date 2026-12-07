
require "test_helper"

class PaymentsControllerTest < ActionDispatch::IntegrationTest

  test "should redirect index when not logged in" do
    get payments_url
    assert_response :redirect
  end

  test "unverified writer cannot withdraw even with eligible earnings" do
    user = users(:one)

    create_eligible_earnings(user)

    sign_in_as(user)

    # Record every earning before the withdrawal attempt.
    earnings_before = user.task_earnings.order(:id).pluck(
      :id, :status, :withdrawal_status, :amount
    )

    assert_no_difference "WithdrawalRequest.count" do
      post request_combined_withdrawal_payments_url
    end

    assert_redirected_to payments_url

    # Confirm that no earnings were changed or removed.
    earnings_after = user.task_earnings.order(:id).pluck(
      :id, :status, :withdrawal_status, :amount
    )

    assert_equal earnings_before, earnings_after

    assert_equal 5,
                 user.task_earnings.where(
                   status: "available",
                   withdrawal_status: "not_requested"
                 ).where.not(submission_id: nil).count
  end

  test "writer awaiting payment verification cannot withdraw" do
    user = users(:one)
    user.update!(registration_status: "payment_submitted")

    create_eligible_earnings(user)

    sign_in_as(user)

    assert_no_difference "WithdrawalRequest.count" do
      post request_combined_withdrawal_payments_url
    end

    assert_redirected_to payments_url
  end

  test "verified writer can request withdrawal with at least 50 dollars" do
    user = users(:one)
    user.update!(registration_status: "verified")

    create_eligible_earnings(user)

    sign_in_as(user)

    assert_difference "WithdrawalRequest.count", 1 do
      post request_combined_withdrawal_payments_url
    end

    assert_redirected_to payments_url

    withdrawal = user.withdrawal_requests.order(:created_at).last

    assert_equal 50.00, withdrawal.amount
    assert_equal "requested", withdrawal.status
    assert_equal 5, withdrawal.withdrawal_request_items.count
  end

  test "administrator cannot request writer withdrawal" do
    admin = User.create!(
      full_name: "Test Administrator",
      email: "admin-test@example.com",
      password: "Password123!",
      admin: true
    )

    sign_in_as(admin)

    assert_no_difference "WithdrawalRequest.count" do
      post request_combined_withdrawal_payments_url
    end

    assert_redirected_to dashboard_path
  end

  private

  def sign_in_as(user)
    post login_url, params: {
      email: user.email,
      password: "Password123!"
    }

    assert_redirected_to dashboard_path
  end

  def create_eligible_earnings(user)
    5.times do
      submission = Submission.create!(
        user: user,
        writing_task: writing_tasks(:one),
        content: "This is a test summary.",
        status: "draft"
      )

      TaskEarning.create!(
        submission: submission,
        user: user,
        amount: 10.00,
        currency: "USD",
        status: "available",
        withdrawal_status: "not_requested",
        approved_at: Time.current
      )
    end
  end

end

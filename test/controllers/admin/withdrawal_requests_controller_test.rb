require "test_helper"

class Admin::WithdrawalRequestsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:two)
    @admin.update!(admin: true)

    post login_url, params: {
      email: @admin.email,
      password: "Password123!"
    }
  end

  test "redirects to login when not logged in" do
    delete logout_url

    get admin_withdrawal_requests_url

    assert_redirected_to login_path
  end

  test "prevents ordinary writers from viewing withdrawal requests" do
    delete logout_url

    writer = users(:one)

    post login_url, params: {
      email: writer.email,
      password: "Password123!"
    }

    get admin_withdrawal_requests_url

    assert_redirected_to dashboard_path
  end

  test "allows administrators to view withdrawal requests" do
    get admin_withdrawal_requests_url

    assert_response :success
  end

  test "approves a requested withdrawal and its earnings" do
    request = withdrawal_requests(:one)
    earning = task_earnings(:one)

    patch approve_admin_withdrawal_request_url(request)

    assert_redirected_to admin_withdrawal_requests_path

    assert_equal "approved", request.reload.status
    assert_equal "approved", earning.reload.withdrawal_status
    assert_not_nil request.reviewed_at
    assert_not_nil earning.withdrawal_reviewed_at
  end

  test "rejects a requested withdrawal and its earnings" do
    request = withdrawal_requests(:one)
    earning = task_earnings(:one)

    patch reject_admin_withdrawal_request_url(request)

    assert_redirected_to admin_withdrawal_requests_path

    assert_equal "rejected", request.reload.status
    assert_equal "rejected", earning.reload.withdrawal_status
  end

  test "does not record payment for a request that is not approved" do
    request = withdrawal_requests(:one)

    patch mark_paid_admin_withdrawal_request_url(request), params: {
      withdrawal_request: {
        payout_amount: "50.00",
        payout_currency: "USD",
        paid_via: "mpesa",
        payment_reference: "TEST-REF-001"
      }
    }

    assert_redirected_to admin_withdrawal_requests_path
    assert_equal "requested", request.reload.status
  end

  test "rejects payment details that do not match the request payment method" do
    request = withdrawal_requests(:one)
    request.update!(status: "approved")

    patch mark_paid_admin_withdrawal_request_url(request), params: {
      withdrawal_request: {
        payout_amount: "50.00",
        payout_currency: "USD",
        paid_via: "bank",
        payment_reference: "TEST-REF-002"
      }
    }

    assert_redirected_to admin_withdrawal_requests_path
    assert_equal "approved", request.reload.status
  end

test "records a combined payment and allocates it across all earnings" do
    request = withdrawal_requests(:one)
    writer = users(:one)

    request.update!(status: "approved")

    task_earnings(:one).update!(
      withdrawal_status: "approved",
      withdrawal_reviewed_at: Time.current
    )

    4.times do |index|
      submission = Submission.create!(
        writing_task: writing_tasks(:one),
        user: writer,
        content: "This is a valid summary for test assignment #{index}.",
        status: "pending"
      )

      earning = submission.task_earning || TaskEarning.create!(
        submission: submission,
        user: writer,
        amount: 10.00,
        currency: "USD",
        status: "pending_review"
      )

      earning.update!(
        status: "available",
        approved_at: Time.current,
        withdrawal_status: "approved",
        withdrawal_requested_at: Time.current,
        withdrawal_reviewed_at: Time.current
      )

      request.withdrawal_request_items.create!(
        task_earning: earning
      )
    end

    patch mark_paid_admin_withdrawal_request_url(request), params: {
      withdrawal_request: {
        payout_amount: "47.50",
        payout_currency: "USD",
        paid_via: "mpesa",
        payment_reference: "TEST-COMBINED-001"
      }
    }

    assert_redirected_to admin_withdrawal_requests_path

    request.reload

    assert_equal "paid", request.status
    assert_equal BigDecimal("47.50"), request.payout_amount
    assert_equal "TEST-COMBINED-001", request.payment_reference

    items = request.withdrawal_request_items.includes(:task_earning)

    assert_equal 5, items.count

    allocated_total = items.sum(&:allocated_payout_amount)

    assert_equal BigDecimal("47.50"), allocated_total

    items.each do |item|
      assert_equal "paid", item.task_earning.status
      assert_equal "paid", item.task_earning.withdrawal_status
    end
  end
end

require "test_helper"

class Admin::TaskEarningsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:two)
    @admin.update!(admin: true)

    post login_url, params: {
      email: @admin.email,
      password: "Password123!"
    }
  end

  test "should redirect index when not logged in" do
    delete logout_url

    get admin_task_earnings_url

    assert_redirected_to login_path
  end

  test "does not approve an earning in an active combined request" do
    earning = task_earnings(:one)

    patch approve_withdrawal_admin_task_earning_url(earning)

    assert_redirected_to admin_task_earnings_path
    assert_equal "requested", earning.reload.withdrawal_status
  end

  test "does not reject an earning in an active combined request" do
    earning = task_earnings(:one)

    patch reject_withdrawal_admin_task_earning_url(earning)

    assert_redirected_to admin_task_earnings_path
    assert_equal "requested", earning.reload.withdrawal_status
  end

  test "does not individually pay an earning in an active combined request" do
    earning = task_earnings(:one)

    patch mark_paid_admin_task_earning_url(earning), params: {
      task_earning: {
        payout_amount: "10.00",
        payout_currency: "USD",
        paid_via: "mpesa",
        payment_reference: "TEST-INDIVIDUAL-001"
      }
    }

    assert_redirected_to admin_task_earnings_path
    assert_equal "available", earning.reload.status
    assert_equal "requested", earning.withdrawal_status
  end
end
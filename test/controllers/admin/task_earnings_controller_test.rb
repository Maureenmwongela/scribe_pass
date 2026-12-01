require "test_helper"

class Admin::TaskEarningsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect index when not logged in" do
    get admin_task_earnings_url
    assert_response :redirect
  end
end
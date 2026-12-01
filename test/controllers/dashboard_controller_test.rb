require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should redirect when not logged in" do
    get dashboard_url
    assert_response :redirect
  end
end
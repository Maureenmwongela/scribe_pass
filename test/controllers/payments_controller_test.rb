require "test_helper"

class PaymentsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect index when not logged in" do
    get payments_url
    assert_response :redirect
  end
end
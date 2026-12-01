require "test_helper"

class Admin::RegistrationVerificationsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect index when not logged in" do
    get admin_registration_verifications_url
    assert_response :redirect
  end
end
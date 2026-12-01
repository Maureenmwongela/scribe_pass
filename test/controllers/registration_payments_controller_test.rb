require "test_helper"

class RegistrationPaymentsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect new when not logged in" do
    get new_registration_payment_url
    assert_response :redirect
  end
end
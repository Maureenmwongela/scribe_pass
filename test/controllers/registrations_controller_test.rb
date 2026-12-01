require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get new_registration_url
    assert_response :success
  end

  test "should create registration" do
    assert_difference("User.count", 1) do
      post registrations_url, params: {
        user: {
          full_name: "New Test Writer",
          email: "newwriter@example.com",
          password: "Password123!",
          password_confirmation: "Password123!"
        }
      }
    end

    assert_response :redirect
  end
end
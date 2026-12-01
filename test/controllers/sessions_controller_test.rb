require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "should get login page" do
    get login_url
    assert_response :success
  end

  test "should reject invalid login" do
    post login_url, params: {
      email: "unknown@example.com",
      password: "WrongPassword123!"
    }

    assert_response :unprocessable_content
  end

  test "should handle logout" do
    delete logout_url
    assert_response :redirect
  end
end
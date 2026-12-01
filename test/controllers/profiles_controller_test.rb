require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  test "should redirect show when not logged in" do
    get profile_url
    assert_response :redirect
  end

  test "should redirect edit when not logged in" do
    get edit_profile_url
    assert_response :redirect
  end

  test "should redirect update when not logged in" do
    patch profile_url, params: {
      user: {
        full_name: "Updated Test User",
        email: "updated@example.com"
      }
    }

    assert_response :redirect
  end
end
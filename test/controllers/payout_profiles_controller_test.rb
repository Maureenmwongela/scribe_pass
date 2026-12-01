
require "test_helper"

class PayoutProfilesControllerTest < ActionDispatch::IntegrationTest
  test "should redirect edit when not logged in" do
    get edit_payout_profile_url
    assert_response :redirect
  end
end

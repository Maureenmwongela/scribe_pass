
require "test_helper"

class SubmissionsControllerTest < ActionDispatch::IntegrationTest
  test "should redirect new when not logged in" do
    get new_writing_task_submission_url(writing_task_id: 1)
    assert_response :redirect
  end

  test "should redirect index when not logged in" do
    get submissions_url
    assert_response :redirect
  end

  test "should redirect show when not logged in" do
    get submission_url(id: 1)
    assert_response :redirect
  end
end

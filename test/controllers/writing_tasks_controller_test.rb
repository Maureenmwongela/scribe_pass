require "test_helper"

class WritingTasksControllerTest < ActionDispatch::IntegrationTest

  test "should redirect index when not logged in" do
    get writing_tasks_url
    assert_response :redirect
  end

  test "should redirect show when not logged in" do
    get writing_task_url(writing_tasks(:one))
    assert_response :redirect
  end

  test "should redirect new when not logged in" do
    get new_writing_task_url
    assert_response :redirect
  end

  test "should redirect create when not logged in" do
    post writing_tasks_url, params: {
      writing_task: {
        title: "Test Task",
        description: "Test description",
        instructions: "Test instructions",
        status: "draft",
        time_limit_minutes: 60,
        is_trial: false
      }
    }

    assert_response :redirect
  end

  test "should redirect edit when not logged in" do
    get edit_writing_task_url(writing_tasks(:one))
    assert_response :redirect
  end

  test "should redirect update when not logged in" do
    patch writing_task_url(writing_tasks(:one)), params: {
      writing_task: { title: "Updated Task" }
    }

    assert_response :redirect
  end

  test "should redirect destroy when not logged in" do
    assert_no_difference("WritingTask.count") do
      delete writing_task_url(writing_tasks(:one))
    end

    assert_response :redirect
  end
end
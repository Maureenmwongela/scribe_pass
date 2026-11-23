require "test_helper"

class WritingTasksControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get writing_tasks_index_url
    assert_response :success
  end

  test "should get show" do
    get writing_tasks_show_url
    assert_response :success
  end

  test "should get new" do
    get writing_tasks_new_url
    assert_response :success
  end

  test "should get create" do
    get writing_tasks_create_url
    assert_response :success
  end

  test "should get edit" do
    get writing_tasks_edit_url
    assert_response :success
  end

  test "should get update" do
    get writing_tasks_update_url
    assert_response :success
  end

  test "should get destroy" do
    get writing_tasks_destroy_url
    assert_response :success
  end
end

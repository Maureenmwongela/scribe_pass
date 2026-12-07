
require "test_helper"

class WritingTaskTest < ActiveSupport::TestCase
  test "unverified writer can access published trial assignment" do
    user = users(:one)
    user.update!(registration_status: "unverified")

    task = writing_tasks(:one)

    assert task.available_to?(user)
  end

  test "unverified writer can access published paid assignment" do
    user = users(:one)
    user.update!(registration_status: "unverified")

    task = WritingTask.create!(
      title: "Paid Assignment",
      description: "A paid writing assignment.",
      instructions: "Write a summary.",
      status: "published",
      time_limit_minutes: 60,
      is_trial: false
    )

    assert task.available_to?(user)
  end

  test "writer awaiting verification can access paid assignment" do
    user = users(:one)
    user.update!(registration_status: "payment_submitted")

    task = WritingTask.create!(
      title: "Paid Assignment",
      description: "A paid writing assignment.",
      instructions: "Write a summary.",
      status: "published",
      time_limit_minutes: 60,
      is_trial: false
    )

    assert task.available_to?(user)
  end

  test "verified writer can access published paid assignment" do
    user = users(:one)
    user.update!(registration_status: "verified")

    task = WritingTask.create!(
      title: "Paid Assignment",
      description: "A paid writing assignment.",
      instructions: "Write a summary.",
      status: "published",
      time_limit_minutes: 60,
      is_trial: false
    )

    assert task.available_to?(user)
  end

  test "administrator can access published paid assignment" do
    admin = User.create!(
      full_name: "Test Administrator",
      email: "admin-test@example.com",
      password: "Password123!",
      admin: true
    )

    task = WritingTask.create!(
      title: "Paid Assignment",
      description: "A paid writing assignment.",
      instructions: "Write a summary.",
      status: "published",
      time_limit_minutes: 60,
      is_trial: false
    )

    assert task.available_to?(admin)
  end

  test "unverified writer cannot access unpublished assignment" do
    user = users(:one)
    user.update!(registration_status: "unverified")

    task = writing_tasks(:two)

    assert_not task.available_to?(user)
  end
end

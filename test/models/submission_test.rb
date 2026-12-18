
require "test_helper"

class SubmissionTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  test "queues AI evaluation when a writer submits an assignment" do
    submission = Submission.new(
      user: users(:two),
      writing_task: writing_tasks(:one),
      content: "This is a fresh test submission.",
      status: "draft"
    )

    submission.save!

    assert_enqueued_with(job: AiEvaluationJob) do
      submission.update!(status: "pending")
    end

    assert_not_nil submission.reload.ai_evaluation
    assert_equal "queued", submission.ai_evaluation.status
  end

  test "does not create AI evaluations for administrators" do
    admin = users(:one)
    admin.update!(admin: true)

    submission = Submission.new(
      user: admin,
      writing_task: writing_tasks(:one),
      content: "This is an administrator test submission.",
      status: "pending"
    )

    assert_no_difference("AiEvaluation.count") do
      submission.save!
    end
  end

  test "does not create duplicate AI evaluations for a submission" do
    submission = Submission.create!(
      user: users(:two),
      writing_task: writing_tasks(:one),
      content: "Testing duplicate evaluation prevention.",
      status: "draft"
    )

    submission.update!(status: "pending")

    original_evaluation = submission.reload.ai_evaluation

    assert_not_nil original_evaluation

    assert_no_difference("AiEvaluation.count") do
      submission.send(:create_ai_evaluation)
    end

    assert_equal original_evaluation.id,
                 submission.reload.ai_evaluation.id
  end
  test "keeps evaluation queued when job enqueueing fails" do
    submission = Submission.create!(
      user: users(:two),
      writing_task: writing_tasks(:one),
      content: "Testing evaluation enqueue failure.",
      status: "draft"
    )

    original_perform_later = AiEvaluationJob.method(:perform_later)

    begin
      AiEvaluationJob.define_singleton_method(:perform_later) do |_evaluation_id|
        raise StandardError, "Queue unavailable"
      end

      assert_nothing_raised do
        submission.update!(status: "pending")
      end
    ensure
      AiEvaluationJob.define_singleton_method(
        :perform_later,
        original_perform_later
      )
    end

    evaluation = submission.reload.ai_evaluation

    assert_not_nil evaluation
    assert_equal "queued", evaluation.status
  end
end

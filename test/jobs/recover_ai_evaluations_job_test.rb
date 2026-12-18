require "test_helper"

class RecoverAiEvaluationsJobTest < ActiveJob::TestCase
  include ActiveJob::TestHelper

  test "re-enqueues queued evaluations with stale enqueue attempts" do
    evaluation = ai_evaluations(:one)
    evaluation.update!(enqueue_attempted_at: 11.minutes.ago)

    assert_enqueued_with(
      job: AiEvaluationJob,
      args: [evaluation.id]
    ) do
      RecoverAiEvaluationsJob.perform_now
    end

    assert_equal "queued", evaluation.reload.status
    assert_operator evaluation.reload.enqueue_attempted_at, :>, 1.minute.ago
  end

  test "re-enqueues queued evaluations that have never been attempted" do
    evaluation = ai_evaluations(:one)
    evaluation.update!(enqueue_attempted_at: nil)

    assert_enqueued_with(
      job: AiEvaluationJob,
      args: [evaluation.id]
    ) do
      RecoverAiEvaluationsJob.perform_now
    end
  end

  test "does not re-enqueue evaluations with recent attempts" do
    AiEvaluation
      .where(status: "queued")
      .update_all(enqueue_attempted_at: 5.minutes.ago)

    evaluation = ai_evaluations(:one)

    assert_no_enqueued_jobs only: AiEvaluationJob do
      RecoverAiEvaluationsJob.perform_now
    end

    assert_equal "queued", evaluation.reload.status
  end
end
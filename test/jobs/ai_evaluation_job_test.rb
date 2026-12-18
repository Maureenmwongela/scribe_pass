
require "test_helper"

class AiEvaluationJobTest < ActiveJob::TestCase
  test "completes evaluation without changing submission status or earnings" do
    evaluation = ai_evaluations(:one)
    submission = evaluation.submission

    original_status = submission.status
    original_earning_status = submission.task_earning&.status

    assert_no_difference("TaskEarning.count") do
      AiEvaluationJob.perform_now(evaluation.id)
    end

    evaluation.reload
    submission.reload

    assert_equal "completed", evaluation.status
    assert_not_nil evaluation.score
    assert_not_nil evaluation.criteria_scores
    assert_not_empty evaluation.feedback
    assert_includes AiEvaluation::RECOMMENDATIONS,
                    evaluation.recommendation
    assert_not_nil evaluation.evaluated_at
    assert_equal "mock-evaluator-v2", evaluation.ai_model

    assert_equal original_status, submission.status
    assert_equal original_earning_status,
                 submission.task_earning&.reload&.status
  end
  test "does not process an evaluation that is already completed" do
    evaluation = ai_evaluations(:one)

    evaluation.update!(
      status: "completed",
      score: 80,
      feedback: "Assessment already completed.",
      recommendation: "review",
      ai_model: "mock-evaluator-v2",
      evaluated_at: Time.current
    )

    original_score = evaluation.score
    original_feedback = evaluation.feedback
    original_evaluated_at = evaluation.evaluated_at

    AiEvaluationJob.perform_now(evaluation.id)

    evaluation.reload

    assert_equal "completed", evaluation.status
    assert_equal original_score, evaluation.score
    assert_equal original_feedback, evaluation.feedback
    assert_equal original_evaluated_at, evaluation.evaluated_at
  end
  test "marks evaluation as failed when evaluator raises an error" do
    evaluation = ai_evaluations(:one)

    mock_evaluator = Object.new

    mock_evaluator.define_singleton_method(:call) do
      raise StandardError, "Mock evaluator failure"
    end

    original_new = MockAiEvaluator.method(:new)

    begin
      MockAiEvaluator.define_singleton_method(:new) do |_submission|
        mock_evaluator
      end

      AiEvaluationJob.perform_now(evaluation.id)
    ensure
      MockAiEvaluator.define_singleton_method(:new, original_new)
    end

    evaluation.reload

    assert_equal "failed", evaluation.status
    assert_equal "Mock evaluator failure", evaluation.error_message
  end
end

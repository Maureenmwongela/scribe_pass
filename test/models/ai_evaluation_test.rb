require "test_helper"

class AiEvaluationTest < ActiveSupport::TestCase
  test "queued evaluation is valid" do
    evaluation = ai_evaluations(:one)

    assert evaluation.valid?
    assert_equal "queued", evaluation.status
  end

  test "rejects an invalid status" do
    evaluation = ai_evaluations(:one)
    evaluation.status = "unknown"

    assert_not evaluation.valid?
    assert_includes evaluation.errors[:status], "is not included in the list"
  end

  test "rejects a score below zero" do
    evaluation = ai_evaluations(:one)
    evaluation.score = -1

    assert_not evaluation.valid?
  end

  test "rejects a score above 100" do
    evaluation = ai_evaluations(:one)
    evaluation.score = 101

    assert_not evaluation.valid?
  end

  test "rejects a decimal score" do
    evaluation = ai_evaluations(:one)
    evaluation.score = 75.5

    assert_not evaluation.valid?
  end

  test "rejects an invalid recommendation" do
    evaluation = ai_evaluations(:one)
    evaluation.recommendation = "maybe"

    assert_not evaluation.valid?
  end

  test "completed evaluation requires all assessment details" do
    evaluation = AiEvaluation.new(
      submission: submissions(:one),
      status: "completed"
    )

    assert_not evaluation.valid?
    assert_includes evaluation.errors[:score], "must be present for a completed evaluation"
    assert_includes evaluation.errors[:feedback], "must be present for a completed evaluation"
    assert_includes evaluation.errors[:recommendation], "must be present for a completed evaluation"
    assert_includes evaluation.errors[:evaluated_at], "must be present for a completed evaluation"
  end

  test "completed evaluation with all required details is valid" do
    evaluation = AiEvaluation.new(
      submission: submissions(:one),
      status: "completed",
      score: 85,
      feedback: "The response addresses the assignment clearly.",
      recommendation: "approve",
      ai_model: "test-model",
      evaluated_at: Time.current,
      criteria_scores: {
        relevance: 22,
        instructions: 18
      }
    )

    assert evaluation.valid?, evaluation.errors.full_messages.join(", ")
  end

  test "failed helper identifies failed evaluations" do
    evaluation = ai_evaluations(:one)
    evaluation.status = "failed"

    assert evaluation.failed?
    assert_not evaluation.completed?
  end
  test "evaluator label returns the model name" do
    evaluation = ai_evaluations(:one)
    evaluation.ai_model = "mock-evaluator-v2"

    assert_equal "mock-evaluator-v2", evaluation.evaluator_label
  end

  test "evaluator label has a fallback when model is missing" do
    evaluation = ai_evaluations(:one)
    evaluation.ai_model = nil

    assert_equal "Unknown evaluator", evaluation.evaluator_label
  end

  test "completed at returns the evaluation timestamp" do
    evaluation = ai_evaluations(:one)
    timestamp = Time.current
    evaluation.evaluated_at = timestamp

    assert_equal timestamp.to_time.change(usec: timestamp.usec),
    evaluation.completed_at
  end

  test "evaluation is always advisory" do
    evaluation = ai_evaluations(:one)

    assert evaluation.advisory?
  end
end
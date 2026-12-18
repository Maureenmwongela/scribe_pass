
require "test_helper"

class MockAiEvaluatorTest < ActiveSupport::TestCase
  setup do
    @submission = submissions(:one)
    @evaluator = MockAiEvaluator.new(@submission)
  end

  test "returns all required evaluation fields" do
    result = @evaluator.call

    assert result.key?(:score)
    assert result.key?(:criteria_scores)
    assert result.key?(:feedback)
    assert result.key?(:recommendation)
    assert result.key?(:ai_model)
  end

  test "score is between zero and one hundred" do
    result = @evaluator.call

    assert_operator result[:score], :>=, 0
    assert_operator result[:score], :<=, 100
  end

  test "returns all four assessment criteria" do
    result = @evaluator.call

    assert_equal(
      %w[
        relevance
        instruction_compliance
        clarity_and_organization
        grammar_and_language
      ].sort,
      result[:criteria_scores].keys.sort
    )
  end

  test "recommendation is valid" do
    result = @evaluator.call

    assert_includes AiEvaluation::RECOMMENDATIONS,
                    result[:recommendation]
  end

  test "identifies itself as a mock evaluator" do
    result = @evaluator.call

    assert_equal "mock-evaluator-v2", result[:ai_model]
    assert_includes result[:feedback], "mock assessment"
  end
  test "explains that relevance is estimated using keyword matching" do
    result = @evaluator.call

    assert_includes result[:feedback],
                    "keyword matching"
  end

  test "provides feedback about strengths and areas for improvement" do
    result = @evaluator.call

    assert_match(/Potential strengths:/, result[:feedback])
    assert_match(/Areas to improve:/, result[:feedback])
  end
  test "provides specific suggestions when writing issues are detected" do
    @submission.content = "This  sentence!!! is short."

    result = MockAiEvaluator.new(@submission).call

    assert_includes result[:feedback],
                    "unnecessary consecutive spaces"

    assert_includes result[:feedback],
                    "excessive question marks or exclamation marks"
  end
  test "identifies submissions that exceed the word limit" do
    @submission.writing_task.max_words = 2
    @submission.content = "This submission contains more than two words."

    result = MockAiEvaluator.new(@submission).call

    assert_includes result[:feedback],
                    "exceeding the limit of 2 words"
  end
  test "identifies unusually long sentences" do
    @submission.content = ("word " * 30).strip + "."

    result = MockAiEvaluator.new(@submission).call

    assert_includes result[:feedback],
                    "breaking long sentences into shorter, clearer sentences"
  end
  test "rewards strong instruction keyword coverage" do
    @submission.writing_task.instructions =
      "Explain renewable energy benefits"

    @submission.content =
      "Renewable energy provides many benefits to communities."

    result = MockAiEvaluator.new(@submission).call

    assert_equal 100,
                 result[:criteria_scores]["instruction_compliance"]
  end
  test "penalizes poor instruction keyword coverage" do
    @submission.writing_task.instructions =
      "Explain renewable energy benefits"

    @submission.content =
      "The weather today is beautiful and the garden looks lovely."

    result = MockAiEvaluator.new(@submission).call

    assert_equal 75,
                 result[:criteria_scores]["instruction_compliance"]
  end
  test "identifies potentially missing instruction keywords" do
    @submission.writing_task.instructions =
      "Explain renewable energy benefits"

    @submission.content =
      "The weather today is beautiful and the garden looks lovely."

    result = MockAiEvaluator.new(@submission).call

    assert_includes result[:feedback],
                    "Potentially unaddressed instruction terms:"

    assert_includes result[:feedback],
                    "renewable"
  end
  test "always recommends administrator review" do
    result = @evaluator.call

    assert_equal "review", result[:recommendation]
  end
end

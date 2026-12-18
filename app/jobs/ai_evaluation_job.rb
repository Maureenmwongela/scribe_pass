
class AiEvaluationJob < ApplicationJob
  queue_as :default

  def perform(evaluation_id)
    evaluation = AiEvaluation.find(evaluation_id)

    should_process = false

    evaluation.with_lock do
      if evaluation.status == "queued"
        evaluation.update!(status: "processing")
        should_process = true
      end
    end

    return unless should_process

    result = MockAiEvaluator.new(evaluation.submission).call

    evaluation.update!(
      score: result[:score],
      criteria_scores: result[:criteria_scores],
      feedback: result[:feedback],
      recommendation: result[:recommendation],
      ai_model: result[:ai_model],
      evaluated_at: Time.current,
      error_message: nil,
      status: "completed"
    )

  rescue StandardError => e
    Rails.logger.error(
      "AI evaluation failed for evaluation ##{evaluation_id}: " \
      "#{e.class}: #{e.message}"
    )

    begin
      evaluation&.update!(
        status: "failed",
        error_message: e.message
      )
    rescue StandardError => update_error
      Rails.logger.error(
        "Could not record AI evaluation failure for ##{evaluation_id}: " \
        "#{update_error.class}: #{update_error.message}"
      )
    end
  end
end

class RecoverAiEvaluationsJob < ApplicationJob
  queue_as :default

  def perform
    AiEvaluation
      .where(status: "queued")
      .where(
        "enqueue_attempted_at IS NULL OR enqueue_attempted_at <= ?",
        AiEvaluationEnqueuer::RETRY_INTERVAL.ago
      )
      .find_each do |evaluation|
        AiEvaluationEnqueuer.call(evaluation)
      end
  end
end
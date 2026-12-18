class AiEvaluationEnqueuer
    RETRY_INTERVAL = 10.minutes

    def self.call(evaluation)
      should_enqueue = false

      evaluation.with_lock do
        return unless evaluation.status == "queued"

        if evaluation.enqueue_attempted_at.present? &&
           evaluation.enqueue_attempted_at > RETRY_INTERVAL.ago
          return
        end

        evaluation.update!(
          enqueue_attempted_at: Time.current
        )

        should_enqueue = true
      end

      return unless should_enqueue

      job = AiEvaluationJob.perform_later(evaluation.id)

      unless job&.successfully_enqueued?
        Rails.logger.error(
          "AI evaluation job could not be enqueued for evaluation ##{evaluation.id}"
        )
      end
    rescue StandardError => e
      Rails.logger.error(
        "AI evaluation enqueue failed for evaluation ##{evaluation.id}: " \
        "#{e.class}: #{e.message}"
      )
    end
  end

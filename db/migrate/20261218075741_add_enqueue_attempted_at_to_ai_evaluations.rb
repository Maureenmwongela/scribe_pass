class AddEnqueueAttemptedAtToAiEvaluations < ActiveRecord::Migration[7.1]
  def change
    add_column :ai_evaluations, :enqueue_attempted_at, :datetime
  end
end
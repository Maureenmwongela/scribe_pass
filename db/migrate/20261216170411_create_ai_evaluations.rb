class CreateAiEvaluations < ActiveRecord::Migration[7.1]
  def change
    create_table :ai_evaluations do |t|
      t.references :submission,
                   null: false,
                   foreign_key: true,
                   index: { unique: true }

      t.string :status, null: false, default: "queued"
      t.integer :score
      t.json :criteria_scores, null: false, default: {}
      t.text :feedback
      t.string :recommendation
      t.string :ai_model
      t.datetime :evaluated_at
      t.text :error_message

      t.timestamps
    end

    add_check_constraint :ai_evaluations,
                         "score IS NULL OR (score >= 0 AND score <= 100)",
                         name: "ai_evaluations_score_range"

    add_check_constraint :ai_evaluations,
                         "status IN ('queued', 'processing', 'completed', 'failed')",
                         name: "ai_evaluations_valid_status"

    add_check_constraint :ai_evaluations,
                         "recommendation IS NULL OR recommendation IN ('approve', 'review', 'reject')",
                         name: "ai_evaluations_valid_recommendation"
  end
end
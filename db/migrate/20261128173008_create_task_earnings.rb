class CreateTaskEarnings < ActiveRecord::Migration[7.1]
  def change
    create_table :task_earnings do |t|

      t.references :submission,
                   null: false,
                   foreign_key: true,
                   index: { unique: true }

      t.references :user,
                   null: false,
                   foreign_key: true

      # Standard ScribePass reward
      t.decimal :amount,
                precision: 10,
                scale: 2,
                null: false,
                default: 10.00

      t.string :currency,
               null: false,
               default: "USD"

      # pending_review, available, rejected, paid
      t.string :status,
               null: false,
               default: "pending_review"

      # Approval information
      t.datetime :approved_at

      # Actual payment information
      t.datetime :paid_at
      t.string :paid_via
      t.string :payment_reference

      # Actual payout amount and currency
      t.decimal :payout_amount,
                precision: 12,
                scale: 2

      t.string :payout_currency

      t.timestamps
    end

    add_index :task_earnings, [:user_id, :status]
  end
end
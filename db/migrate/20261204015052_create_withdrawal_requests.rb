
class CreateWithdrawalRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :withdrawal_requests do |t|
      t.references :user, null: false, foreign_key: true

      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "requested"

      # Snapshot of the writer's payment details at request time
      t.string :payment_method, null: false
      t.string :account_name
      t.string :mpesa_phone
      t.string :bank_name
      t.string :bank_account_name
      t.string :bank_account_number
      t.string :bank_branch
      t.string :paypal_email

      t.datetime :requested_at, null: false
      t.datetime :reviewed_at
      t.datetime :paid_at

      # Actual combined payout details
      t.decimal :payout_amount, precision: 12, scale: 2
      t.string :payout_currency
      t.string :paid_via
      t.string :payment_reference

      t.timestamps
    end

    add_index :withdrawal_requests, [:user_id, :status]
  end
end

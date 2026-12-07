
class CreateWithdrawalRequestItems < ActiveRecord::Migration[7.1]
  def change
    create_table :withdrawal_request_items do |t|
      t.references :withdrawal_request, null: false, foreign_key: true
      t.references :task_earning, null: false, foreign_key: true

      t.decimal :allocated_payout_amount, precision: 12, scale: 2

      t.timestamps
    end

    add_index :withdrawal_request_items,
              [:withdrawal_request_id, :task_earning_id],
              unique: true,
              name: "index_withdrawal_items_on_request_and_earning"
  end
end

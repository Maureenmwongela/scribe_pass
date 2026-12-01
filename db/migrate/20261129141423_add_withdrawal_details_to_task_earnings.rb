class AddWithdrawalDetailsToTaskEarnings < ActiveRecord::Migration[7.1]
  def change

    add_column :task_earnings,
               :withdrawal_status,
               :string,
               null: false,
               default: "not_requested"

    add_column :task_earnings,
               :withdrawal_requested_at,
               :datetime

    add_column :task_earnings,
               :withdrawal_reviewed_at,
               :datetime

    add_index :task_earnings, :withdrawal_status

  end
end
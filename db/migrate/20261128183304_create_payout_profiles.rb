class CreatePayoutProfiles < ActiveRecord::Migration[7.1]
  def change
    create_table :payout_profiles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :method
      t.string :account_name
      t.string :mpesa_phone
      t.string :bank_name
      t.string :bank_account_name
      t.string :bank_account_number
      t.string :bank_branch
      t.string :paypal_email

      t.timestamps
    end
  end
end

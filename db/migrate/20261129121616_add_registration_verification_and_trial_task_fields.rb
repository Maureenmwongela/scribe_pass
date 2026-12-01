class AddRegistrationVerificationAndTrialTaskFields < ActiveRecord::Migration[7.1]
  def change

    # WRITER REGISTRATION VERIFICATION

    add_column :users,
               :registration_status,
               :string,
               null: false,
               default: "unverified"

    add_column :users,
               :registration_payment_reference,
               :string

    add_column :users,
               :registration_payment_submitted_at,
               :datetime

    add_column :users,
               :registration_verified_at,
               :datetime

    # TRIAL ASSIGNMENT IDENTIFICATION

    add_column :writing_tasks,
               :is_trial,
               :boolean,
               null: false,
               default: false

    # DATABASE INDEXES

    add_index :users, :registration_status
    add_index :writing_tasks, :is_trial

  end
end
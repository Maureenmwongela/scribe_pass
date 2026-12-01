class RenameMethodToPaymentMethodInPayoutProfiles < ActiveRecord::Migration[7.1]
  def change
    rename_column :payout_profiles, :method, :payment_method
  end
end
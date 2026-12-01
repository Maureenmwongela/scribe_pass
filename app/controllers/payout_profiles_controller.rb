class PayoutProfilesController < ApplicationController

  before_action :require_login

  def edit
    @payout_profile = current_user.payout_profile ||
                      current_user.build_payout_profile
  end

  def update
    @payout_profile = current_user.payout_profile ||
                      current_user.build_payout_profile

    if @payout_profile.update(payout_profile_params)

      redirect_to payments_path,
                  notice: "Your payment details have been saved successfully."

    else

      render :edit, status: :unprocessable_entity

    end
  end

  private

  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in to manage your payment details."
    end
  end

  def payout_profile_params
    params.require(:payout_profile).permit(
      :payment_method,
      :account_name,
      :mpesa_phone,
      :bank_name,
      :bank_account_name,
      :bank_account_number,
      :bank_branch,
      :paypal_email
    )
  end

end
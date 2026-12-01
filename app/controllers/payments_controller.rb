
class PaymentsController < ApplicationController

  before_action :require_login

  def index

    # Only the signed-in writer's earnings
    @earnings = current_user.task_earnings
                            .includes(submission: :writing_task)
                            .order(created_at: :desc)

    @pending_total = @earnings.where(
      status: "pending_review"
    ).sum(:amount)

    @available_total = @earnings.where(
      status: "available"
    ).sum(:amount)

    @paid_total = @earnings.where(
      status: "paid"
    ).sum(:amount)

    @pending_count = @earnings.where(status: "pending_review").count
    @available_count = @earnings.where(status: "available").count
    @paid_count = @earnings.where(status: "paid").count

    @payout_profile = current_user.payout_profile

  end


  # WRITER REQUESTS WITHDRAWAL

  def request_withdrawal

    if current_user.admin?
      redirect_to dashboard_path,
                  alert: "Administrator accounts cannot request writer withdrawals."
      return
    end

    unless current_user.registration_verified?
      redirect_to payments_path,
                  alert: "Your account must be verified before requesting a withdrawal."
      return
    end

    @earning = current_user.task_earnings.find_by(
      id: params[:earning_id]
    )

    unless @earning
      redirect_to payments_path,
                  alert: "Earning record not found."
      return
    end

    unless @earning.status == "available"
      redirect_to payments_path,
                  alert: "Only approved available earnings can be withdrawn."
      return
    end

    unless %w[not_requested rejected].include?(@earning.withdrawal_status)
      redirect_to payments_path,
                  alert: "This earning already has a withdrawal request or has been processed."
      return
    end

    @payout_profile = current_user.payout_profile

    unless @payout_profile&.valid?
      redirect_to edit_payout_profile_path,
                  alert: "Please complete your payment details before requesting a withdrawal."
      return
    end

    requested = false

    @earning.with_lock do

      if @earning.status == "available" &&
         %w[not_requested rejected].include?(@earning.withdrawal_status)

        @earning.update!(
          withdrawal_status: "requested",
          withdrawal_requested_at: Time.current,
          withdrawal_reviewed_at: nil
        )

        requested = true

      end

    end

    if requested
      redirect_to payments_path,
                  notice: "Your withdrawal request has been submitted successfully. It is awaiting administrator review."
    else
      redirect_to payments_path,
                  alert: "This withdrawal request could not be processed. Please refresh your Payments page."
    end

  end


  private

  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in to access your payments."
    end
  end

end

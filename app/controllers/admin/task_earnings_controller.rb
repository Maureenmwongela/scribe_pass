
module Admin

  class TaskEarningsController < ApplicationController

    before_action :require_login
    before_action :require_admin
    before_action :set_earning, only: [
      :mark_paid,
      :approve_withdrawal,
      :reject_withdrawal
    ]

    def index

      @earnings = TaskEarning.includes(
        user: :payout_profile,
        submission: :writing_task
      ).order(created_at: :desc)

      @pending_total = TaskEarning.where(
        status: "pending_review"
      ).sum(:amount)

      @available_total = TaskEarning.where(
        status: "available"
      ).sum(:amount)

      @rejected_total = TaskEarning.where(
        status: "rejected"
      ).sum(:amount)

      @paid_total = TaskEarning.where(
        status: "paid"
      ).sum(:amount)

      @pending_count = TaskEarning.where(status: "pending_review").count
      @available_count = TaskEarning.where(status: "available").count
      @paid_count = TaskEarning.where(status: "paid").count

      @withdrawal_requests_count = TaskEarning.where(
        status: "available",
        withdrawal_status: "requested"
      ).count

      @writers_count = User.where(admin: false).count

    end

    # APPROVE WITHDRAWAL

    def approve_withdrawal

      if @earning.status == "available" &&
         @earning.withdrawal_status == "requested"

        @earning.update!(
          withdrawal_status: "approved",
          withdrawal_reviewed_at: Time.current
        )

        redirect_to admin_task_earnings_path,
                    notice: "Withdrawal approved for #{@earning.user.full_name}."

      else

        redirect_to admin_task_earnings_path,
                    alert: "This withdrawal request cannot be approved."

      end

    end

    # REJECT WITHDRAWAL

    def reject_withdrawal

      if @earning.status == "available" &&
         @earning.withdrawal_status == "requested"

        @earning.update!(
          withdrawal_status: "rejected",
          withdrawal_reviewed_at: Time.current
        )

        redirect_to admin_task_earnings_path,
                    notice: "Withdrawal request rejected. The writer can submit another request."

      else

        redirect_to admin_task_earnings_path,
                    alert: "This withdrawal request cannot be rejected."

      end

    end

    # RECORD ACTUAL PAYMENT

    def mark_paid

      unless @earning.status == "available" &&
             @earning.withdrawal_status == "approved"

        redirect_to admin_task_earnings_path,
                    alert: "Only approved withdrawal requests can be paid."
        return

      end

      payout_profile = @earning.user.payout_profile

      unless payout_profile
        redirect_to admin_task_earnings_path,
                    alert: "The writer has not provided payment details."
        return
      end

      details = payment_params

      unless details[:paid_via] == payout_profile.payment_method
        redirect_to admin_task_earnings_path,
                    alert: "Payment method must match the writer's saved details."
        return
      end

      if @earning.update(
        details.merge(
          status: "paid",
          withdrawal_status: "paid",
          paid_at: Time.current
        )
      )

        redirect_to admin_task_earnings_path,
                    notice: "Payment successfully recorded for #{@earning.user.full_name}."

      else

        redirect_to admin_task_earnings_path,
                    alert: "Payment was not recorded: #{@earning.errors.full_messages.to_sentence}"

      end

    end

    private

    def set_earning
      @earning = TaskEarning.find(params[:id])
    end

    def require_login
      unless current_user
        redirect_to login_path,
                    alert: "Please log in first."
      end
    end

    def require_admin
      unless current_user&.admin?
        redirect_to dashboard_path,
                    alert: "Administrator access required."
      end
    end

    def payment_params
      params.require(:task_earning).permit(
        :payout_amount,
        :payout_currency,
        :paid_via,
        :payment_reference
      )
    end

  end

end

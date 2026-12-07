
class PaymentsController < ApplicationController

  before_action :require_login

  def index

    @earnings = current_user.task_earnings
                            .includes(submission: :writing_task)
                            .order(created_at: :desc)

    @pending_total = @earnings.where(
      status: "pending_review"
    ).sum(:amount)

    @eligible_earnings = eligible_earnings

    @available_total = @eligible_earnings.sum(:amount)
    @available_count = @eligible_earnings.count

    @paid_total = @earnings.where(
      status: "paid"
    ).sum(:amount)

    @pending_count = @earnings.where(
      status: "pending_review"
    ).count

    @paid_count = @earnings.where(
      status: "paid"
    ).count

    @payout_profile = current_user.payout_profile

    @withdrawal_requests = current_user.withdrawal_requests
                                       .includes(:withdrawal_request_items)
                                       .order(created_at: :desc)

  end


  # WRITER REQUESTS COMBINED WITHDRAWAL

  def request_combined_withdrawal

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

    @payout_profile = current_user.payout_profile

    unless @payout_profile&.valid?
      redirect_to edit_payout_profile_path,
                  alert: "Please complete your payment details before requesting a withdrawal."
      return
    end

    unless @payout_profile.persisted?
      redirect_to edit_payout_profile_path,
                  alert: "Please save your payment details before requesting a withdrawal."
      return
    end

    requested = false
    failure_message = nil

    current_user.with_lock do

      earnings = eligible_earnings

      total_amount = earnings.sum(:amount)

      if earnings.empty?

        failure_message = "You currently have no eligible earnings to withdraw."

      elsif total_amount < WithdrawalRequest::MINIMUM_WITHDRAWAL

        failure_message = "You need at least $50.00 USD in eligible earnings to request a withdrawal."
      else

        WithdrawalRequest.transaction do

          withdrawal_request = current_user.withdrawal_requests.create!(
            amount: total_amount,
            status: "requested",
            payment_method: @payout_profile.payment_method,
            account_name: @payout_profile.account_name,
            mpesa_phone: @payout_profile.mpesa_phone,
            bank_name: @payout_profile.bank_name,
            bank_account_name: @payout_profile.bank_account_name,
            bank_account_number: @payout_profile.bank_account_number,
            bank_branch: @payout_profile.bank_branch,
            paypal_email: @payout_profile.paypal_email,
            requested_at: Time.current
          )

          earnings.each do |earning|

            withdrawal_request.withdrawal_request_items.create!(
              task_earning: earning
            )

            earning.update!(
              withdrawal_status: "requested",
              withdrawal_requested_at: Time.current,
              withdrawal_reviewed_at: nil
            )

          end

          requested = true

        end

      end

    end

    if requested

      redirect_to payments_path,
                  notice: "Your combined withdrawal request has been submitted successfully and is awaiting administrator review."

    else

      redirect_to payments_path,
                  alert: failure_message || "Your withdrawal request could not be processed. Please refresh the page and try again."

    end

  rescue ActiveRecord::RecordInvalid => e

    redirect_to payments_path,
                alert: "Withdrawal request failed: #{e.record.errors.full_messages.to_sentence}"

  end





  private

  def eligible_earnings

    current_user.task_earnings
                .where(
                  status: "available",
                  withdrawal_status: %w[not_requested rejected]
                )
                .where.not(
                  id: WithdrawalRequestItem
                    .joins(:withdrawal_request)
                    .where(
                      withdrawal_requests: {
                        status: %w[requested approved]
                      }
                    )
                    .select(:task_earning_id)
                )

  end


  def require_login

    unless current_user
      redirect_to login_path,
                  alert: "Please log in to access your payments."
    end

  end

end

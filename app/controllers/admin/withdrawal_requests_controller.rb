
class Admin::WithdrawalRequestsController < ApplicationController
    before_action :require_login
    before_action :require_admin
    before_action :set_withdrawal_request,
                  only: [:approve, :reject, :mark_paid]

    def index
      @withdrawal_requests = WithdrawalRequest
        .includes(:user, withdrawal_request_items: :task_earning)
        .order(requested_at: :desc)
    end

    def approve
      approved = false

      @withdrawal_request.with_lock do
        if @withdrawal_request.status == "requested"
          @withdrawal_request.withdrawal_request_items.each do |item|
            earning = item.task_earning

            unless earning.status == "available" &&
                   earning.withdrawal_status == "requested"
              raise ActiveRecord::Rollback
            end
          end

          @withdrawal_request.update!(
            status: "approved",
            reviewed_at: Time.current
          )

          @withdrawal_request.task_earnings.each do |earning|
            earning.update!(
              withdrawal_status: "approved",
              withdrawal_reviewed_at: Time.current
            )
          end

          approved = true
        end
      end

      if approved
        redirect_to admin_withdrawal_requests_path,
                    notice: "Withdrawal request approved successfully."
      else
        redirect_to admin_withdrawal_requests_path,
                    alert: "This request could not be approved. Check its status and earnings."
      end
    rescue ActiveRecord::RecordInvalid => e
      redirect_to admin_withdrawal_requests_path, alert: e.message
    end

    def reject
      rejected = false

      @withdrawal_request.with_lock do
        if %w[requested approved].include?(@withdrawal_request.status)
          @withdrawal_request.update!(
            status: "rejected",
            reviewed_at: Time.current
          )

          @withdrawal_request.task_earnings.each do |earning|
            earning.update!(
              withdrawal_status: "rejected",
              withdrawal_reviewed_at: Time.current
            )
          end

          rejected = true
        end
      end

      if rejected
        redirect_to admin_withdrawal_requests_path,
                    notice: "Withdrawal request rejected. The earnings are available for a future request."
      else
        redirect_to admin_withdrawal_requests_path,
                    alert: "This request cannot be rejected in its current status."
      end
    rescue ActiveRecord::RecordInvalid => e
      redirect_to admin_withdrawal_requests_path, alert: e.message
    end

    def mark_paid
      paid = false

      @withdrawal_request.with_lock do
        if @withdrawal_request.status == "approved"
          items = @withdrawal_request.withdrawal_request_items.includes(:task_earning).to_a

          payment = payment_params
          payout_amount = BigDecimal(payment[:payout_amount].to_s)
          payout_currency = payment[:payout_currency]
          paid_via = payment[:paid_via]
          payment_reference = payment[:payment_reference].to_s.strip

          total_earning_amount = items.sum do |item|
            item.task_earning.amount
          end

          valid_payment =
            payout_amount.positive? &&
            %w[USD KES].include?(payout_currency) &&
            %w[mpesa bank paypal].include?(paid_via) &&
            paid_via == @withdrawal_request.payment_method &&
            payment_reference.present? &&
            items.any? &&
            items.all? { |item| item.task_earning.user_id == @withdrawal_request.user_id } &&
            total_earning_amount == @withdrawal_request.amount

          if valid_payment
            items.each do |item|
              earning = item.task_earning

              unless earning.status == "available" &&
                     earning.withdrawal_status == "approved"
                raise ActiveRecord::Rollback
              end
            end

            remaining_amount = payout_amount

            items.each_with_index do |item, index|
              earning = item.task_earning

              if index == items.length - 1
                allocated_amount = remaining_amount.round(2)
              else
                allocated_amount = (
                  payout_amount * earning.amount / total_earning_amount
                ).round(2)

                remaining_amount -= allocated_amount
              end

              item.update!(
                allocated_payout_amount: allocated_amount
              )

              earning.update!(
                status: "paid",
                withdrawal_status: "paid",
                payout_amount: allocated_amount,
                payout_currency: payout_currency,
                paid_via: paid_via,
                payment_reference: payment_reference,
                paid_at: Time.current
              )
            end

            @withdrawal_request.update!(
              status: "paid",
              payout_amount: payout_amount,
              payout_currency: payout_currency,
              paid_via: paid_via,
              payment_reference: payment_reference,
              paid_at: Time.current
            )

            paid = true
          end
        end
      end

      if paid
        redirect_to admin_withdrawal_requests_path,
                    notice: "Withdrawal payment recorded successfully."
      else
        redirect_to admin_withdrawal_requests_path,
                    alert: "Payment could not be recorded. Check the request status and payment details."
      end
    rescue ActiveRecord::RecordInvalid, ArgumentError => e
      redirect_to admin_withdrawal_requests_path, alert: e.message
    end

    private

    def set_withdrawal_request
      @withdrawal_request = WithdrawalRequest
        .includes(withdrawal_request_items: :task_earning)
        .find(params[:id])
    end

    def require_login
      unless current_user
        redirect_to login_path,
                    alert: "Please log in to continue."
      end
    end

    def require_admin
      unless current_user&.admin?
        redirect_to dashboard_path,
                    alert: "You are not authorized to access this page."
      end
    end

    def payment_params
      params.require(:withdrawal_request).permit(
        :payout_amount,
        :payout_currency,
        :paid_via,
        :payment_reference
      )
    end
  end

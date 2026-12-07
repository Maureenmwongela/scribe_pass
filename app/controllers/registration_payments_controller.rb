
class RegistrationPaymentsController < ApplicationController

  before_action :require_login
  before_action :require_writer

  # DISPLAY PAYMENT PAGE
  def new
    if current_user.registration_verified?
      redirect_to dashboard_path,
                  notice: "Your ScribePass account is already verified."
      return
    end

    if current_user.registration_payment_submitted?
      redirect_to dashboard_path,
                  notice: "Your registration payment is awaiting administrator verification."
      return
    end

    @payment_reference = current_user.registration_payment_reference
  end

  # SEND PAYMENT DETAILS TO WRITER
  def prompt
    return_path = if params[:reason] == "withdrawal"
                    payments_path
                  else
                    writing_tasks_path
                  end

    if current_user.registration_verified?
      redirect_to return_path,
                  notice: "Your account is already verified."
      return
    end

    if current_user.registration_payment_submitted?
      redirect_to return_path,
                  notice: "Your registration payment is already awaiting verification."
      return
    end

    reason = if params[:reason] == "withdrawal"
               "Requesting withdrawal of the approved trial reward"
             else
               "Unlocking additional writing assignments"
             end

             begin
              RegistrationMailer.payment_prompt_confirmation(
                current_user,
                reason
              ).deliver_now

            rescue StandardError => e
              Rails.logger.error(
                "Registration payment email failed: #{e.class}: #{e.message}"
              )

              redirect_to return_path,
                          alert: "We could not send your payment details. Please try again."
              return
            end

            redirect_to return_path,
                        notice: "Check your email for the payment details."
  end

  # SUBMIT PAYMENT TRANSACTION REFERENCE
  def create
    if current_user.registration_verified?
      redirect_to dashboard_path,
                  notice: "Your account is already verified."
      return
    end

    if current_user.registration_payment_submitted?
      redirect_to dashboard_path,
                  alert: "Your payment is already awaiting verification."
      return
    end

    unless %w[unverified payment_rejected].include?(
      current_user.registration_status
    )
      redirect_to dashboard_path,
                  alert: "Your registration payment cannot be submitted at this time."
      return
    end

    reference = registration_payment_params[:reference].to_s.strip

    if reference.length < 4 || reference.length > 80
      @payment_reference = reference
      flash.now[:alert] = "Enter a valid transaction reference."
      render :new, status: :unprocessable_entity
      return
    end

    if current_user.update(
      registration_payment_reference: reference,
      registration_payment_submitted_at: Time.current,
      registration_status: "payment_submitted",
      registration_verified_at: nil
    )
      redirect_to dashboard_path,
                  notice: "Your payment reference has been submitted. Your account is awaiting administrator verification."
    else
      @payment_reference = reference
      flash.now[:alert] = current_user.errors.full_messages.to_sentence

      render :new, status: :unprocessable_entity
    end
  end

  private

  # REQUIRE LOGIN
  def require_login
    unless current_user
      redirect_to login_path,
                  alert: "Please log in first."
    end
  end

  # PREVENT ADMINISTRATORS FROM USING WRITER PAYMENT REGISTRATION
  def require_writer
    if current_user&.admin?
      redirect_to dashboard_path,
                  alert: "Administrator accounts do not require writer registration verification."
    end
  end

  # PERMITTED PARAMETERS
  def registration_payment_params
    params.require(:registration_payment).permit(:reference)
  end

end

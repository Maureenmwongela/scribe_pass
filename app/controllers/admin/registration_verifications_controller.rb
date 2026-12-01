
module Admin

  class RegistrationVerificationsController < ApplicationController

    before_action :require_login
    before_action :require_admin
    before_action :set_writer, only: [:verify, :reject]

    def index
      @writers = User.where(admin: false)
                     .where.not(registration_status: "unverified")
                     .order(
                       registration_payment_submitted_at: :desc,
                       created_at: :desc
                     )

      @pending_count = User.where(
        admin: false,
        registration_status: "payment_submitted"
      ).count

      @verified_count = User.where(
        admin: false,
        registration_status: "verified"
      ).count

      @rejected_count = User.where(
        admin: false,
        registration_status: "payment_rejected"
      ).count
    end

    def verify
      verified = false

      @writer.with_lock do
        if @writer.registration_status == "payment_submitted" &&
           @writer.registration_payment_reference.present?

          @writer.update!(
            registration_status: "verified",
            registration_verified_at: Time.current
          )

          verified = true
        end
      end

      if verified
        redirect_to admin_registration_verifications_path,
                    notice: "#{@writer.full_name}'s account has been verified successfully."
      else
        redirect_to admin_registration_verifications_path,
                    alert: "This writer's payment is not awaiting verification."
      end
    end

    def reject
      rejected = false

      @writer.with_lock do
        if @writer.registration_status == "payment_submitted"

          @writer.update!(
            registration_status: "payment_rejected",
            registration_verified_at: nil
          )

          rejected = true
        end
      end

      if rejected
        redirect_to admin_registration_verifications_path,
                    notice: "The registration payment for #{@writer.full_name} was rejected."
      else
        redirect_to admin_registration_verifications_path,
                    alert: "This writer's payment is not awaiting verification."
      end
    end

    private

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

    def set_writer
      @writer = User.where(admin: false).find(params[:id])
    end

  end

end

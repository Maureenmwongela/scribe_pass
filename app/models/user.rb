class User < ApplicationRecord
  REGISTRATION_FEE_KES = 500

  has_secure_password

  generates_token_for :password_reset, expires_in: 15.minutes do
    password_digest
  end

  has_many :submissions, dependent: :destroy
  has_many :task_earnings, dependent: :restrict_with_error
  has_many :withdrawal_requests, dependent: :restrict_with_error
  has_one :payout_profile, dependent: :destroy

  REGISTRATION_STATUSES = %w[
    unverified
    payment_submitted
    verified
    payment_rejected
  ].freeze

  validates :full_name, presence: true

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :registration_status,
            inclusion: { in: REGISTRATION_STATUSES }

  validates :password,
            length: { minimum: 8 },
            format: {
              with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9\s])/,
              message: "must contain an uppercase letter, a lowercase letter, a number and a special character."
            },
            if: :password_required?

  # Registration status helpers

  def registration_verified?
    registration_status == "verified"
  end

  def registration_payment_submitted?
    registration_status == "payment_submitted"
  end

    # All registered writers can access published paid assignments.
  # Verification is required for withdrawals, not task access.

  def can_access_paid_tasks?
    true
  end
  private

  def password_required?
    password_digest.nil? || password.present?
  end

end
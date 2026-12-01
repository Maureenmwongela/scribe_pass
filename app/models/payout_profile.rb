class PayoutProfile < ApplicationRecord

  belongs_to :user

  PAYMENT_METHODS = %w[
    mpesa
    bank
    paypal
  ].freeze

  validates :user_id, uniqueness: true

  validates :payment_method,
            inclusion: { in: PAYMENT_METHODS }

  # M-Pesa validation

  with_options if: :mpesa? do |profile|
    profile.validates :account_name, presence: true
    profile.validates :mpesa_phone, presence: true
  end

  # Bank transfer validation

  with_options if: :bank? do |profile|
    profile.validates :bank_name, presence: true
    profile.validates :bank_account_name, presence: true
    profile.validates :bank_account_number, presence: true
  end

  # PayPal validation

  with_options if: :paypal? do |profile|
    profile.validates :paypal_email,
                      presence: true,
                      format: { with: URI::MailTo::EMAIL_REGEXP }
  end

  # Payment method identification

  def mpesa?
    payment_method == "mpesa"
  end

  def bank?
    payment_method == "bank"
  end

  def paypal?
    payment_method == "paypal"
  end

end
class User < ApplicationRecord

  has_secure_password

  has_many :submissions, dependent: :destroy

  validates :full_name, presence: true

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :password,
            length: { minimum: 8 },
            format: {
              with: /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9\s])/,
              message: "must contain an uppercase letter, a lowercase letter, a number and a special character."
            },
            if: :password_required?

  private

  def password_required?
    password_digest.nil? || password.present?
  end

end
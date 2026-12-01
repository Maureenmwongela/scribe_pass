
class PasswordResetMailer < ApplicationMailer

    def reset_email(user)
      @user = user
      @reset_url = edit_password_reset_url(token: @token = user.generate_token_for(:password_reset))
  
      mail(
        to: @user.email,
        subject: "Reset Your ScribePass Password"
      )
    end
  
  end
  
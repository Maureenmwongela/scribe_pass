# Preview all emails at http://localhost:3000/rails/mailers/registration_mailer
class RegistrationMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/registration_mailer/welcome
  def welcome
    RegistrationMailer.welcome
  end

  # Preview this email at http://localhost:3000/rails/mailers/registration_mailer/membership_details
  def membership_details
    RegistrationMailer.membership_details
  end

end

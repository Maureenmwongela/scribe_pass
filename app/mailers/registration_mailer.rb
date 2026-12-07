
class RegistrationMailer < ApplicationMailer
  default from: "ScribePass <scribepas@gmail.com>"

  # WELCOME EMAIL
  def welcome(user)
    @user = user

    mail(
      to: @user.email,
      subject: "Welcome to ScribePass - Your Account Is Ready"
    )
  end

  # ADMIN NOTIFICATION OF PAYMENT PROMPT
  def payment_prompt_requested(user, reason)
    amount = User::REGISTRATION_FEE_KES

    body = <<~MESSAGE
      A writer has requested ScribePass payment instructions.

      Writer: #{user.full_name}
      Email: #{user.email}
      Registration fee: KES #{amount}
      Reason: #{reason}
    MESSAGE

    mail(
      to: "scribepas@gmail.com",
      subject: "ScribePass - Payment Instructions Requested",
      body: body
    )
  end

  # SEND PAYMENT INSTRUCTIONS TO WRITER
  def payment_prompt_confirmation(user, reason)
    amount = User::REGISTRATION_FEE_KES
    payment = Rails.application.config.x.registration_payment

    body = <<~MESSAGE
      Hello #{user.full_name},

      Thank you for choosing ScribePass Writers.

      Please pay the one-time registration fee of KES #{amount}
      using the M-Pesa PayBill details below.

      PAYMENT DETAILS

      Payment Method: M-Pesa
      PayBill Number: #{payment[:paybill_number]}
      Account Number: #{payment[:account_number]}
      Account Name: #{payment[:account_name]}
      Amount: KES #{amount}

      HOW TO PAY

      1. Open your M-Pesa menu.
      2. Select Lipa na M-Pesa.
      3. Select PayBill.
      4. Enter Business Number: #{payment[:paybill_number]}.
      5. Enter Account Number: #{payment[:account_number]}.
      6. Enter Amount: KES #{amount}.
      7. Confirm the payment details and complete payment.
      8. Keep your M-Pesa confirmation message.

      AFTER PAYMENT

      Return to ScribePass and select Submit My Payment Reference.

      Enter your M-Pesa transaction code and submit it
      for administrator verification.

      Your account will be verified after payment is confirmed.

      Never share your M-Pesa PIN or account password.

      Request reason: #{reason}

      Thank you.

      ScribePass Administration
    MESSAGE

    mail(
      to: user.email,
      subject: "ScribePass Writers - M-Pesa Payment Instructions",
      body: body
    )
  end
end

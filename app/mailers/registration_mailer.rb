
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


  # NOTIFY ADMINISTRATOR OF PAYMENT PROMPT REQUEST

  def payment_prompt_requested(user, reason)

    amount = User::REGISTRATION_FEE_KES

    body = <<~MESSAGE
      A writer has requested ScribePass registration payment instructions.

      WRITER DETAILS

      Name: #{user.full_name}
      Email: #{user.email}
      User ID: #{user.id}

      Registration fee: KES #{amount}

      Reason:
      #{reason}

      TEMPORARY TEST PAYMENT DETAILS

      Payment Method: M-Pesa Paybill
      Paybill Number: 714777
      Account Number: 0768737448
      Account Name: Maureen
      Amount: KES #{amount}

      Please note that these are temporary test payment details.

    MESSAGE

    mail(
      to: "scribepas@gmail.com",
      subject: "ScribePass - Registration Payment Prompt Requested",
      body: body
    )

  end


  # SEND PAYMENT INSTRUCTIONS TO WRITER

  def payment_prompt_confirmation(user, reason)

    amount = User::REGISTRATION_FEE_KES

    body = <<~MESSAGE
      Hello #{user.full_name},

      Thank you for choosing ScribePass Writers.

      To activate your writer account and unlock additional writing
      assignments, please complete the one-time registration payment.

      REGISTRATION FEE: KES #{amount}

      TEMPORARY TEST PAYMENT DETAILS

      Payment Method: M-Pesa Paybill
      Paybill Number: 714777
      Account Number: 0768737448
      Account Name: Maureen
      Amount: KES #{amount}

      HOW TO PAY

      1. Open your M-Pesa menu.
      2. Select Lipa na M-Pesa.
      3. Select Paybill.
      4. Enter Business Number: 714777.
      5. Enter Account Number: 0768737448.
      6. Enter Amount: KES #{amount}.
      7. Confirm that the recipient details are correct.
      8. Complete the payment and keep your confirmation message.

      AFTER PAYMENT

      Return to ScribePass and select Submit My Payment Reference.

      Enter your M-Pesa transaction code and submit it
      for administrator verification.

      Once the administrator confirms receipt:

      - Your writer account will be verified.
      - Additional writing assignments will be unlocked.
      - Your approved $10 USD trial reward will become
        eligible for withdrawal requests.

      Your account will only be activated after your payment
      has been independently confirmed.

      IMPORTANT

      These are temporary test payment details.
      The official ScribePass payment destination will replace them.

      Never share your M-Pesa PIN or account password.

      Request reason:
      #{reason}

      Thank you for choosing ScribePass Writers.

      ScribePass Administration
    MESSAGE

    mail(
      to: user.email,
      subject: "ScribePass Writers - Pay KES #{amount} to Activate Your Account",
      body: body
    )

  end

end

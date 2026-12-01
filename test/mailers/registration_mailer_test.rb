require "test_helper"

class RegistrationMailerTest < ActionMailer::TestCase
  setup do
    ActionMailer::Base.default_url_options = { host: "example.com" }

    @user = User.new(
      full_name: "Test Writer",
      email: "writer@example.com",
      password: "Password123!"
    )
  end

  test "welcome email" do
    mail = RegistrationMailer.welcome(@user)

    assert_equal "Welcome to ScribePass - Your Account Is Ready", mail.subject
    assert_equal ["writer@example.com"], mail.to
    assert_equal ["scribepas@gmail.com"], mail.from
  end

  test "payment prompt confirmation email" do
    mail = RegistrationMailer.payment_prompt_confirmation(@user, "Testing")

    assert_equal ["writer@example.com"], mail.to
    assert_match(/REGISTRATION FEE/i, mail.body.encoded)
  end
end
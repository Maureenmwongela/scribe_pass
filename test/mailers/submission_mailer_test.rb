
require "test_helper"

class SubmissionMailerTest < ActionMailer::TestCase
  setup do
    @user = users(:one)
    @writing_task = writing_tasks(:one)

    @submission = Submission.new(
      user: @user,
      writing_task: @writing_task,
      content: "This is a test summary.",
      created_at: Time.current
    )
  end
  test "submitted email" do
    mail = SubmissionMailer.submitted(@submission)

    assert_equal "ScribePass - Assignment Successfully Submitted", mail.subject
    assert_equal [@user.email], mail.to
    assert_equal ["scribepas@gmail.com"], mail.from
  end

  test "selected email" do
    mail = SubmissionMailer.selected(@submission)

    assert_equal "Congratulations! Welcome to ScribePass Writers", mail.subject
    assert_equal [@user.email], mail.to
    assert_equal ["scribepas@gmail.com"], mail.from
  end
end

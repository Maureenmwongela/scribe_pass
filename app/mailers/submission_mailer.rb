class SubmissionMailer < ApplicationMailer

  default from: "ScribePass <scribepas@gmail.com>"

  def submitted(submission)
    @submission = submission
    @user = submission.user
    @writing_task = submission.writing_task

    mail(
      to: @user.email,
      subject: "ScribePass - Assignment Successfully Submitted"
    )
  end

end
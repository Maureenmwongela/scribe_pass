class Submission < ApplicationRecord

  belongs_to :user
  belongs_to :writing_task

  validates :content, presence: true
  validates :status, inclusion: {
    in: %w[pending reviewed],
    message: "must be pending or reviewed"
  }

end
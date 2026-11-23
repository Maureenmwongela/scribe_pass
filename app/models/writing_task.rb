class WritingTask < ApplicationRecord
    has_many :submissions, dependent: :destroy
    validates :title, presence: true
    validates :description, presence: true
    validates :instructions, presence: true
  
    validates :status, inclusion: {
      in: %w[draft published],
      message: "must be draft or published"
    }
  
  end
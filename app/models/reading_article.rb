class ReadingArticle < ApplicationRecord

  belongs_to :writing_task

  validates :title, presence: true

  validates :url,
            presence: true,
            format: {
              with: /\Ahttps?:\/\/\S+\z/i,
              message: "must be a valid HTTP or HTTPS link"
            }

  validates :position,
            numericality: { only_integer: true },
            allow_nil: true

end
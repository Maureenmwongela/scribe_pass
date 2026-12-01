class AddArticleFieldsToWritingTasks < ActiveRecord::Migration[7.1]
  def change
    add_column :writing_tasks, :article_title, :string
    add_column :writing_tasks, :article_url, :string
    add_column :writing_tasks, :category, :string
    add_column :writing_tasks, :max_words, :integer, default: 500, null: false
  end
end
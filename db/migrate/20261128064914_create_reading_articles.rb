class CreateReadingArticles < ActiveRecord::Migration[7.1]
  def change
    create_table :reading_articles do |t|
      t.references :writing_task, null: false, foreign_key: true
      t.string :title
      t.string :url
      t.string :category
      t.text :description
      t.integer :position

      t.timestamps
    end
  end
end

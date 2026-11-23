class CreateWritingTasks < ActiveRecord::Migration[7.1]
  def change
    create_table :writing_tasks do |t|
      t.string :title
      t.text :description
      t.text :instructions
      t.string :status

      t.timestamps
    end
  end
end

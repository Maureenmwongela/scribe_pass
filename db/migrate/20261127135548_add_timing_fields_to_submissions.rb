class AddTimingFieldsToSubmissions < ActiveRecord::Migration[7.1]
  def change
    add_column :submissions, :started_at, :datetime
    add_column :submissions, :deadline_at, :datetime
    add_column :submissions, :submitted_at, :datetime
    add_column :submissions, :auto_submitted, :boolean, default: false, null: false
  end
end

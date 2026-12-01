class AddTimeLimitMinutesToWritingTasks < ActiveRecord::Migration[7.1]
  def change
    add_column :writing_tasks, :time_limit_minutes, :integer
  end
end

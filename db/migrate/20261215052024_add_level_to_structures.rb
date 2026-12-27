class AddLevelToStructures < ActiveRecord::Migration[7.1]
  def change
    add_column :structures, :level, :integer, default: 1, null: false
  end
end
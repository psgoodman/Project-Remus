class AddGameDayToGalaxies < ActiveRecord::Migration[7.1]
  def change
    add_column :galaxies, :game_day, :integer, default: 0, null: false
  end
end

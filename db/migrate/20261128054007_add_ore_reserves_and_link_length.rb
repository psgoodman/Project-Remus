class AddOreReservesAndLinkLength < ActiveRecord::Migration[7.1]
  def change
    add_column :systems, :ore_reserves, :integer, null: false, default: 0
    add_column :links, :length, :integer, null: false, default: 5
  end
end
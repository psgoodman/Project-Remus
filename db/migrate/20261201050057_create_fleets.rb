class CreateFleets < ActiveRecord::Migration[7.1]
  def change
    create_table :fleets do |t|
      t.references :commander, null: false, foreign_key: true
      t.references :origin_system, null: false,
        foreign_key: { to_table: :systems }
      t.references :destination_system, null: false,
        foreign_key: { to_table: :systems }

      t.string :name, null: false
      t.integer :distance_remaining, null: false, default: 0
      t.integer :credits, null: false, default: 0
      t.integer :bioplasm, null: false, default: 0
      t.jsonb :cargo, null: false, default: {}
      t.text :standing_orders

      t.timestamps
    end

    add_index :fleets, [:commander_id, :name], unique: true
  end
end

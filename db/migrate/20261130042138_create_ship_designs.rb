class CreateShipDesigns < ActiveRecord::Migration[7.1]
  def change
    create_table :ship_designs do |t|
      t.references :galaxy, null: false, foreign_key: true
      t.references :creator, null: true,
        foreign_key: { to_table: :commanders, on_delete: :nullify }

      t.string :name, null: false
      t.string :code, null: false
      t.text :description
      t.text :special_modules

      t.integer :projectile_attack, null: false, default: 0
      t.integer :projectile_defense, null: false, default: 0
      t.integer :beam_attack, null: false, default: 0
      t.integer :beam_defense, null: false, default: 0
      t.integer :jump_power, null: false, default: 1
      t.integer :mining, null: false, default: 0
      t.integer :construction, null: false, default: 0
      t.integer :cargo_capacity, null: false
      t.integer :size, null: false

      t.integer :purchase_price
      t.jsonb :resource_costs, null: false, default: {}
      t.integer :build_days

      t.timestamps
    end

    add_index :ship_designs, [:galaxy_id, :code], unique: true
    add_index :ship_designs, [:galaxy_id, :name], unique: true
  end
end
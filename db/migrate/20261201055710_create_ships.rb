class CreateShips < ActiveRecord::Migration[7.1]
  def change
    create_table :ships do |t|
      t.references :fleet, null: false, foreign_key: true
      t.references :ship_design, null: false, foreign_key: true
      t.string :name
      t.string :status, null: false, default: "active"
      t.timestamps
    end

    add_reference :fleets, :flagship,
      null: true,
      foreign_key: { to_table: :ships, on_delete: :nullify }
  end
end

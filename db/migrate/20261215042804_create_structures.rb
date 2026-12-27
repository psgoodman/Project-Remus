class CreateStructures < ActiveRecord::Migration[7.1]
  def change
    create_table :structures do |t|
      t.references :system, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :name, null: false
      t.references :owner, foreign_key: { to_table: :commanders, on_delete: :nullify }
      t.references :parent, foreign_key: { to_table: :structures, on_delete: :cascade }
      t.string :status, null: false, default: "online"
      t.integer :build_progress, null: false, default: 0
      t.integer :build_total, null: false, default: 0
      t.jsonb :data, null: false, default: {}
      t.timestamps
    end

    add_index :structures, [:system_id, :kind]
  end
end

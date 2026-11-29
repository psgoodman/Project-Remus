class CreateCommanders < ActiveRecord::Migration[7.1]
  def change
    create_table :commanders do |t|
      t.references :user, null: false, foreign_key: true
      t.references :galaxy, null: false, foreign_key: true
      t.string :name, null: false
      t.string :status, null: false, default: "active"
      t.timestamps
    end

    add_index :commanders, [:galaxy_id, :name], unique: true
    add_index :commanders, [:user_id, :galaxy_id],
      unique: true,
      where: "status = 'active'",
      name: "index_commanders_one_active_per_user_and_galaxy"
  end
end
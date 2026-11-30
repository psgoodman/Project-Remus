class RemoveFactionsUnitsAndOldSystemStats < ActiveRecord::Migration[7.1]
  def up
    remove_column :systems, :census
    remove_column :systems, :max_census
    remove_column :systems, :raw
    remove_column :systems, :infrastructure
    remove_column :systems, :faction_id
    drop_table :units
    drop_table :unit_classes
    drop_table :factions
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
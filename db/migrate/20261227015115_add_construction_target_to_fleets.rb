class AddConstructionTargetToFleets < ActiveRecord::Migration[7.1]
  def change
    add_reference :fleets, :construction_target,
      foreign_key: { to_table: :structures, on_delete: :nullify }
  end
end
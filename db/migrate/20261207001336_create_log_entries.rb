class CreateLogEntries < ActiveRecord::Migration[7.1]
  def change
    create_table :log_entries do |t|
      t.references :galaxy, null: false, foreign_key: true
      t.references :subject, polymorphic: true
      t.string :subject_name, null: false
      t.integer :game_day, null: false
      t.string :kind, null: false
      t.jsonb :changes_data, null: false, default: {}
      t.string :summary, null: false
      t.timestamps
    end

    add_index :log_entries, [:galaxy_id, :game_day]
  end
end

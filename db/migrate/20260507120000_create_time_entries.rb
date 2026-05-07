class CreateTimeEntries < ActiveRecord::Migration[8.2]
  def change
    create_table :time_entries, id: :uuid do |t|
      t.uuid    :account_id,       null: false
      t.uuid    :card_id,          null: false
      t.uuid    :creator_id,       null: false
      t.integer :duration_hours,   null: false, default: 0
      t.integer :duration_minutes, null: false, default: 0
      t.text    :activity
      t.boolean :done,             null: false, default: false
      t.integer :project_id

      t.timestamps
    end

    add_index :time_entries, :account_id
    add_index :time_entries, :card_id
    add_index :time_entries, :creator_id
  end
end

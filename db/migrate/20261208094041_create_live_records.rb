class CreateLiveRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :live_records do |t|
      t.references :artist, null: false, foreign_key: true
      t.date :event_date, null: false
      t.string :place
      t.text :memo

      t.timestamps
    end
  end
end

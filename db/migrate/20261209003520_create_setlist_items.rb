class CreateSetlistItems < ActiveRecord::Migration[8.1]
  def change
    create_table :setlist_items do |t|
      t.references :live_record, null: false, foreign_key: true
      t.references :song, null: false, foreign_key: true
      t.integer :position

      t.timestamps
    end
  end
end

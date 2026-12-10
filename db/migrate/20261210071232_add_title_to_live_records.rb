class AddTitleToLiveRecords < ActiveRecord::Migration[8.1]
  def change
    add_column :live_records, :title, :string
  end
end

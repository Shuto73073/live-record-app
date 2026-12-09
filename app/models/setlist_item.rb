class SetlistItem < ApplicationRecord
  belongs_to :live_record
  belongs_to :song
end

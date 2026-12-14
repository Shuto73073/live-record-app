FactoryBot.define do
  factory :setlist_item do
    live_record
    song { association :song, artist: live_record.artist }
  end
end

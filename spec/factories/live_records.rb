FactoryBot.define do
  factory :live_record do
    event_date { Date.new(2026, 1, 1) }
    title { "テストライブ" }
    place { "テスト会場" }
    artist
  end
end

FactoryBot.define do
  factory :song do
    sequence(:title) { |n| "曲#{n}" }
    artist
  end
end

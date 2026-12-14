FactoryBot.define do
  factory :artist do
    sequence(:name) { |n| "アーティスト#{n}" }
    user
  end
end

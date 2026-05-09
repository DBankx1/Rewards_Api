FactoryBot.define do
  factory :user do
    name                  { Faker::Name.name }
    sequence(:email)      { |n| "user#{n}@example.com" }
    password              { "password123" }
    password_confirmation { "password123" }
    points_balance        { 10_000 }
  end
end

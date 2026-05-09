FactoryBot.define do
  factory :redemption do
    association :user
    association :reward
    points_cost     { reward.points_cost }
    idempotency_key { SecureRandom.uuid }
    status          { :completed }
  end

  trait :pending do
    status { :pending }
  end

  trait :processing do
    status { :processing }
  end

  trait :completed do
    status { :completed }
  end

  trait :failed do
    status { :failed }
  end

  trait :reversed do
    status { :reversed }
  end
end

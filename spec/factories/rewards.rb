FactoryBot.define do
  factory :reward do
    association :category
    name           { Faker::Commerce.product_name }
    points_cost    { 1_000 }
    stock_quantity { 10 }
    status         { :active }
  end

  trait :active do
    status { :active }
  end

  trait :inactive do
    status { :inactive }
  end

  trait :unlimited_stock do
    stock_quantity { nil }
  end

  trait :out_of_stock do
    stock_quantity { 0 }
    status { :out_of_stock }
  end
end

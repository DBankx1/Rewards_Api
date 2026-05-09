puts "Seeding data..."

PointLedger.delete_all
Redemption.delete_all
Reward.delete_all
Category.delete_all
User.delete_all

categories = [
  { name: "Electronics",    description: "Gadgets and tech accessories",      position: 1 },
  { name: "Food & Drink",   description: "Coffees, snacks, restaurant cards", position: 2 },
  { name: "Travel",         description: "Hotel stays and flight upgrades",   position: 3 },
  { name: "Entertainment",  description: "Streaming, gaming, and events",     position: 4 },
  { name: "Wellness",       description: "Spa, fitness, and self-care",       position: 5 }
].map { |attrs| Category.create!(attrs) }

puts "Created #{categories.count} categories"

reward_data = [
  { category: categories[0], name: "Wireless Earbuds",         points_cost: 5_000,  stock_quantity: 50  },
  { category: categories[0], name: "USB-C Hub",                points_cost: 2_500,  stock_quantity: 100 },
  { category: categories[0], name: "Mechanical Keyboard",      points_cost: 8_000,  stock_quantity: 20  },
  { category: categories[0], name: "4K Webcam",                points_cost: 6_500,  stock_quantity: 30  },
  { category: categories[1], name: "Specialty Coffee Bag",     points_cost: 800,    stock_quantity: nil },
  { category: categories[1], name: "$25 Restaurant Gift Card", points_cost: 2_000,  stock_quantity: nil },
  { category: categories[1], name: "Premium Tea Collection",   points_cost: 600,    stock_quantity: 200 },
  { category: categories[2], name: "Airport Lounge Day Pass",  points_cost: 10_000, stock_quantity: 50  },
  { category: categories[2], name: "Hotel Upgrade Voucher",    points_cost: 15_000, stock_quantity: 25  },
  { category: categories[3], name: "Streaming Month (Any)",    points_cost: 1_200,  stock_quantity: nil },
  { category: categories[3], name: "Video Game Credit $20",    points_cost: 1_800,  stock_quantity: nil },
  { category: categories[4], name: "Spa Day Pass",             points_cost: 12_000, stock_quantity: 15  },
  { category: categories[4], name: "Yoga Class 10-Pack",       points_cost: 4_000,  stock_quantity: 40  }
]

rewards = reward_data.map { |attrs| Reward.create!(attrs.merge(status: :active)) }
puts "Created #{rewards.count} rewards"


admin = User.create!(
  name:                  "Admin User",
  email:                 "admin@example.com",
  password:              "password123",
  password_confirmation: "password123",
  points_balance:        50_000
)

users = 5.times.map do |i|
  User.create!(
    name:                  Faker::Name.name,
    email:                 "user#{i + 1}@example.com",
    password:              "password123",
    password_confirmation: "password123",
    points_balance:        rand(1_000..20_000)
  )
end

# Add a pre-locked user for testing
User.create!(
  name:                  "Locked User",
  email:                 "locked@example.com",
  password:              "password123",
  password_confirmation: "password123",
  points_balance:        0,
  failed_attempts:       5,
  locked_at:             Time.current
)

all_users = [ admin ] + users
puts "Created #{all_users.count} users"

all_users.each do |user|
  PointLedger.create!(
    user:             user,
    transaction_type: :earned,
    amount:           user.points_balance,
    balance_after:    user.points_balance,
    description:      "Welcome bonus"
  )
end

puts "Created point ledger entries"
puts "Done! Seed data ready."

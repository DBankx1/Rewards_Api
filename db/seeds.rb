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
  { name: "Wellness",       description: "Spa, fitness, and self-care",       position: 5 },
  { name: "Home & Living", description: "Smart home essentials and decor", position: 6 },
  { name: "Fashion", description: "Apparel, accessories, and style upgrades", position: 7 },
  { name: "Learning", description: "Courses, books, and skill-building tools", position: 8 },
  { name: "Outdoor & Sports", description: "Adventure gear and fitness equipment", position: 9 },
  { name: "Productivity", description: "Workspace tools and efficiency boosters", position: 10 }
].map { |attrs| Category.create!(attrs) }

puts "Created #{categories.count} categories"

reward_data = [
  { category: categories[0], name: "Wireless Earbuds",         points_cost: 5_000,  stock_quantity: 50, image_url: "https://images.unsplash.com/photo-1627989580309-bfaf3e58af6f", description: "Make your ears groove!"  },
  { category: categories[0], name: "USB-C Hub",                points_cost: 2_500,  stock_quantity: 100, image_url: "https://images.unsplash.com/photo-1627989580309-bfaf3e58af6f", description: "Make your ears groove!"  },
  { category: categories[0], name: "Mechanical Keyboard",      points_cost: 8_000,  stock_quantity: 20, image_url: "https://plus.unsplash.com/premium_photo-1679177183572-a4056053b8a2", description: "Type your life away!"   },
  { category: categories[0], name: "4K Webcam",                points_cost: 6_500,  stock_quantity: 30, image_url: "https://images.unsplash.com/photo-1614588876378-b2ffa4520c22", description: "Make your dream content come true"   },
  { category: categories[1], name: "Specialty Coffee Bag",     points_cost: 800,    stock_quantity: nil, image_url: "https://images.unsplash.com/photo-1562051036-e0eea191d42f", description: "For the best and adverse coffee lovers"  },
  { category: categories[1], name: "$25 Restaurant Gift Card", points_cost: 2_000,  stock_quantity: nil, image_url: "https://images.unsplash.com/photo-1600891964599-f61ba0e24092", description: "Eat to your hearts content!"  },
  { category: categories[1], name: "Premium Tea Collection",   points_cost: 600,    stock_quantity: 200, image_url: "https://plus.unsplash.com/premium_photo-1730833407702-253d157ffd7a", description: "Drink well and live long"  },
  { category: categories[2], name: "Airport Lounge Day Pass",  points_cost: 10_000, stock_quantity: 50, image_url: "https://plus.unsplash.com/premium_photo-1661575372038-0dd3a8b897a6", description: "For a busy day, you can rest well in Toronto airport"   },
  { category: categories[2], name: "Hotel Upgrade Voucher",    points_cost: 15_000, stock_quantity: 25, image_url: "https://images.unsplash.com/photo-1611892440504-42a792e24d32", description: "Lay your head on soft beds after a hectic day"   },
  { category: categories[3], name: "Streaming Month (Any)",    points_cost: 1_200,  stock_quantity: nil, image_url: "https://images.unsplash.com/photo-1663847709955-a2f171c7b54b", description: "Watch your favourite shows any day, any time & at any hour"  },
  { category: categories[3], name: "Video Game Credit $20",    points_cost: 1_800,  stock_quantity: nil, image_url: "https://images.unsplash.com/photo-1665041982909-8a86864a1e49", description: "Buy your favourite video games for cheap!"  },
  { category: categories[4], name: "Spa Day Pass",             points_cost: 12_000, stock_quantity: 15, image_url: "https://images.unsplash.com/photo-1620733723572-11c53f73a416", description: "For a well relaxed day"   },
  { category: categories[4], name: "Yoga Class 10-Pack",       points_cost: 4_000,  stock_quantity: 40, image_url: "https://plus.unsplash.com/premium_photo-1663047487227-0f3cd88ed8aa", description: "Strech those muscles and see wonders"   },
   {
    category: categories[5],
    name: "Smart LED Light Kit",
    description: "Customizable smart lighting kit for any room setup.",
    points_cost: 3_500,
    stock_quantity: 75,
    image_url: "https://images.unsplash.com/photo-1558002038-1055907df827"
  },
  {
    category: categories[5],
    name: "Aromatherapy Diffuser",
    description: "Ultrasonic diffuser with calming essential oil support.",
    points_cost: 2_200,
    stock_quantity: 60,
    image_url: "https://images.unsplash.com/photo-1556760544-74068565f05c?"
  },
  {
    category: categories[5],
    name: "Luxury Throw Blanket",
    description: "Soft premium blanket for comfort and home styling.",
    points_cost: 1_800,
    stock_quantity: 120,
    image_url: "https://images.unsplash.com/photo-1505693416388-ac5ce068fe85"
  },

  {
    category: categories[6],
    name: "Minimalist Leather Wallet",
    description: "Slim premium wallet with RFID-blocking protection.",
    points_cost: 2_800,
    stock_quantity: 90,
    image_url: "https://images.unsplash.com/photo-1627123424574-724758594e93"
  },
  {
    category: categories[6],
    name: "Classic Sunglasses",
    description: "Timeless polarized sunglasses for everyday wear.",
    points_cost: 3_200,
    stock_quantity: 80,
    image_url: "https://images.unsplash.com/photo-1511499767150-a48a237f0083"
  },
  {
    category: categories[6],
    name: "$50 Apparel Gift Card",
    description: "Redeemable toward fashion and lifestyle brands.",
    points_cost: 5_000,
    stock_quantity: nil,
    image_url: "https://images.unsplash.com/photo-1441986300917-64674bd600d8"
  },

  {
    category: categories[7],
    name: "Online Course Voucher",
    description: "Access premium courses across business and tech topics.",
    points_cost: 4_000,
    stock_quantity: nil,
    image_url: "https://images.unsplash.com/photo-1516321318423-f06f85e504b3"
  },
  {
    category: categories[7],
    name: "Bestseller Book Bundle",
    description: "Curated collection of top-rated learning books.",
    points_cost: 2_500,
    stock_quantity: 70,
    image_url: "https://images.unsplash.com/photo-1524995997946-a1c2e315a42f"
  },
  {
    category: categories[7],
    name: "Language Learning Subscription",
    description: "One-month premium access to language practice tools.",
    points_cost: 1_800,
    stock_quantity: nil,
    image_url: "https://images.unsplash.com/photo-1456513080510-7bf3a84b82f8"
  },

  {
    category: categories[8],
    name: "Insulated Hiking Bottle",
    description: "Durable vacuum-insulated bottle for outdoor adventures.",
    points_cost: 1_600,
    stock_quantity: 150,
    image_url: "https://images.unsplash.com/photo-1523362628745-0c100150b504"
  },
  {
    category: categories[8],
    name: "Compact Camping Hammock",
    description: "Lightweight portable hammock for travel and camping.",
    points_cost: 4_200,
    stock_quantity: 45,
    image_url: "https://images.unsplash.com/photo-1445307806294-bff7f67ff225"
  },
  {
    category: categories[8],
    name: "Resistance Band Set",
    description: "Versatile fitness resistance bands for workouts anywhere.",
    points_cost: 2_100,
    stock_quantity: 100,
    image_url: "https://images.unsplash.com/photo-1517836357463-d25dfeac3438"
  },

  {
    category: categories[9],
    name: "Wireless Charging Pad",
    description: "Fast wireless charger for phones and accessories.",
    points_cost: 3_000,
    stock_quantity: 95,
    image_url: "https://images.unsplash.com/photo-1583394838336-acd977736f90"
  },
  {
    category: categories[9],
    name: "Desk Organizer Set",
    description: "Modern workspace organizer for a clutter-free desk.",
    points_cost: 1_700,
    stock_quantity: 130,
    image_url: "https://images.unsplash.com/photo-1497366754035-f200968a6e72"
  }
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

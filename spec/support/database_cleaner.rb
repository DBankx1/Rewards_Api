RSpec.configure do |config|
  config.before(:suite)  { DatabaseCleaner.strategy = :transaction }
  config.around(:each)   { |example| DatabaseCleaner.cleaning { example.run } }
end

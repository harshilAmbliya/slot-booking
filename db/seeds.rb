# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Check if any admin user exists
admin_exists = User.where(role: 'admin').exists?

unless admin_exists
  # Get admin credentials from environment variables
  admin_email = ENV.fetch('ADMIN_EMAIL', 'admin@gmail.com')
  admin_password = ENV.fetch('ADMIN_PASSWORD', 'admin123')

  admin = User.create!(
    name: 'Admin User',
    email: admin_email,
    password: admin_password,
    password_confirmation: admin_password,
    role: 'admin'
  )
  puts "\n✅ Admin user created successfully!"
  puts "Email: #{admin.email}"
  puts "Password: #{admin_password}"
else
  puts "\n⚠️  Admin user already exists in the system"
end

puts "\nSeeding completed successfully!"

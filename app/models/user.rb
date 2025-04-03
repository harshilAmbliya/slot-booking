class User
  include Mongoid::Document
  include Mongoid::Timestamps
  include ActiveModel::SecurePassword
  
  field :name, type: String
  field :email, type: String
  field :password_digest, type: String
  field :role, type: String, default: 'user'

  has_many :time_slots
  has_many :bookings, dependent: :destroy

  # Add secure password functionality
  has_secure_password

  # Validations
  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }, if: :password_required?
  validates :role, inclusion: { in: %w[user admin] }

  # Callbacks
  before_save :downcase_email

  # Generate JWT token for user
  def generate_jwt
    JWT.encode(
      {
        user_id: id.to_s,
        exp: 24.hours.from_now.to_i,
        role: role
      },
      JWT_CONFIG.secret_key,
      'HS256'
    )
  end

  # Class method to find user by token
  def self.find_by_token(token)
    begin
      decoded = JWT.decode(token, JWT_CONFIG.secret_key, true, algorithm: 'HS256')[0]
      User.find(decoded['user_id'])
    rescue JWT::DecodeError => e
      Rails.logger.error("JWT Decode Error: #{e.message}")
      nil
    rescue Mongoid::Errors::DocumentNotFound => e
      Rails.logger.error("User Not Found Error: #{e.message}")
      nil
    rescue => e
      Rails.logger.error("Unexpected Error in find_by_token: #{e.message}")
      nil
    end
  end

  # Method to verify password
  def verify_password(password)
    authenticate(password)
  end

  # Method to return user data without sensitive information
  def as_json(options = {})
    {
      id: self.id.to_s,
      name: self.name,
      email: self.email,
      role: self.role,
      created_at: self.created_at,
      updated_at: self.updated_at
    }
  end

  def admin?
    role == 'admin'
  end

  def user?
    role == 'user'
  end

  private

  # Ensure email is always downcased before saving
  def downcase_email
    self.email = email.downcase if email.present?
  end

  def password_required?
    new_record? || password.present?
  end
end

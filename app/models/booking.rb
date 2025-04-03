class Booking
  include Mongoid::Document
  include Mongoid::Timestamps

  # Fields
  field :name, type: String
  field :email, type: String

  # Relationships
  belongs_to :time_slot
  belongs_to :user

  # Callbacks
  after_create :mark_time_slot_as_booked
  after_destroy :mark_time_slot_as_available
  before_validation :set_user_details

  # Validations
  validates :time_slot, presence: true
  validates :user, presence: true
  validate :time_slot_must_be_available, on: :create

  private

  def mark_time_slot_as_booked
    time_slot.update(booked: true)
  end

  def mark_time_slot_as_available
    time_slot.update(booked: false)
  end

  def time_slot_must_be_available
    if time_slot && time_slot.booked?
      errors.add(:time_slot, "is already booked")
    end
  end

  def set_user_details
    if user.present?
      self.name = user.name
      self.email = user.email
    end
  end
end 
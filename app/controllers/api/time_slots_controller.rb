module Api
  class TimeSlotsController < BaseController
    before_action :set_time_slot, only: [:show, :update, :destroy, :book]
    rescue_from ActionController::ParameterMissing, with: :parameter_missing
  
    def index
      time_slots = TimeSlot.all.order(time: :asc)
      render json: {
        message: "Time slots retrieved successfully",
        data: time_slots.map { |slot| time_slot_response(slot) }
      }
    end
  
    def show
      render json: {
        message: "Time slot retrieved successfully",
        data: time_slot_response(@time_slot)
      }
    end
  
    def create
      time_slot = TimeSlot.new(time_slot_params)
      
      if time_slot.save
        render json: {
          message: "Time slot created successfully",
          data: time_slot_response(time_slot)
        }, status: :created
      else
        render json: {
          message: "Error creating time slot",
          errors: time_slot.errors.full_messages
        }, status: :unprocessable_entity
      end
    end

    # Generate time slots for current date and next 4 days
    def generate_slots
      start_date = Date.today
      end_date = start_date + 4.days
      start_hour = 9 # 9 AM
      end_hour = 17  # 5 PM
      interval = 1.hour

      all_created_slots = []
      
      (start_date..end_date).each do |date|
        base_time = Time.zone.parse(date.to_s).beginning_of_day
        start_time = base_time + start_hour.hours
        end_time = base_time + end_hour.hours

        # Skip if date is in the past
        next if end_time < Time.current

        existing_slots = TimeSlot.where(
          :time.gte => start_time,
          :time.lte => end_time
        ).pluck(:time)

        created_slots = []
        current_time = start_time

        while current_time < end_time
          unless existing_slots.include?(current_time)
            time_slot = TimeSlot.create(time: current_time)
            created_slots << time_slot if time_slot.persisted?
          end
          current_time += interval
        end

        all_created_slots.concat(created_slots)
      end

      # Group slots by date for better response structure
      slots_by_date = all_created_slots.group_by { |slot| slot.time.to_date }
      
      render json: {
        message: "Time slots generated successfully for next 5 days",
        data: {
          total_slots_created: all_created_slots.length,
          dates: slots_by_date.map do |date, slots|
            {
              date: date,
              slots: slots.map { |slot| time_slot_response(slot) }
            }
          end
        }
      }
    end
  
    def update
      if @time_slot.update(time_slot_params)
        render json: {
          message: "Time slot updated successfully",
          data: time_slot_response(@time_slot)
        }
      else
        render json: {
          message: "Error updating time slot",
          errors: @time_slot.errors
        }, status: :unprocessable_entity
      end
    end
  
    def destroy
      @time_slot.destroy
      render json: {
        message: "Time slot deleted successfully",
        data: nil
      }
    end

    def book
      if @time_slot.booked
        render json: {
          message: "Time slot already booked",
          errors: { time_slot: ["is already booked"] }
        }, status: :unprocessable_entity
      else
        @time_slot.update(booked: true)
        render json: {
          message: "Time slot booked successfully",
          data: time_slot_response(@time_slot)
        }
      end
    end

    def available
      begin
        date = Date.parse(params[:date])
        start_time = date.beginning_of_day
        end_time = date.end_of_day

        # Get all time slots for the date, not just available ones
        time_slots = TimeSlot.where(:time.gte => start_time, :time.lte => end_time)
                           .order(time: :asc)

        render json: {
          message: "Time slots retrieved successfully",
          data: {
            date: date.strftime("%Y-%m-%d"),
            total_slots: time_slots.count,
            available_slots: time_slots.where(booked: false).count,
            booked_slots: time_slots.where(booked: true).count,
            slots: time_slots.map { |slot| {
              id: slot.id.to_s,
              time: slot.time,
              formatted_time: slot.time.strftime("%H:%M"),
              date: slot.time.strftime("%Y-%m-%d"),
              booked: slot.booked,
              available: !slot.booked,
              booking: slot.booking.present? ? {
                id: slot.booking.id.to_s,
                user: {
                  id: slot.booking.user.id.to_s,
                  name: slot.booking.user.name,
                  email: slot.booking.user.email
                }
              } : nil,
              created_at: slot.created_at,
              updated_at: slot.updated_at
            }}
          }
        }
      rescue Date::Error
        render json: {
          message: "Error",
          errors: ["Invalid date format. Please use YYYY-MM-DD"]
        }, status: :bad_request
      end
    end
  
    private
  
    def set_time_slot
      @time_slot = TimeSlot.find(params[:id])
    end
  
    def time_slot_params
      params.require(:time_slot).permit(:time)
    end

    def parameter_missing(exception)
      render json: {
        message: "Invalid request format",
        errors: {
          parameter: ["time_slot parameter is missing. Request body should be wrapped in a time_slot object"]
        }
      }, status: :bad_request
    end

    def time_slot_response(time_slot)
      {
        id: time_slot.id.to_s,
        time: time_slot.time,
        formatted_time: time_slot.time.strftime("%H:%M"),
        date: time_slot.time.strftime("%Y-%m-%d"),
        booked: time_slot.booked,
        created_at: time_slot.created_at,
        updated_at: time_slot.updated_at
      }
    end
  end
end
  
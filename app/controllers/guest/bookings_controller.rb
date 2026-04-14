class Guest::BookingsController < Guest::BaseController
  def index
    @bookings = current_user.bookings_as_guest.includes(:property).order(check_in: :desc)
  end

  def new
    property = Property.find(params[:property_id])
    @booking = property.bookings.build(guest: current_user, guests: 1)
  end

  def create
    property = Property.find(params[:property_id])
    @booking = property.bookings.build(booking_params.merge(guest: current_user, status: :pending))
    if @booking.save
      redirect_to guest_bookings_path, notice: "Request sent — awaiting host confirmation."
    else
      @property = property
      @booked_ranges = []
      render "guest/properties/show", status: :unprocessable_entity
    end
  end

  def update
    booking = current_user.bookings_as_guest.find(params[:id])
    booking.cancelled! if booking.pending? || booking.confirmed?
    redirect_to guest_bookings_path, notice: "Booking cancelled."
  end

  private

  def booking_params
    params.require(:booking).permit(:check_in, :check_out, :guests, :message, :waiver_accepted)
  end
end

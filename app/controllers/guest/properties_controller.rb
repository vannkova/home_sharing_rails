class Guest::PropertiesController < Guest::BaseController
  def show
    @property = Property.find(params[:id])
    @booked_ranges = @property.bookings.where(status: :confirmed)
                              .pluck(:check_in, :check_out)
                              .map { |ci, co| { from: ci.iso8601, to: co.iso8601 } }
    @booking = @property.bookings.build(guest: current_user, guests: 1)
  end
end

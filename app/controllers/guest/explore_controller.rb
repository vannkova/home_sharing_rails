class Guest::ExploreController < Guest::BaseController
  def index
    @properties = Property.order(:name)
    @markers = @properties.map do |p|
      { id: p.id, name: p.name, location: p.location, lat: p.lat.to_f, lng: p.lng.to_f,
        url: guest_property_path(p), image: p.image_url }
    end
  end
end

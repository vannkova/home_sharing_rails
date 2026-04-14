class Homeowner::PropertiesController < Homeowner::BaseController
  before_action :set_property, only: [:show, :edit, :update, :destroy]

  def index
    @properties = current_user.owned_properties.order(:name)
  end

  def show; end

  def new
    @property = current_user.owned_properties.build
    @property.service_contacts.build
  end

  def create
    @property = current_user.owned_properties.build(property_params)
    if @property.save
      redirect_to homeowner_property_path(@property), notice: "Property created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @property.update(property_params)
      redirect_to homeowner_property_path(@property), notice: "Property updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @property.destroy
    redirect_to homeowner_properties_path, notice: "Property deleted."
  end

  private

  def set_property
    @property = current_user.owned_properties.find(params[:id])
  end

  def property_params
    raw = params.require(:property).permit(
      :name, :location, :property_type, :description, :beds, :baths, :max_guests,
      :image_url, :lat, :lng, :access_info, :wifi_password, :emergency_contact,
      :amenities_string, :house_rules_string, :departure_instructions_string
    )
    %i[amenities house_rules departure_instructions].each do |key|
      raw[key] = raw.delete("#{key}_string").to_s.split(",").map(&:strip).reject(&:blank?)
    end
    raw
  end
end

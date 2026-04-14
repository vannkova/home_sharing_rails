# Idempotent seeds for demo data. Safe to rerun.
DEMO_PASSWORD = "password123"

homeowners_data = [
  { email: "sarah@example.com", name: "Sarah Mitchell" },
  { email: "james@example.com", name: "James Chen" }
]

guests_data = [
  { email: "emma@example.com",    name: "Emma Wilson" },
  { email: "michael@example.com", name: "Michael Brown" },
  { email: "lisa@example.com",    name: "Lisa Park" },
  { email: "david@example.com",   name: "David Kim" }
]

homeowners = homeowners_data.map do |h|
  User.find_or_create_by!(email: h[:email]) do |u|
    u.name = h[:name]
    u.homeowner = true
    u.guest = false
    u.password = DEMO_PASSWORD
  end
end

guests = guests_data.map do |g|
  User.find_or_create_by!(email: g[:email]) do |u|
    u.name = g[:name]
    u.homeowner = false
    u.guest = true
    u.password = DEMO_PASSWORD
  end
end

sarah, james = homeowners
emma, michael, lisa, david = guests

properties_data = [
  {
    owner: sarah,
    name: "Mountain Cabin",
    location: "Aspen, Colorado",
    property_type: "Cabin",
    beds: 3,
    baths: 2,
    max_guests: 6,
    description: "A cozy mountain retreat nestled among towering pines with breathtaking views of the Rockies. Perfect for family getaways and small group retreats.",
    amenities: ["WiFi", "Fireplace", "Hot Tub", "Full Kitchen", "Washer/Dryer", "Parking", "Ski Storage", "Board Games"],
    house_rules: ["No smoking indoors", "Quiet hours 10pm-8am", "No pets", "Max 6 guests", "Remove shoes indoors"],
    access_info: "Front door code: 4829. Garage code: 7156.",
    wifi_password: "MountainView2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Plumber", name: "Mike's Plumbing", phone: "(555) 234-5678" },
      { role: "Electrician", name: "Aspen Electric", phone: "(555) 345-6789" },
      { role: "HVAC", name: "Mountain Air Co", phone: "(555) 456-7890" }
    ],
    departure_instructions: ["Strip all beds and leave linens in hamper", "Run dishwasher", "Take out trash to bear-proof bin", "Lock all doors and windows", "Set thermostat to 62°F"],
    image_url: "https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=800&h=600&fit=crop",
    lat: 39.1911,
    lng: -106.8175
  },
  {
    owner: sarah,
    name: "Beach House",
    location: "Malibu, California",
    property_type: "House",
    beds: 4,
    baths: 3,
    max_guests: 8,
    description: "Stunning oceanfront property with panoramic Pacific views. Steps from the beach with a private deck and outdoor shower.",
    amenities: ["WiFi", "Ocean View", "Private Beach Access", "Outdoor Shower", "BBQ Grill", "Full Kitchen", "Washer/Dryer", "Surfboard Storage"],
    house_rules: ["No smoking", "No parties or events", "Rinse sand off before entering", "Max 8 guests", "No glass on the beach"],
    access_info: "Keypad code: 2847. Gate remote in lockbox (code: 1234).",
    wifi_password: "BeachLife2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Plumber", name: "Coastal Plumbing", phone: "(555) 567-8901" },
      { role: "Electrician", name: "Malibu Electric", phone: "(555) 678-9012" }
    ],
    departure_instructions: ["Rinse outdoor shower area", "Close all windows and blinds", "Run dishwasher", "Lock sliding doors", "Set alarm (code: 2847 + AWAY)"],
    image_url: "https://images.unsplash.com/photo-1615571022219-eb45cf7faa9d?q=80&w=1470&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
    lat: 34.0259,
    lng: -118.7798
  },
  {
    owner: sarah,
    name: "City Apartment",
    location: "New York, New York",
    property_type: "Apartment",
    beds: 2,
    baths: 1,
    max_guests: 4,
    description: "Modern apartment in the heart of Manhattan with skyline views. Walking distance to Central Park, museums, and restaurants.",
    amenities: ["WiFi", "City View", "Doorman Building", "Gym Access", "Full Kitchen", "In-unit Laundry", "AC", "Smart TV"],
    house_rules: ["No smoking", "Quiet hours 10pm-8am", "No pets", "Max 4 guests", "Notify doorman of guests"],
    access_info: "Doorman will provide key. Building code: 5523.",
    wifi_password: "CityView2024",
    emergency_contact: "James Chen: (555) 987-6543",
    service_contacts: [
      { role: "Building Super", name: "Tony Martinez", phone: "(555) 789-0123" }
    ],
    departure_instructions: ["Return keys to doorman", "Take out trash to hallway chute", "Run dishwasher", "Close all windows"],
    image_url: "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800&h=600&fit=crop",
    lat: 40.7580,
    lng: -73.9855
  },
  {
    owner: sarah,
    name: "Lake House",
    location: "Lake Tahoe, California",
    property_type: "House",
    beds: 5,
    baths: 3,
    max_guests: 10,
    description: "Spacious lakefront retreat with private dock, stunning sunsets, and year-round outdoor activities. Perfect for large family gatherings.",
    amenities: ["WiFi", "Lake View", "Private Dock", "Kayaks", "Fire Pit", "Full Kitchen", "Washer/Dryer", "Game Room", "Hot Tub"],
    house_rules: ["No smoking", "Life jackets required on dock", "Quiet hours 10pm-7am", "Max 10 guests", "No fireworks"],
    access_info: "Lockbox on front porch, code: 3847.",
    wifi_password: "LakeLife2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Dock Maintenance", name: "Tahoe Marine", phone: "(555) 111-2233" },
      { role: "Plumber", name: "Lake Plumbing Co", phone: "(555) 222-3344" }
    ],
    departure_instructions: ["Secure all kayaks and dock equipment", "Extinguish fire pit completely", "Run dishwasher", "Lock all doors", "Set thermostat to 58°F"],
    image_url: "https://images.unsplash.com/photo-1499696010180-025ef6e1a8f9?w=800&h=600&fit=crop",
    lat: 39.0968,
    lng: -120.0324
  },
  {
    owner: sarah,
    name: "Desert Retreat",
    location: "Scottsdale, Arizona",
    property_type: "House",
    beds: 3,
    baths: 2,
    max_guests: 6,
    description: "Modern desert oasis with infinity pool, mountain views, and contemporary Southwestern design. Minutes from world-class golf and hiking.",
    amenities: ["WiFi", "Pool", "Mountain View", "Outdoor Kitchen", "AC", "Full Kitchen", "Washer/Dryer", "Covered Patio"],
    house_rules: ["No smoking", "No glass near pool", "Shower before pool use", "Max 6 guests", "Watch for wildlife"],
    access_info: "Smart lock code: 9273. Pool gate code: 1111.",
    wifi_password: "DesertSun2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Pool Service", name: "AZ Pool Pros", phone: "(555) 333-4455" },
      { role: "HVAC", name: "Desert Cooling", phone: "(555) 444-5566" }
    ],
    departure_instructions: ["Cover pool if windy", "Set AC to 78°F", "Take out trash and recycling", "Lock all sliders", "Turn off outdoor lights"],
    image_url: "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800&h=600&fit=crop",
    lat: 33.4942,
    lng: -111.9261
  },
  {
    owner: james,
    name: "Vineyard Cottage",
    location: "Napa Valley, California",
    property_type: "Cottage",
    beds: 2,
    baths: 1,
    max_guests: 4,
    description: "Charming cottage surrounded by vineyards with a private patio for wine tasting. A peaceful escape in the heart of wine country.",
    amenities: ["WiFi", "Vineyard View", "Private Patio", "Wine Fridge", "Full Kitchen", "Garden", "Fireplace", "Bikes"],
    house_rules: ["No smoking", "No pets", "Quiet hours 9pm-8am", "Max 4 guests", "Use coasters on wood surfaces"],
    access_info: "Key under the stone frog by front door.",
    wifi_password: "WineCountry2024",
    emergency_contact: "James Chen: (555) 987-6543",
    service_contacts: [
      { role: "Property Manager", name: "Napa Estates", phone: "(555) 555-6677" }
    ],
    departure_instructions: ["Return key under stone frog", "Empty wine fridge of personal items", "Run dishwasher", "Close all windows and shutters"],
    image_url: "https://images.unsplash.com/photo-1510798831971-661eb04b3739?w=800&h=600&fit=crop",
    lat: 38.2975,
    lng: -122.2869
  },
  {
    owner: sarah,
    name: "Ski Chalet",
    location: "Park City, Utah",
    property_type: "Chalet",
    beds: 4,
    baths: 3,
    max_guests: 8,
    description: "Luxury ski-in/ski-out chalet with panoramic mountain views, a stone fireplace, and a private hot tub. Steps from the slopes.",
    amenities: ["WiFi", "Ski-in/Ski-out", "Hot Tub", "Fireplace", "Heated Boot Room", "Full Kitchen", "Washer/Dryer", "Sauna"],
    house_rules: ["No smoking", "Remove ski boots in boot room", "Hot tub cover on when not in use", "Max 8 guests", "No outside firewood"],
    access_info: "Keypad on garage: 6241. Main door same code.",
    wifi_password: "PowderDay2024",
    emergency_contact: "James Chen: (555) 987-6543",
    service_contacts: [
      { role: "Snow Removal", name: "Park City Plow", phone: "(555) 666-7788" },
      { role: "Hot Tub Service", name: "Mountain Spa Co", phone: "(555) 777-8899" }
    ],
    departure_instructions: ["Cover hot tub", "Store ski gear in boot room", "Run dishwasher", "Set thermostat to 60°F", "Lock all entrances"],
    image_url: "https://images.unsplash.com/photo-1520984032042-162d526883e0?w=800&h=600&fit=crop",
    lat: 40.6461,
    lng: -111.4980
  },
  {
    owner: sarah,
    name: "Coastal Bungalow",
    location: "Charleston, South Carolina",
    property_type: "Bungalow",
    beds: 2,
    baths: 1,
    max_guests: 4,
    description: "Charming historic bungalow with a wraparound porch, steps from the waterfront. Southern hospitality at its finest.",
    amenities: ["WiFi", "Porch", "Garden", "Full Kitchen", "AC", "Washer/Dryer", "Bikes", "Grill"],
    house_rules: ["No smoking", "No pets", "Quiet hours 10pm-8am", "Max 4 guests", "Lock gate when leaving"],
    access_info: "Lockbox on back door, code: 7734.",
    wifi_password: "Charleston2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Handyman", name: "Low Country Fix-It", phone: "(555) 888-1122" }
    ],
    departure_instructions: ["Water porch plants", "Lock all doors and gate", "Run dishwasher", "Set AC to 76°F"],
    image_url: "https://images.unsplash.com/photo-1449824913935-59a10b8d2000?w=800&h=600&fit=crop",
    lat: 32.7765,
    lng: -79.9311
  },
  {
    owner: james,
    name: "Forest Treehouse",
    location: "Asheville, North Carolina",
    property_type: "Treehouse",
    beds: 1,
    baths: 1,
    max_guests: 2,
    description: "Unique treehouse retreat nestled in the Blue Ridge Mountains. Elevated living with forest canopy views and complete serenity.",
    amenities: ["WiFi", "Forest View", "Deck", "Kitchenette", "Outdoor Shower", "Fire Pit", "Hammock", "Stargazing Deck"],
    house_rules: ["No smoking", "No pets", "Max 2 guests", "Use handrails on stairs", "No loud music"],
    access_info: "Follow trail markers from parking. Key under welcome mat.",
    wifi_password: "TreeTop2024",
    emergency_contact: "James Chen: (555) 987-6543",
    service_contacts: [
      { role: "Caretaker", name: "Blue Ridge Cabins", phone: "(555) 999-2233" }
    ],
    departure_instructions: ["Extinguish fire pit", "Close all windows", "Return key under mat", "Bag trash and carry to parking lot bin"],
    image_url: "https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800&h=600&fit=crop",
    lat: 35.5951,
    lng: -82.5515
  },
  {
    owner: sarah,
    name: "Ranch Estate",
    location: "Jackson Hole, Wyoming",
    property_type: "Ranch",
    beds: 6,
    baths: 4,
    max_guests: 12,
    description: "Sprawling mountain ranch with panoramic Teton views, horse paddocks, and luxury lodge-style living. The ultimate Western retreat.",
    amenities: ["WiFi", "Mountain View", "Hot Tub", "Fire Pit", "Full Kitchen", "Game Room", "Washer/Dryer", "Mudroom", "Horse Paddock"],
    house_rules: ["No smoking", "Close all gates", "No feeding wildlife", "Max 12 guests", "Boots off in mudroom"],
    access_info: "Gate code: 4455. Front door unlocked when gate opens.",
    wifi_password: "TetonView2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Ranch Manager", name: "Tom Wheeler", phone: "(555) 111-3344" },
      { role: "Vet (horses)", name: "Teton Animal Care", phone: "(555) 222-4455" }
    ],
    departure_instructions: ["Close all gates securely", "Turn off hot tub", "Run dishwasher", "Set thermostat to 55°F", "Lock all doors"],
    image_url: "https://images.unsplash.com/photo-1510798831971-661eb04b3739?w=800&h=600&fit=crop",
    lat: 43.4799,
    lng: -110.7624
  },
  {
    owner: james,
    name: "Penthouse Loft",
    location: "Miami, Florida",
    property_type: "Penthouse",
    beds: 3,
    baths: 2,
    max_guests: 6,
    description: "Ultra-modern penthouse with floor-to-ceiling windows, rooftop pool access, and stunning Biscayne Bay views. South Beach living at its best.",
    amenities: ["WiFi", "Bay View", "Rooftop Pool", "Gym", "Full Kitchen", "In-unit Laundry", "AC", "Smart Home", "Concierge"],
    house_rules: ["No smoking", "No parties", "Pool hours 7am-10pm", "Max 6 guests", "Register guests with concierge"],
    access_info: "Valet parking included. Concierge has key fob. Unit 4201.",
    wifi_password: "MiamiSky2024",
    emergency_contact: "James Chen: (555) 987-6543",
    service_contacts: [
      { role: "Building Concierge", name: "Front Desk", phone: "(555) 333-5566" }
    ],
    departure_instructions: ["Return key fob to concierge", "Run dishwasher", "Close all blinds", "Set AC to 74°F"],
    image_url: "https://images.unsplash.com/photo-1567496898669-ee935f5f647a?w=800&h=600&fit=crop",
    lat: 25.7617,
    lng: -80.1918
  },
  {
    owner: sarah,
    name: "Island Cottage",
    location: "Key West, Florida",
    property_type: "Cottage",
    beds: 2,
    baths: 1,
    max_guests: 4,
    description: "Tropical cottage with lush garden, private pool, and laid-back island vibes. Walk to Duval Street and sunset at Mallory Square.",
    amenities: ["WiFi", "Private Pool", "Tropical Garden", "Full Kitchen", "AC", "Outdoor Dining", "Hammock", "Bikes"],
    house_rules: ["No smoking indoors", "No pets", "Pool at your own risk", "Max 4 guests", "Close pool gate"],
    access_info: "Key in lockbox by front gate, code: 0042.",
    wifi_password: "IslandTime2024",
    emergency_contact: "Sarah Mitchell: (555) 123-4567",
    service_contacts: [
      { role: "Pool Service", name: "Keys Pool Co", phone: "(555) 444-6677" },
      { role: "Gardener", name: "Island Green", phone: "(555) 555-7788" }
    ],
    departure_instructions: ["Skim pool surface", "Water potted plants", "Run dishwasher", "Lock all doors and pool gate", "Close hurricane shutters if storm warning"],
    image_url: "https://images.unsplash.com/photo-1561831710-3a8abd9657cf?q=80&w=1470&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D",
    lat: 24.5551,
    lng: -81.7800
  }
]

properties_data.each do |pd|
  prop = Property.find_or_initialize_by(owner: pd[:owner], name: pd[:name])
  prop.assign_attributes(pd.except(:owner, :name, :service_contacts))
  prop.save!
  ServiceContact.where(property: prop).destroy_all
  pd[:service_contacts].each { |sc| prop.service_contacts.create!(sc) }
end

bookings_data = [
  {
    property_name: "Mountain Cabin",
    guest: emma,
    check_in: "2026-04-15",
    check_out: "2026-04-20",
    guests: 4,
    status: :confirmed,
    message: "Looking forward to the trip! We will arrive around 3pm.",
    waiver_accepted: true
  },
  {
    property_name: "Beach House",
    guest: michael,
    check_in: "2026-05-01",
    check_out: "2026-05-05",
    guests: 6,
    status: :pending,
    message: "Would love to bring the family for a long weekend!",
    waiver_accepted: true
  },
  {
    property_name: "City Apartment",
    guest: lisa,
    check_in: "2026-04-10",
    check_out: "2026-04-13",
    guests: 2,
    status: :declined,
    message: "Planning a weekend getaway to the city.",
    waiver_accepted: false
  },
  {
    property_name: "Mountain Cabin",
    guest: david,
    check_in: "2026-03-20",
    check_out: "2026-03-25",
    guests: 3,
    status: :cancelled,
    message: "Had to cancel due to schedule conflict.",
    waiver_accepted: true
  },
  {
    property_name: "City Apartment",
    guest: emma,
    check_in: "2026-06-01",
    check_out: "2026-06-04",
    guests: 2,
    status: :confirmed,
    message: "Excited for our NYC trip!",
    waiver_accepted: true
  },
  {
    property_name: "Lake House",
    guest: michael,
    check_in: "2026-07-04",
    check_out: "2026-07-10",
    guests: 8,
    status: :confirmed,
    message: "Fourth of July at the lake! The whole family is coming.",
    waiver_accepted: true
  },
  {
    property_name: "Desert Retreat",
    guest: lisa,
    check_in: "2026-05-15",
    check_out: "2026-05-19",
    guests: 2,
    status: :pending,
    message: "Would love a warm weekend getaway!",
    waiver_accepted: true
  },
  {
    property_name: "Vineyard Cottage",
    guest: emma,
    check_in: "2026-05-20",
    check_out: "2026-05-23",
    guests: 2,
    status: :confirmed,
    message: "Anniversary trip to wine country!",
    waiver_accepted: true
  },
  {
    property_name: "Ski Chalet",
    guest: david,
    check_in: "2026-12-20",
    check_out: "2026-12-27",
    guests: 6,
    status: :pending,
    message: "Christmas ski trip with friends!",
    waiver_accepted: false
  }
]

bookings_data.each do |bd|
  prop = Property.find_by!(name: bd[:property_name])
  Booking.find_or_create_by!(property: prop, guest: bd[:guest], check_in: bd[:check_in]) do |b|
    b.check_out = bd[:check_out]
    b.guests = bd[:guests]
    b.status = bd[:status]
    b.message = bd[:message]
    b.waiver_accepted = bd[:waiver_accepted]
  end
end

invitations_data = [
  {
    token: "inv-abc123",
    property_name: "Mountain Cabin",
    inviter: sarah,
    guest_email: "emma@example.com",
    guest_name: "Emma",
    message: "Would love to have you at our cabin this spring!",
    from_date: "2026-04-15",
    to_date: "2026-04-20"
  },
  {
    token: "inv-def456",
    property_name: "Beach House",
    inviter: sarah,
    guest_email: "michael@example.com",
    guest_name: "Michael",
    message: "The beach house is yours for the weekend!",
    from_date: "2026-05-01",
    to_date: "2026-05-05"
  },
  {
    token: "inv-ghi789",
    property_name: "City Apartment",
    inviter: james,
    guest_email: "lisa@example.com",
    guest_name: "Lisa",
    message: "Come visit NYC! The apartment is available.",
    from_date: "2026-04-10",
    to_date: "2026-04-13"
  }
]

invitations_data.each do |ivd|
  prop = Property.find_by!(name: ivd[:property_name])
  Invitation.find_or_create_by!(token: ivd[:token]) do |iv|
    iv.property     = prop
    iv.inviter      = ivd[:inviter]
    iv.guest_email  = ivd[:guest_email]
    iv.guest_name   = ivd[:guest_name]
    iv.message      = ivd[:message]
    iv.from_date    = ivd[:from_date]
    iv.to_date      = ivd[:to_date]
    iv.status       = :pending
  end
end

puts "Seeds: #{User.count} users, #{Property.count} properties, #{Booking.count} bookings, #{Invitation.count} invitations."

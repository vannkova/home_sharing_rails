class CreateProperties < ActiveRecord::Migration[8.1]
  def change
    create_table :properties do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.string  :name, null: false
      t.string  :location, null: false
      t.string  :property_type, null: false
      t.text    :description
      t.integer :beds,       null: false, default: 1
      t.integer :baths,      null: false, default: 1
      t.integer :max_guests, null: false, default: 2
      t.string  :image_url
      t.decimal :lat, precision: 10, scale: 6
      t.decimal :lng, precision: 10, scale: 6
      t.text    :access_info
      t.string  :wifi_password
      t.string  :emergency_contact
      t.text    :amenities,              array: true, default: []
      t.text    :house_rules,            array: true, default: []
      t.text    :departure_instructions, array: true, default: []
      t.timestamps
    end
  end
end

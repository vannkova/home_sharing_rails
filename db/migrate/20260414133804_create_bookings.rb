class CreateBookings < ActiveRecord::Migration[8.1]
  def change
    create_table :bookings do |t|
      t.references :property,   null: false, foreign_key: true
      t.references :guest,      null: false, foreign_key: { to_table: :users }
      t.date    :check_in,  null: false
      t.date    :check_out, null: false
      t.integer :guests,    null: false
      t.integer :status,    null: false, default: 1
      t.text    :message
      t.boolean :waiver_accepted, null: false, default: false
      t.references :invitation
      t.timestamps
    end
  end
end

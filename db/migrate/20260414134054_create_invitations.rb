class CreateInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :invitations do |t|
      t.string  :token, null: false
      t.references :property, null: false, foreign_key: true
      t.references :inviter,  null: false, foreign_key: { to_table: :users }
      t.string  :guest_email, null: false
      t.string  :guest_name
      t.text    :message
      t.date    :from_date, null: false
      t.date    :to_date,   null: false
      t.integer :status, null: false, default: 0
      t.bigint  :accepted_booking_id
      t.timestamps
    end
    add_index :invitations, :token, unique: true
    add_foreign_key :bookings, :invitations
  end
end

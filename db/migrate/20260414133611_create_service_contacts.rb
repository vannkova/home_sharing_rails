class CreateServiceContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :service_contacts do |t|
      t.references :property, null: false, foreign_key: true
      t.string :role
      t.string :name
      t.string :phone

      t.timestamps
    end
  end
end

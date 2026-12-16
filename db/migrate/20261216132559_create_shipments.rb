class CreateShipments < ActiveRecord::Migration[8.0]
  def change
    create_table :shipments do |t|
      t.references :quote, null: false, foreign_key: true
      t.string :carrier, null: false
      t.string :service_level, null: false
      t.string :tracking_number, null: false
      t.string :recipient_email, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.string :status, null: false, default: "created"
      t.string :label_s3_key
      t.timestamps
    end
    add_index :shipments, :tracking_number, unique: true
    add_index :shipments, :status
  end
end
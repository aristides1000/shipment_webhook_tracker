class CreateTrackingEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :tracking_events do |t|
      t.references :shipment, null: false, foreign_key: true
      t.string :external_event_id, null: false
      t.string :status, null: false
      t.string :description
      t.datetime :occurred_at, null: false
      t.jsonb :raw_payload, null: false, default: {}
      t.timestamps
    end
    add_index :tracking_events, :external_event_id, unique: true
  end
end
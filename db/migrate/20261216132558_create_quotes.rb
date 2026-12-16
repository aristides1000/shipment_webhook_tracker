class CreateQuotes < ActiveRecord::Migration[8.0]
  def change
    create_table :quotes do |t|
      t.string :origin_zip, null: false
      t.string :destination_zip, null: false
      t.decimal :weight_kg, precision: 10, scale: 2, null: false
      t.decimal :volumetric_weight_kg, precision: 10, scale: 2, null: false
      t.decimal :billable_weight_kg, precision: 10, scale: 2, null: false
      t.jsonb :rates_payload, null: false, default: []
      t.timestamps
    end
    add_index :quotes, %i[origin_zip destination_zip]
  end
end
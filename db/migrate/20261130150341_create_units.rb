class CreateUnits < ActiveRecord::Migration[8.1]
  def change
    create_table :units do |t|
      t.string :code, null: false
      t.string :dimension, null: false
      t.string :symbol
      t.integer :decimal_places, default: 3, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :units, :code, unique: true

    add_check_constraint :units,
                         "decimal_places BETWEEN 0 AND 6",
                         name: "units_decimal_places_valid"

    add_check_constraint :units,
                         "dimension IN ('count', 'length', 'mass', 'volume', 'area', 'other')",
                         name: "units_dimension_valid"
  end
end

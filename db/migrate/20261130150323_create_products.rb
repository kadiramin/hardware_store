class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :category,
                   null: false,
                   foreign_key: true

      t.string :sku, null: false
      t.boolean :active, default: true, null: false
      t.boolean :track_inventory, default: true, null: false

      t.text :notes

      t.timestamps
    end

    add_index :products, :sku, unique: true
    add_index :products, :active
  end
end

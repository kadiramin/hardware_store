class CreateBarcodes < ActiveRecord::Migration[8.1]
  def change
    create_table :barcodes do |t|
      t.references :product,
                   null: false,
                   foreign_key: true

      t.references :product_unit,
                   null: false,
                   foreign_key: true

      t.string :code, null: false
      t.string :symbology, default: "CODE128", null: false
      t.boolean :is_primary, default: false, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :barcodes, :code, unique: true

    add_index :barcodes,
              [ :product_id, :product_unit_id ]

add_index :barcodes,
          :product_id,
          unique: true,
          where: "is_primary = TRUE",
          name: "index_barcodes_on_one_primary_barcode"
    add_check_constraint :barcodes,
                         "symbology IN ('CODE128', 'EAN13', 'UPC_A', 'QR')",
                         name: "barcodes_symbology_valid"
  end
end

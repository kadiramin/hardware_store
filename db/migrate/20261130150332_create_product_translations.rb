class CreateProductTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :product_translations do |t|
      t.references :product,
                   null: false,
                   foreign_key: true

      t.string :locale, null: false
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :product_translations,
              [ :product_id, :locale ],
              unique: true,
              name: "index_product_translations_on_product_locale"
  end
end

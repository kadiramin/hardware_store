class CreateCategoryTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :category_translations do |t|
      t.references :category,
                   null: false,
                   foreign_key: true

      t.string :locale, null: false
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :category_translations,
              [ :category_id, :locale ],
              unique: true,
              name: "index_category_translations_on_category_locale"
  end
end

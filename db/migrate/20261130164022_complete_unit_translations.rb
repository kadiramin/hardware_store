
class CompleteUnitTranslations < ActiveRecord::Migration[8.1]
  def change
    add_reference :unit_translations,
                  :unit,
                  null: false,
                  foreign_key: true

    add_column :unit_translations,
               :locale,
               :string,
               null: false

    add_column :unit_translations,
               :name,
               :string,
               null: false

    add_index :unit_translations,
              [ :unit_id, :locale ],
              unique: true,
              name: "index_unit_translations_on_unit_and_locale"

    add_check_constraint :unit_translations,
                         "locale IN ('en', 'ar')",
                         name: "unit_translations_valid_locale"
  end
end

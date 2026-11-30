class CreateUnitTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :unit_translations do |t|
      t.timestamps
    end
  end
end

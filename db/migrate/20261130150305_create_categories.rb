class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.references :parent,
                   foreign_key: { to_table: :categories },
                   index: true

      t.string :code, null: false
      t.boolean :active, default: true, null: false
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :categories, :code, unique: true
  end
end

class ChangeOrderItemQuantityToInteger < ActiveRecord::Migration[8.1]
  def change
    reversible do |dir|
      dir.up do
        # Round existing decimal quantities to whole numbers
        execute "UPDATE order_items SET quantity = ROUND(quantity)::numeric"
        change_column :order_items, :quantity, :decimal, precision: 16, scale: 0, null: false
      end

      dir.down do
        change_column :order_items, :quantity, :decimal, precision: 16, scale: 3, null: false
      end
    end
  end
end

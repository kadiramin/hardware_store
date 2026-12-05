class CreateWarehousesAndInventory < ActiveRecord::Migration[8.1]
  def change
    # Warehouse locations
    create_table :warehouses do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.text :address
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :warehouses, :code, unique: true

    # Inventory movement ledger
    create_table :inventory_movements do |t|
      t.references :product,
                   null: false,
                   foreign_key: true

      t.references :product_unit,
                   null: false,
                   foreign_key: true

      t.references :warehouse,
                   null: false,
                   foreign_key: true

      t.references :currency,
                   foreign_key: true

      t.string :movement_type, null: false
      t.string :status, default: "draft", null: false

      # Quantity in the selected selling/purchasing unit
      t.decimal :quantity,
                precision: 20,
                scale: 6,
                null: false

      # Equivalent quantity in the product's base unit
      t.decimal :base_quantity,
                precision: 20,
                scale: 6,
                null: false

      # Cost per selected unit in transaction currency
      t.decimal :unit_cost,
                precision: 20,
                scale: 6

      # Exchange rate used when recording this movement
      t.decimal :exchange_rate,
                precision: 24,
                scale: 10

      # Total movement cost in IQD
      t.decimal :functional_cost,
                precision: 24,
                scale: 6

      t.string :reference_number
      t.text :notes

      t.datetime :occurred_at, null: false
      t.datetime :posted_at

      t.timestamps
    end

    add_index :inventory_movements,
              [ :product_id, :warehouse_id, :occurred_at ],
              name: "index_inventory_movements_on_product_warehouse_date"

    add_index :inventory_movements, :movement_type
    add_index :inventory_movements, :status
    add_index :inventory_movements, :reference_number

    add_check_constraint :inventory_movements,
                         "quantity > 0 AND base_quantity > 0",
                         name: "inventory_movements_positive_quantities"

    add_check_constraint :inventory_movements,
                         "movement_type IN (
                           'opening',
                           'purchase',
                           'sale',
                           'customer_return',
                           'supplier_return',
                           'adjustment_in',
                           'adjustment_out',
                           'transfer_in',
                           'transfer_out',
                           'damage',
                           'loss'
                         )",
                         name: "inventory_movements_valid_type"

    add_check_constraint :inventory_movements,
                         "status IN ('draft', 'posted', 'reversed')",
                         name: "inventory_movements_valid_status"

    add_check_constraint :inventory_movements,
                         "unit_cost IS NULL OR unit_cost >= 0",
                         name: "inventory_movements_valid_unit_cost"

    add_check_constraint :inventory_movements,
                         "exchange_rate IS NULL OR exchange_rate > 0",
                         name: "inventory_movements_valid_exchange_rate"

    # Current inventory balance.
    # This is a calculated projection of posted movements.
    create_table :inventory_balances do |t|
      t.references :product,
                   null: false,
                   foreign_key: true

      t.references :warehouse,
                   null: false,
                   foreign_key: true

      t.decimal :quantity,
                precision: 20,
                scale: 6,
                default: 0,
                null: false

      # Weighted average cost per base unit in IQD
      t.decimal :average_cost,
                precision: 24,
                scale: 6,
                default: 0,
                null: false

      t.timestamps
    end

    add_index :inventory_balances,
              [ :product_id, :warehouse_id ],
              unique: true,
              name: "index_inventory_balances_on_product_warehouse"

    add_check_constraint :inventory_balances,
                         "quantity >= 0",
                         name: "inventory_balances_nonnegative"

    add_check_constraint :inventory_balances,
                         "average_cost >= 0",
                         name: "inventory_balances_cost_nonnegative"
  end
end

# frozen_string_literal: true

class AddUserAndRefundsToOrders < ActiveRecord::Migration[8.1]
  def change
    add_reference :orders, :user, null: true, foreign_key: true
    add_column :orders, :refunded_amount, :decimal,
               precision: 16, scale: 2, null: false, default: 0
    add_check_constraint :orders,
                         "refunded_amount >= 0",
                         name: "orders_refunded_amount_nonnegative"
  end
end

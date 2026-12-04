ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Load all fixtures, then explicitly order the tables so foreign keys
    # resolve in dependency order. The test database user does not have the
    # superuser privilege required to disable referential integrity.
    fixtures :all

    self.fixture_table_names = %w[
      currencies
      warehouses
      categories
      category_translations
      units
      unit_translations
      products
      product_translations
      product_units
      product_unit_prices
      barcodes
      inventory_balances
      exchange_rates
      customers
      orders
      order_items
      payments
      inventory_movements
    ]
  end
end

# The local PostgreSQL test user is not a superuser, so Rails cannot disable
# referential integrity while reloading fixtures. Delete rows in reverse
# dependency order and insert them in dependency order instead.
module OrderedFixtureLoad
  def insert_fixtures_set(fixture_set, tables_to_delete = [])
    fixture_inserts = build_fixture_statements(fixture_set)
    table_deletes = tables_to_delete.reverse.map do |table|
      "DELETE FROM #{quote_table_name(table)}"
    end

    transaction(requires_new: true) do
      execute_batch(table_deletes + fixture_inserts, "Fixtures Load")
    end
  end
end

ActiveSupport.on_load(:active_record_postgresqladapter) do
  prepend OrderedFixtureLoad
end

# The same non-superuser restriction prevents Rails from validating every
# foreign key after loading fixtures. Fixture order is maintained explicitly
# above, so skip the redundant validation query.
ActiveRecord.verify_foreign_keys_for_fixtures = false

# Localized routes need a locale when called from tests rather than controllers.
Rails.application.routes.default_url_options[:locale] = I18n.default_locale

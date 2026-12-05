Hardware Store Management System

A Ruby on Rails application for managing hardware store operations, including products, inventory, customers, sales orders, and payments.

Project status: Under Development 🚧

Overview

Hardware Store is a web-based management system designed to simplify and organise the daily operations of a hardware store.

The application is being developed to provide a centralised platform for managing products, stock levels, warehouses, customers, sales transactions, and financial information.

The long-term goal is to provide an integrated store management solution with role-based access for administrators and cashiers.

Planned and Existing Features
Product Management
Product catalogue and SKU management.
Product categories and subcategories.
Multiple units of measurement.
Product barcodes.
Purchase and selling prices.
Product translations (English and Arabic).
Inventory Management
Inventory balance tracking.
Multiple warehouse support.
Stock purchases and sales movements.
Inventory adjustments.
Customer and supplier returns.
Damaged and lost stock tracking.
Product stock valuation.
Customer Management
Customer profiles and contact information.
Customer account balances.
Credit limits.
Customer purchase history.
Sales and Payments
Sales orders and order items.
Order status tracking.
Cash payment recording.
Partial and full payment tracking.
Tax and discount calculations.
Financial Management
Multiple currency support.
Currency exchange rates.
Tax rate management.
User Management (Planned)
Admin authentication.
Cashier authentication.
Role-based permissions.
Dashboard access control.
Technology Stack
Technology	Purpose
Ruby	Programming language
Ruby on Rails 8.1	Backend framework
PostgreSQL	Database
Tailwind CSS	UI styling
Hotwire	Interactive frontend
Turbo	Navigation and page updates
Stimulus	JavaScript interactions
Import Maps	JavaScript dependency management
Propshaft	Asset pipeline
Puma	Application server
Active Storage	File and image attachments
Solid Queue	Background jobs
Solid Cache	Application caching
Solid Cable	WebSocket infrastructure
Development Tools
Brakeman – Security analysis.
Bundler Audit – Dependency security checks.
RuboCop – Ruby code quality.
Capybara – Integration and system testing.
Selenium WebDriver – Browser automation.
Requirements
Ruby (compatible with the project's Gemfile)
Ruby on Rails 8.1
PostgreSQL
Bundler
Node.js (if required by the local development setup)
Installation

Clone the repository:

bash
git clone YOUR_REPOSITORY_URL
cd hardware-store


Install dependencies:

bash
bundle install


Configure the PostgreSQL database credentials using your local Rails database configuration or environment variables.

Create and prepare the database:

bash
bin/rails db:prepare


Start the Rails server:

bash
bin/rails server


Visit:

text
http://localhost:3000

Database

The application uses PostgreSQL.

The database includes entities for:

Products and categories.
Product units and prices.
Barcodes.
Warehouses and inventory balances.
Inventory movements.
Customers.
Orders and order items.
Payments.
Currencies and exchange rates.
Tax rates.

Database migrations and db/schema.rb define the database structure.

Testing

Run the test suite using:

bash
bin/rails test

Project Status

This project is actively under development.

Current development priorities include:

Completing sales and payment functionality.
Introducing Devise authentication.
Implementing Admin and Cashier roles.
Adding role-based authorization.
Improving the dashboard and reporting functionality.

Additional functionality will be documented as it becomes available.

Future Improvements
Additional payment methods.
Advanced sales reports.
Receipt and invoice generation.
Improved inventory analytics.
Enhanced user and permission management.
Contributing

Contributions, suggestions, and feedback are welcome.

License

License information will be added when the project licence is selected.



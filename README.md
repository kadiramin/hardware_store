# 🏗️ Hardware Store Management System

A Ruby on Rails application for managing hardware store operations, including products, inventory, customers, sales orders, and payments.

> **Project status:** Under Development 🚧

## Overview

Hardware Store is a web-based management system designed to simplify and organise the daily operations of a hardware store.

The application provides a centralised platform for managing products, stock levels, warehouses, customers, sales transactions, and financial information.

The long-term goal is to provide an integrated store management solution with role-based access for administrators and cashiers.

## Table of Contents

- [Features](#features)
- [Technology Stack](#technology-stack)
- [Requirements](#requirements)
- [Installation](#installation)
- [Database](#database)
- [Employee roles](#employee-roles)
- [Testing](#testing)
- [Project Status](#project-status)
- [Future Improvements](#future-improvements)
- [Contributing](#contributing)
- [License](#license)

## Features

### Product Management

- Product catalogue and SKU management
- Product categories and subcategories
- Multiple units of measurement
- Product barcodes
- Purchase and selling prices
- Product translations (English and Arabic)

### Inventory Management

- Inventory balance tracking
- Multiple warehouse support
- Stock purchases and sales movements
- Inventory adjustments
- Customer and supplier returns
- Damaged and lost stock tracking
- Product stock valuation

### Customer Management

- Customer profiles and contact information
- Customer account balances
- Credit limits
- Customer purchase history

### Sales and Payments

- Sales orders and order items
- Order status tracking
- Cash payment recording
- Partial and full payment tracking
- Tax and discount calculations

### Financial Management

- Multiple currency support
- Currency exchange rates
- Tax rate management

### User Management

- Admin authentication
- Cashier authentication
- Role-based permissions
- Dashboard access control

## Technology Stack

| Technology | Purpose |
|---|---|
| Ruby | Programming language |
| Ruby on Rails 8.1 | Backend framework |
| PostgreSQL | Database |
| Tailwind CSS | UI styling |
| Hotwire | Interactive frontend |
| Turbo | Navigation and page updates |
| Stimulus | JavaScript interactions |
| Import Maps | JavaScript dependency management |
| Propshaft | Asset pipeline |
| Puma | Application server |
| Active Storage | File and image attachments |
| Solid Queue | Background jobs |
| Solid Cache | Application caching |
| Solid Cable | WebSocket infrastructure |

### Development Tools

| Tool | Purpose |
|---|---|
| Brakeman | Security analysis |
| Bundler Audit | Dependency security checks |
| RuboCop | Ruby code quality |
| Capybara | Integration and system testing |
| Selenium WebDriver | Browser automation |

## Requirements

- Ruby (compatible with the project's `Gemfile`)
- Ruby on Rails 8.1
- PostgreSQL
- Bundler
- Node.js (if required by the local development setup)
- Git

## Installation

Clone the repository:

```bash
git clone YOUR_REPOSITORY_URL
cd hardware-store
```

Install dependencies:

```bash
bundle install
```

Create your local environment file and set the database password plus the
employee accounts that `db/seeds.rb` will create:

```bash
cp .env.example .env
# edit .env with real passwords
```

Prepare the database and seed the default data, currencies and employee
accounts:

```bash
bin/rails db:prepare
bin/rails db:seed
```

Start the Rails server:

```bash
bin/rails server
```

Visit http://localhost:3000 and sign in with one of the accounts from `.env`.

## Database

The application uses PostgreSQL. Configure the database credentials using your
local Rails database configuration or environment variables. The project uses
`dotenv-rails`, so values placed in `.env` are loaded automatically.

Useful database commands:

```bash
bin/rails db:prepare   # create the database, load the schema and run migrations
bin/rails db:migrate   # apply pending migrations
bin/rails db:seed      # create default data, currencies and employee accounts
```

`db:seed` reads the employee account details from `.env`, so make sure the file
is configured before running it.

## Employee roles

| Role | Can do |
| --- | --- |
| `cashier` | Create sales, add customers, record payments, view/print invoices |
| `manager` | Everything a cashier can do, plus returns/refunds, employee list, product and order management |
| `admin` | Everything a manager can do, plus creating/editing/deleting employee accounts |

Accounts cannot be self-registered; an admin creates them from **Employees**.

## Testing

Run the test suite with:

```bash
bin/rails test
```

Run system tests (if configured):

```bash
bin/rails test:system
```

Run the development quality and security checks:

```bash
bundle exec rubocop
bundle exec brakeman --no-pager
bundle exec bundler-audit
```

## Project Status

The project is under active development. The current application includes
product registration with English and Arabic translations, categories, units and
conversion factors, IQD and USD pricing, automatic SKU and barcode generation,
inventory tracking, customer management, sales orders, payments, returns and
refunds, and role-based employee access.

## Future Improvements

- Richer dashboard reporting and sales analytics
- Supplier and purchase-order management
- Barcode label printing
- More comprehensive automated test coverage
- Expanded Arabic translations across all form labels and content
- Backup and restore tooling
- Additional audit logging for administrative actions

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Make your changes and add tests where appropriate.
4. Run the test suite and quality checks.
5. Open a pull request describing the change.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file
for details.

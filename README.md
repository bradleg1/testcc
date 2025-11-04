# Hospitality Management Platform

A comprehensive, AI-native Rails 8 application for hospitality management with multi-tenant architecture, invoice processing, ordering, and inventory management.

## Overview

This application provides a best-practice foundation for hospitality businesses to manage their operations across multiple venues. It features a sophisticated multi-tenant architecture with corporate group-level reporting, making it ideal for organizations managing multiple restaurants, hotels, or hospitality venues.

## Key Features

### 🏢 Multi-Tenant Architecture
- **Corporate Group Level**: Top-level view for CEOs and board members
- **Company/Tenant Level**: Individual business units with isolated data
- **Venue Level**: Specific locations or operational units
- Multi-tenant data isolation with `acts_as_tenant` gem

### 📊 Core Functionality
1. **Invoice Management**
   - Extract and store invoice details
   - Track invoice status (pending, approved, paid)
   - Mark delivery status (received, incomplete, damaged)
   - Push approved invoices to accounting platforms (ready for integration)

2. **Ordering System**
   - Manual and auto-generated orders
   - Algorithmic order quantity estimation based on historical patterns
   - Track order status through fulfillment lifecycle
   - Integration with supplier workflows

3. **Inventory Management**
   - Real-time stock tracking
   - Low stock alerts and reorder point monitoring
   - CSV import capability for third-party integrations
   - Inventory valuation and reporting

4. **Price Change Tracking**
   - Automatic detection of supplier price changes
   - Configurable notification thresholds (default: 10%)
   - In-app notifications with optional alerts
   - Price history and trend analysis

5. **Supplier Management**
   - Many-to-many supplier-venue relationships
   - Contact management and payment terms
   - Product catalog per supplier
   - Performance tracking

### 🤖 AI-Native Design
The application is designed for MCP (Model Context Protocol) integration, enabling AI-powered chat interfaces where directors can:
- Ask questions about business operations
- Generate reports and artifacts on demand
- Query invoices, orders, inventory status
- Receive intelligent insights and recommendations

### 🛠️ Technology Stack

- **Rails 8.1.1**: Latest Rails with modern conventions
- **Ruby 3.3.6**: Current stable Ruby version
- **SQLite3**: Database for development and production
- **Solid Trifecta**: NO REDIS! Using Rails Solid suite:
  - Solid Cache: Database-backed caching
  - Solid Queue: Background job processing
  - Solid Cable: WebSocket connections
- **Devise**: Authentication and user management
- **Pundit**: Authorization and access control
- **acts_as_tenant**: Multi-tenancy support

## Quick Start

```bash
# Install dependencies
bundle install

# Setup database
bin/rails db:create db:migrate db:seed

# Start the server
bin/rails server

# Visit http://localhost:3000
```

### Sample Credentials

- **CEO**: ceo@hospitalitygroup.com / password123
- **Admin**: admin@finedining.com / password123
- **Manager**: manager@sterling.com / password123

## Architecture

### Database Schema

```
CorporateGroup (HGI Corp)
    ├── Company 1 (Fine Dining Co)
    │   ├── Venue 1.1 (The Sterling Restaurant)
    │   └── Venue 1.2 (Harbor Bistro)
    └── Company 2 (Hotel Services LLC)
        └── Venue 2.1 (Grand Plaza Hotel)
```

## API Endpoints (MCP-Ready)

### AI Query Endpoints
```bash
# Company overview
GET /api/v1/ai/overview

# Natural language query
POST /api/v1/ai/query
Body: {"query": "Show me all pending invoices"}

# Recent activity
GET /api/v1/ai/activity

# Alerts and notifications
GET /api/v1/ai/alerts
```

### Resource Endpoints
```bash
# Invoices
GET  /api/v1/invoices
POST /api/v1/invoices/:id/approve
POST /api/v1/invoices/:id/mark_as_paid
GET  /api/v1/invoices/summary

# Orders
GET  /api/v1/orders
POST /api/v1/orders/auto_generate
```

## Seed Data

The seed file creates a realistic scenario:
- 1 Corporate Group
- 2 Companies
- 3 Venues
- 4 Suppliers
- 13 Products
- 4 Users (CEO, Admins, Manager)
- 8 Invoices
- 3 Orders
- 30 Inventory Items
- 6 Price Changes

## Development Notes

### Multi-Tenancy
Uses `acts_as_tenant` for tenant isolation at Company level. Consider reviewing alternative approaches:
- https://github.com/corsego/115-multitenancy-routes-rows

### Background Jobs
Solid Queue handles background jobs. Start the worker:
```bash
bin/jobs
```

### Known Issues
1. InvoiceReceipt foreign key needs refactoring
2. API authentication should use tokens in production
3. Pundit policies need expansion

## Deployment

```bash
# With Kamal (included)
bundle exec kamal deploy

# Or deploy to Heroku, Fly.io, etc.
```

## Future Features
1. Invoice PDF OCR extraction
2. Accounting platform integrations
3. Advanced analytics dashboards
4. Mobile app
5. ML-powered order predictions

---
Built with Rails 8 + Solid Stack (No Redis!)

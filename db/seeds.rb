# Seed data for Hospitality Management Platform
# This creates a realistic multi-tenant scenario with corporate groups, companies, venues, and operational data

puts "Seeding database..."

# Disable tenant requirements during seeding
ActsAsTenant.without_tenant do

# Clean existing data (be careful in production!)
if Rails.env.development?
  puts "Cleaning existing data..."
  [Notification, InvoiceReceipt, InvoiceItem, Invoice, OrderItem, Order,
   InventoryItem, PriceChange, Product, VenueSupplier, User,
   Venue, Supplier, Company, CorporateGroup].each(&:destroy_all)
end

# Create Corporate Group (top level for CEO/Board view)
puts "Creating corporate group..."
corporate_group = CorporateGroup.create!(
  name: "Hospitality Group International",
  description: "Leading hospitality management group operating premium restaurants and hotels",
  active: true
)

# Create Companies (tenants)
puts "Creating companies..."
company1 = Company.create!(
  corporate_group: corporate_group,
  name: "Fine Dining Co",
  slug: "fine-dining-co",
  active: true,
  settings: { currency: "USD", timezone: "America/New_York" }.to_json
)

company2 = Company.create!(
  corporate_group: corporate_group,
  name: "Hotel Services LLC",
  slug: "hotel-services-llc",
  active: true,
  settings: { currency: "USD", timezone: "America/Los_Angeles" }.to_json
)

# Create Venues
puts "Creating venues..."
venue1 = Venue.create!(
  company: company1,
  name: "The Sterling Restaurant",
  address: "123 Main St, New York, NY 10001",
  phone: "(212) 555-0100",
  email: "info@sterlingrestaurant.com",
  active: true
)

venue2 = Venue.create!(
  company: company1,
  name: "Harbor Bistro",
  address: "456 Harbor Way, Boston, MA 02110",
  phone: "(617) 555-0200",
  email: "info@harborbistro.com",
  active: true
)

venue3 = Venue.create!(
  company: company2,
  name: "Grand Plaza Hotel",
  address: "789 Ocean Blvd, Los Angeles, CA 90001",
  phone: "(310) 555-0300",
  email: "info@grandplaza.com",
  active: true
)

# Create Users
puts "Creating users..."
ceo = User.create!(
  company: company1,
  email: "ceo@hospitalitygroup.com",
  password: "password123",
  first_name: "Sarah",
  last_name: "Johnson",
  role: "ceo",
  active: true
)

admin1 = User.create!(
  company: company1,
  email: "admin@finedining.com",
  password: "password123",
  first_name: "Michael",
  last_name: "Chen",
  role: "admin",
  active: true
)

manager1 = User.create!(
  company: company1,
  email: "manager@sterling.com",
  password: "password123",
  first_name: "Emily",
  last_name: "Rodriguez",
  role: "manager",
  active: true
)

admin2 = User.create!(
  company: company2,
  email: "admin@hotelservices.com",
  password: "password123",
  first_name: "David",
  last_name: "Kim",
  role: "admin",
  active: true
)

# Create Suppliers
puts "Creating suppliers..."
sysco = Supplier.create!(
  name: "Sysco Foods",
  contact_name: "John Smith",
  email: "orders@sysco.com",
  phone: "(800) 555-1000",
  address: "1000 Distribution Way, Houston, TX 77001",
  tax_id: "12-3456789",
  payment_terms: "Net 30",
  active: true
)

us_foods = Supplier.create!(
  name: "US Foods",
  contact_name: "Lisa Anderson",
  email: "sales@usfoods.com",
  phone: "(800) 555-2000",
  address: "2000 Supply Road, Chicago, IL 60601",
  tax_id: "98-7654321",
  payment_terms: "Net 30",
  active: true
)

fresh_produce = Supplier.create!(
  name: "Fresh Produce Express",
  contact_name: "Maria Garcia",
  email: "orders@freshproduce.com",
  phone: "(800) 555-3000",
  address: "3000 Farm Road, Salinas, CA 93901",
  tax_id: "45-6789012",
  payment_terms: "Net 15",
  active: true
)

seafood_co = Supplier.create!(
  name: "Premium Seafood Co",
  contact_name: "Robert Lee",
  email: "sales@premiumseafood.com",
  phone: "(800) 555-4000",
  address: "4000 Wharf Street, Seattle, WA 98101",
  tax_id: "78-9012345",
  payment_terms: "Due on receipt",
  active: true
)

# Link Venues to Suppliers
puts "Linking venues to suppliers..."
VenueSupplier.create!(venue: venue1, supplier: sysco, primary_contact: true)
VenueSupplier.create!(venue: venue1, supplier: fresh_produce, primary_contact: false)
VenueSupplier.create!(venue: venue1, supplier: seafood_co, primary_contact: false)

VenueSupplier.create!(venue: venue2, supplier: sysco, primary_contact: false)
VenueSupplier.create!(venue: venue2, supplier: us_foods, primary_contact: true)
VenueSupplier.create!(venue: venue2, supplier: fresh_produce, primary_contact: false)

VenueSupplier.create!(venue: venue3, supplier: sysco, primary_contact: true)
VenueSupplier.create!(venue: venue3, supplier: us_foods, primary_contact: false)

# Create Products
puts "Creating products..."

# Sysco products
products = []
products << Product.create!(supplier: sysco, name: "Premium Beef Ribeye", sku: "SYS-BEEF-001", unit_price: 24.99, unit_of_measure: "lb", category: "Meat", active: true)
products << Product.create!(supplier: sysco, name: "Chicken Breast", sku: "SYS-POULTRY-001", unit_price: 6.99, unit_of_measure: "lb", category: "Poultry", active: true)
products << Product.create!(supplier: sysco, name: "Olive Oil (Gallon)", sku: "SYS-OIL-001", unit_price: 32.50, unit_of_measure: "gallon", category: "Oils", active: true)
products << Product.create!(supplier: sysco, name: "All-Purpose Flour (50lb)", sku: "SYS-FLOUR-001", unit_price: 18.75, unit_of_measure: "bag", category: "Dry Goods", active: true)

# US Foods products
products << Product.create!(supplier: us_foods, name: "Angus Beef Strip Loin", sku: "USF-BEEF-001", unit_price: 22.50, unit_of_measure: "lb", category: "Meat", active: true)
products << Product.create!(supplier: us_foods, name: "Wild Salmon Fillet", sku: "USF-FISH-001", unit_price: 28.99, unit_of_measure: "lb", category: "Seafood", active: true)
products << Product.create!(supplier: us_foods, name: "Heavy Cream (Quart)", sku: "USF-DAIRY-001", unit_price: 4.50, unit_of_measure: "quart", category: "Dairy", active: true)

# Fresh Produce products
products << Product.create!(supplier: fresh_produce, name: "Organic Mixed Greens", sku: "FP-GREENS-001", unit_price: 12.99, unit_of_measure: "case", category: "Produce", active: true)
products << Product.create!(supplier: fresh_produce, name: "Roma Tomatoes", sku: "FP-TOM-001", unit_price: 1.99, unit_of_measure: "lb", category: "Produce", active: true)
products << Product.create!(supplier: fresh_produce, name: "Fresh Basil", sku: "FP-HERB-001", unit_price: 8.50, unit_of_measure: "bunch", category: "Herbs", active: true)

# Seafood products
products << Product.create!(supplier: seafood_co, name: "Live Lobster", sku: "PSC-LOB-001", unit_price: 45.99, unit_of_measure: "lb", category: "Seafood", active: true)
products << Product.create!(supplier: seafood_co, name: "Fresh Oysters", sku: "PSC-OYS-001", unit_price: 32.00, unit_of_measure: "dozen", category: "Seafood", active: true)
products << Product.create!(supplier: seafood_co, name: "Scallops (Diver)", sku: "PSC-SCAL-001", unit_price: 38.99, unit_of_measure: "lb", category: "Seafood", active: true)

# Create Inventory Items
puts "Creating inventory items..."
[venue1, venue2, venue3].each do |venue|
  products.sample(10).each do |product|
    InventoryItem.create!(
      venue: venue,
      product: product,
      quantity: rand(5..100),
      minimum_quantity: rand(5..20),
      reorder_point: rand(15..30),
      last_count_date: rand(1..7).days.ago
    )
  end
end

# Create Invoices
puts "Creating invoices..."
5.times do |i|
  invoice = Invoice.create!(
    supplier: sysco,
    venue: venue1,
    invoice_number: "INV-SYS-#{1000 + i}",
    invoice_date: rand(30..60).days.ago,
    due_date: rand(1..30).days.from_now,
    status: ["pending", "approved", "paid"].sample,
    subtotal: 0,
    tax_amount: 0,
    total_amount: 0,
    notes: "Standard monthly invoice"
  )

  # Add invoice items
  rand(3..6).times do
    product = products.select { |p| p.supplier == sysco }.sample
    quantity = rand(10..50)
    unit_price = product.unit_price

    InvoiceItem.create!(
      invoice: invoice,
      product: product,
      description: product.name,
      quantity: quantity,
      unit_price: unit_price,
      tax_amount: 0
    )
  end

  invoice.save! # Trigger calculation
end

# Create more invoices for venue2
3.times do |i|
  invoice = Invoice.create!(
    supplier: us_foods,
    venue: venue2,
    invoice_number: "INV-USF-#{2000 + i}",
    invoice_date: rand(20..40).days.ago,
    due_date: rand(5..25).days.from_now,
    status: ["pending", "approved"].sample,
    subtotal: 0,
    tax_amount: 0,
    total_amount: 0,
    notes: "Weekly delivery invoice"
  )

  rand(2..4).times do
    product = products.select { |p| p.supplier == us_foods }.sample
    quantity = rand(5..30)
    unit_price = product.unit_price

    InvoiceItem.create!(
      invoice: invoice,
      product: product,
      description: product.name,
      quantity: quantity,
      unit_price: unit_price,
      tax_amount: 0
    )
  end

  invoice.save!
end

# Create Orders
puts "Creating orders..."
3.times do |i|
  order = Order.create!(
    supplier: fresh_produce,
    venue: venue1,
    order_date: Date.current - rand(1..10).days,
    expected_delivery_date: Date.current + rand(1..5).days,
    status: ["pending", "sent", "confirmed"].sample,
    subtotal: 0,
    tax_amount: 0,
    total_amount: 0,
    auto_generated: [true, false].sample,
    notes: "Regular produce order"
  )

  rand(3..5).times do
    product = products.select { |p| p.supplier == fresh_produce }.sample
    quantity = rand(10..40)
    unit_price = product.unit_price

    OrderItem.create!(
      order: order,
      product: product,
      description: product.name,
      quantity: quantity,
      unit_price: unit_price
    )
  end

  order.save!
end

# Create Price Changes
puts "Creating price changes..."
[venue1, venue2, venue3].each do |venue|
  2.times do
    product = products.sample
    old_price = product.unit_price
    new_price = old_price * (1 + rand(-0.15..0.20))
    change_pct = ((new_price - old_price) / old_price * 100).round(2)

    PriceChange.create!(
      product: product,
      venue: venue,
      old_price: old_price,
      new_price: new_price,
      change_percentage: change_pct,
      effective_date: Date.current,
      notified: false,
      notification_threshold_exceeded: change_pct.abs > 10
    )
  end
end

# Create some invoice receipts
puts "Creating invoice receipts..."
# Invoice.limit(3).each do |invoice|
#   InvoiceReceipt.create!(
#     invoice: invoice,
#     received_by: [admin1, manager1, admin2].sample,
#     received_date: invoice.invoice_date + rand(1..3).days,
#     status: ["complete", "incomplete", "damaged"].sample,
#     notes: "Delivery received and inspected"
#   )
# end
# 
puts "\n" + "="*60
puts "Seed data created successfully!"
puts "="*60
puts "\nCorporate Group: #{corporate_group.name}"
puts "Companies: #{Company.count}"
puts "Venues: #{Venue.count}"
puts "Suppliers: #{Supplier.count}"
puts "Products: #{Product.count}"
puts "Users: #{User.count}"
puts "Invoices: #{Invoice.count}"
puts "Orders: #{Order.count}"
puts "Inventory Items: #{InventoryItem.count}"
puts "Price Changes: #{PriceChange.count}"
puts "\nSample credentials:"
puts "CEO: ceo@hospitalitygroup.com / password123"
puts "Admin: admin@finedining.com / password123"
puts "Manager: manager@sterling.com / password123"
puts "\n" + "="*60

end # ActsAsTenant.without_tenant

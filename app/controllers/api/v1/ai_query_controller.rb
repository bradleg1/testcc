module Api
  module V1
    # AI-native controller for MCP integration
    # Provides structured endpoints for AI to query business data
    class AiQueryController < BaseController
      # Get company overview with all key metrics
      def company_overview
        company = current_user.company
        corporate_group = company.corporate_group

        data = {
          company: {
            name: company.name,
            venues_count: company.venues.count,
            active_venues: company.venues.active.count
          },
          corporate_group: if current_user.can_view_corporate_group?
            {
              name: corporate_group.name,
              companies_count: corporate_group.companies.count,
              total_venues: corporate_group.venues.count
            }
          end,
          invoices: {
            total: company.invoices.count,
            pending: company.invoices.pending.count,
            approved: company.invoices.approved.count,
            paid: company.invoices.paid.count,
            total_amount_pending: company.invoices.pending.sum(:total_amount)
          },
          orders: {
            total: company.orders.count,
            pending: company.orders.pending.count,
            sent: company.orders.sent.count
          },
          inventory_value: company.inventory_items.joins(:product).sum("inventory_items.quantity * products.unit_price"),
          low_stock_items: company.inventory_items.low_stock.count,
          recent_price_changes: company.venues.joins(:price_changes).where("price_changes.created_at > ?", 7.days.ago).count
        }

        render json: { overview: data }
      end

      # Natural language query processor
      def query
        query_text = params[:query]
        intent = detect_intent(query_text)

        result = case intent
        when :invoices
          query_invoices(query_text)
        when :orders
          query_orders(query_text)
        when :inventory
          query_inventory(query_text)
        when :suppliers
          query_suppliers(query_text)
        when :price_changes
          query_price_changes(query_text)
        else
          { error: "Could not understand query", suggestion: "Try asking about invoices, orders, inventory, suppliers, or price changes" }
        end

        render json: { query: query_text, intent: intent, result: result }
      end

      # Get recent activity feed
      def activity_feed
        limit = params[:limit]&.to_i || 20

        activities = []

        # Recent invoices
        Invoice.order(created_at: :desc).limit(5).each do |invoice|
          activities << {
            type: "invoice",
            timestamp: invoice.created_at,
            description: "Invoice #{invoice.invoice_number} from #{invoice.supplier.name} - $#{invoice.total_amount}",
            status: invoice.status,
            data: { id: invoice.id, amount: invoice.total_amount }
          }
        end

        # Recent orders
        Order.order(created_at: :desc).limit(5).each do |order|
          activities << {
            type: "order",
            timestamp: order.created_at,
            description: "Order #{order.order_number} to #{order.supplier.name} - $#{order.total_amount}",
            status: order.status,
            auto_generated: order.auto_generated,
            data: { id: order.id, amount: order.total_amount }
          }
        end

        # Recent price changes
        PriceChange.order(created_at: :desc).limit(10).each do |change|
          activities << {
            type: "price_change",
            timestamp: change.created_at,
            description: "#{change.product.name} price changed by #{change.change_percentage.round(2)}%",
            data: { id: change.id, product: change.product.name, old_price: change.old_price, new_price: change.new_price }
          }
        end

        activities.sort_by! { |a| a[:timestamp] }.reverse!
        activities = activities.take(limit)

        render json: { activities: activities }
      end

      # Get alerts and notifications
      def alerts
        alerts = []

        # Low stock alerts
        low_stock = InventoryItem.low_stock.includes(:product, :venue).limit(10)
        low_stock.each do |item|
          alerts << {
            type: "low_stock",
            severity: "warning",
            message: "#{item.product.name} is low in stock at #{item.venue.name}",
            data: { inventory_item_id: item.id, quantity: item.quantity, reorder_point: item.reorder_point }
          }
        end

        # Pending invoices
        pending_invoices = Invoice.pending.where("due_date < ?", 7.days.from_now).limit(5)
        pending_invoices.each do |invoice|
          alerts << {
            type: "pending_invoice",
            severity: "info",
            message: "Invoice #{invoice.invoice_number} due #{invoice.due_date}",
            data: { invoice_id: invoice.id, amount: invoice.total_amount, due_date: invoice.due_date }
          }
        end

        # Recent price increases over threshold
        significant_changes = PriceChange.threshold_exceeded.where("created_at > ?", 7.days.ago)
        significant_changes.each do |change|
          alerts << {
            type: "price_change",
            severity: change.price_increased? ? "warning" : "info",
            message: "#{change.product.name} price #{change.price_increased? ? 'increased' : 'decreased'} by #{change.abs_change_percentage.round(2)}%",
            data: { price_change_id: change.id, old_price: change.old_price, new_price: change.new_price }
          }
        end

        render json: { alerts: alerts, count: alerts.size }
      end

      private

      def detect_intent(query)
        query = query.downcase
        return :invoices if query.match?(/invoice|bill|payment/)
        return :orders if query.match?(/order|purchase|buy/)
        return :inventory if query.match?(/inventory|stock|warehouse/)
        return :suppliers if query.match?(/supplier|vendor/)
        return :price_changes if query.match?(/price|cost/)
        :unknown
      end

      def query_invoices(query)
        invoices = Invoice.includes(:supplier, :venue).order(invoice_date: :desc).limit(10)
        {
          count: Invoice.count,
          recent: invoices.map { |i|
            {
              invoice_number: i.invoice_number,
              supplier: i.supplier.name,
              venue: i.venue.name,
              amount: i.total_amount,
              status: i.status,
              date: i.invoice_date
            }
          }
        }
      end

      def query_orders(query)
        orders = Order.includes(:supplier, :venue).order(order_date: :desc).limit(10)
        {
          count: Order.count,
          recent: orders.map { |o|
            {
              order_number: o.order_number,
              supplier: o.supplier.name,
              venue: o.venue.name,
              amount: o.total_amount,
              status: o.status,
              auto_generated: o.auto_generated
            }
          }
        }
      end

      def query_inventory(query)
        low_stock = InventoryItem.low_stock.includes(:product, :venue).limit(10)
        {
          total_items: InventoryItem.count,
          low_stock_count: InventoryItem.low_stock.count,
          low_stock_items: low_stock.map { |i|
            {
              product: i.product.name,
              venue: i.venue.name,
              quantity: i.quantity,
              reorder_point: i.reorder_point
            }
          }
        }
      end

      def query_suppliers(query)
        suppliers = Supplier.active.limit(20)
        {
          count: Supplier.active.count,
          suppliers: suppliers.map { |s|
            {
              name: s.name,
              contact: s.contact_name,
              email: s.email,
              products_count: s.products.count
            }
          }
        }
      end

      def query_price_changes(query)
        changes = PriceChange.order(effective_date: :desc).limit(20)
        {
          recent_changes: changes.map { |c|
            {
              product: c.product.name,
              venue: c.venue.name,
              old_price: c.old_price,
              new_price: c.new_price,
              change_percentage: c.change_percentage,
              date: c.effective_date
            }
          }
        }
      end
    end
  end
end

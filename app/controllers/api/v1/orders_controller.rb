module Api
  module V1
    class OrdersController < BaseController
      before_action :set_order, only: [:show, :update, :send_to_supplier, :confirm, :receive]

      def index
        @orders = Order.includes(:supplier, :venue, :order_items)
                      .order(order_date: :desc)
                      .page(params[:page])

        render json: {
          orders: serialize_orders(@orders),
          meta: pagination_meta(@orders)
        }
      end

      def show
        render json: { order: serialize_order(@order) }
      end

      def create
        @order = Order.new(order_params)
        authorize @order

        if @order.save
          render json: { order: serialize_order(@order) }, status: :created
        else
          render json: { errors: @order.errors }, status: :unprocessable_entity
        end
      end

      def auto_generate
        venue = Venue.find(params[:venue_id])
        supplier = Supplier.find(params[:supplier_id])

        @order = Order.generate_auto_order(venue: venue, supplier: supplier)

        render json: {
          order: serialize_order(@order),
          message: "Order auto-generated successfully"
        }
      end

      private

      def set_order
        @order = Order.find(params[:id])
      end

      def order_params
        params.require(:order).permit(
          :supplier_id, :venue_id, :order_date, :expected_delivery_date,
          :status, :notes, order_items_attributes: [:product_id, :description, :quantity, :unit_price]
        )
      end

      def serialize_order(order)
        {
          id: order.id,
          order_number: order.order_number,
          supplier: order.supplier.name,
          venue: order.venue.name,
          order_date: order.order_date,
          expected_delivery_date: order.expected_delivery_date,
          status: order.status,
          total_amount: order.total_amount,
          auto_generated: order.auto_generated,
          items: order.order_items.map { |item| serialize_order_item(item) }
        }
      end

      def serialize_orders(orders)
        orders.map { |order| serialize_order(order) }
      end

      def serialize_order_item(item)
        {
          id: item.id,
          product: item.product&.name,
          description: item.description,
          quantity: item.quantity,
          unit_price: item.unit_price,
          total_amount: item.total_amount
        }
      end
    end
  end
end

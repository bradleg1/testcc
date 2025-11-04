module Api
  module V1
    class InvoicesController < BaseController
      before_action :set_invoice, only: [:show, :update, :approve, :mark_as_paid]

      def index
        @invoices = Invoice.includes(:supplier, :venue, :invoice_items)
                          .order(invoice_date: :desc)
                          .page(params[:page])

        render json: {
          invoices: serialize_invoices(@invoices),
          meta: pagination_meta(@invoices)
        }
      end

      def show
        render json: { invoice: serialize_invoice(@invoice) }
      end

      def create
        @invoice = Invoice.new(invoice_params)
        authorize @invoice

        if @invoice.save
          render json: { invoice: serialize_invoice(@invoice) }, status: :created
        else
          render json: { errors: @invoice.errors }, status: :unprocessable_entity
        end
      end

      def update
        authorize @invoice

        if @invoice.update(invoice_params)
          render json: { invoice: serialize_invoice(@invoice) }
        else
          render json: { errors: @invoice.errors }, status: :unprocessable_entity
        end
      end

      def approve
        authorize @invoice
        @invoice.approve!
        render json: { invoice: serialize_invoice(@invoice), message: "Invoice approved successfully" }
      end

      def mark_as_paid
        authorize @invoice
        @invoice.mark_as_paid!
        render json: { invoice: serialize_invoice(@invoice), message: "Invoice marked as paid" }
      end

      # AI-friendly summary endpoint
      def summary
        invoices = Invoice.where(status: params[:status]) if params[:status]
        invoices ||= Invoice.all

        summary_data = {
          total_invoices: invoices.count,
          total_amount: invoices.sum(:total_amount),
          pending_count: invoices.pending.count,
          approved_count: invoices.approved.count,
          paid_count: invoices.paid.count,
          by_supplier: invoices.group(:supplier_id).count,
          by_venue: invoices.group(:venue_id).count
        }

        render json: { summary: summary_data }
      end

      private

      def set_invoice
        @invoice = Invoice.find(params[:id])
      end

      def invoice_params
        params.require(:invoice).permit(
          :supplier_id, :venue_id, :invoice_number, :invoice_date,
          :due_date, :subtotal, :tax_amount, :total_amount, :status, :notes
        )
      end

      def serialize_invoice(invoice)
        {
          id: invoice.id,
          invoice_number: invoice.invoice_number,
          supplier: invoice.supplier.name,
          venue: invoice.venue.name,
          invoice_date: invoice.invoice_date,
          due_date: invoice.due_date,
          subtotal: invoice.subtotal,
          tax_amount: invoice.tax_amount,
          total_amount: invoice.total_amount,
          status: invoice.status,
          received: invoice.received?,
          received_status: invoice.received_status,
          items: invoice.invoice_items.map { |item| serialize_invoice_item(item) }
        }
      end

      def serialize_invoices(invoices)
        invoices.map { |invoice| serialize_invoice(invoice) }
      end

      def serialize_invoice_item(item)
        {
          id: item.id,
          description: item.description,
          quantity: item.quantity,
          unit_price: item.unit_price,
          total_amount: item.total_amount
        }
      end
    end
  end
end

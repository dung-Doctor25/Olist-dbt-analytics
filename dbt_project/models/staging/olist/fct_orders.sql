with orders as (
    select * from {{ ref('stg_olist__orders') }}
),

order_amounts as (
    select * from {{ ref('int_order_items_amounts_grouped') }}
),

final as (
    select
        o.order_id,
        o.customer_id,
        o.order_status,
        o.order_purchase_at,
        o.order_approved_at,
        o.order_delivered_carrier_at,
        o.order_delivered_customer_at,
        o.order_estimated_delivery_at,
        
        -- Tính toán chỉ số vận hành thực tế (Operational Metrics)
        -- Sử dụng timestamp_diff để đo thời gian xử lý đơn hàng bằng đơn vị Ngày (Days)
        timestamp_diff(o.order_delivered_customer_at, o.order_purchase_at, day) as delivery_lead_time_days,
        timestamp_diff(o.order_estimated_delivery_at, o.order_delivered_customer_at, day) as delta_estimated_vs_actual_delivery_days,
        
        -- Tích hợp số liệu tài chính từ tầng Intermediate
        coalesce(a.total_items_count, 0) as total_items_count,
        coalesce(a.total_item_price, 0.0) as total_item_price,
        coalesce(a.total_freight_value, 0.0) as total_freight_value,
        coalesce(a.total_order_amount, 0.0) as total_order_amount
    from orders o
    left join order_amounts a on o.order_id = a.order_id
)

select * from final
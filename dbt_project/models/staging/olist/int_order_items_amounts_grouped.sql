with order_items as (
    select * from {{ ref('stg_olist__order_items') }}
),

grouped as (
    select
        order_id,
        count(order_item_id) as total_items_count,
        sum(price) as total_item_price,
        sum(freight_value) as total_freight_value,
        -- Tính tổng giá trị đơn hàng (Tiền hàng + Phí ship)
        sum(price + freight_value) as total_order_amount
    from order_items
    group by 1
)

select * from grouped
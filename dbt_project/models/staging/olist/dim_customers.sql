with customers as (
    select * from {{ ref('stg_olist__customers') }}
),

orders as (
    select * from {{ ref('stg_olist__orders') }}
),

customer_orders_agg as (
    select
        c.customer_unique_id,
        min(o.order_purchase_at) as first_purchase_at,
        max(o.order_purchase_at) as most_recent_purchase_at,
        count(distinct o.order_id) as total_orders_placed
    from customers c
    join orders o on c.customer_id = o.customer_id
    where o.order_status != 'canceled'
    group by 1
),

final as (
    select
        c.customer_id,
        c.customer_unique_id,
        c.customer_zip_code_prefix,
        c.customer_city,
        c.customer_state,
        a.first_purchase_at,
        a.most_recent_purchase_at,
        coalesce(a.total_orders_placed, 0) as total_orders_placed
    from customers c
    left join customer_orders_agg a on c.customer_unique_id = a.customer_unique_id
)

select * from final
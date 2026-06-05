with source as (
    select * from {{ source('raw_olist', 'olist_order_items_dataset') }}
),

renamed_and_casted as (
    select
        cast(order_id as string) as order_id,
        cast(order_item_id as int64) as order_item_id,
        cast(product_id as string) as product_id,
        cast(seller_id as string) as seller_id,
        cast(shipping_limit_date as timestamp) as shipping_limit_at,
        -- Ép kiểu dữ liệu số
        cast(price as float64) as price,
        cast(freight_value as float64) as freight_value
    from source
)

select * from renamed_and_casted
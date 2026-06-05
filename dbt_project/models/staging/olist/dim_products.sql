with products as (
    select * from {{ source('raw_olist', 'olist_products_dataset') }}
),

translation as (
    select * from {{ source('raw_olist', 'product_category_name_translation') }}
),

joined as (
    select
        cast(p.product_id as string) as product_id,
        -- Xử lý Null: Nếu không tìm thấy từ dịch, giữ nguyên tên gốc, hoặc ghi 'unknown'
        coalesce(t.product_category_name_english, p.product_category_name, 'unknown') as product_category_name,
        cast(p.product_name_lenght as int64) as product_name_length,
        cast(p.product_description_lenght as int64) as product_description_length,
        cast(p.product_photos_qty as int64) as product_photos_qty
    from products p
    left join translation t on p.product_category_name = t.product_category_name
)

select * from joined
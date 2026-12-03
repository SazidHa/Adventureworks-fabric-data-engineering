select
    product_key,
    product_subcategory_key,
    product_sku,
    product_name,
    model_name,
    product_description,
    product_color,
    product_size,
    product_style,
    product_cost,
    product_price,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_products') }}
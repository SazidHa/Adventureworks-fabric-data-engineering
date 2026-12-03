select
    order_date,
    stock_date,
    order_number,
    order_line_item,
    product_key,
    customer_key,
    territory_key,
    order_quantity,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_sales') }}
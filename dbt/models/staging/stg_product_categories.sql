select
    product_category_key,
    category_name,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_product_categories') }}
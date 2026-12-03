select
    product_subcategory_key,
    subcategory_name,
    product_category_key,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_product_subcategories') }}
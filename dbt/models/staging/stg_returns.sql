select
    return_date,
    territory_key,
    product_key,
    return_quantity,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_returns') }}

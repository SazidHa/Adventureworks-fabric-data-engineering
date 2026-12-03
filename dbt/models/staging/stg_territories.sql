select
    territory_key,
    region,
    country,
    continent,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_territories') }}
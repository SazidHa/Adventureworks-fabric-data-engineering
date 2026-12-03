select
    calendar_date,
    source_file,
    batch_id,
    ingestion_timestamp

from {{ source('dbo', 'silver_calendar') }}
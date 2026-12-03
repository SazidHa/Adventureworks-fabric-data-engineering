{{
    config(
        materialized='incremental',
        unique_key=['order_number', 'order_line_item']
    )
}}

select
    order_date,
    stock_date,
    order_number,
    order_line_item,
    product_key,
    customer_key,
    territory_key,
    order_quantity,
    ingestion_timestamp

from {{ ref('stg_sales') }}

{% if is_incremental() %}

where ingestion_timestamp > (
    select max(ingestion_timestamp)
    from {{ this }}
)

{% endif %}
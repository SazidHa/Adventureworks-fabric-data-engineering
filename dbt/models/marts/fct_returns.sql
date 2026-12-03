select
    return_date,
    product_key,
    territory_key,
    return_quantity

from {{ ref('stg_returns') }}
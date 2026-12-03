select
    order_number,
    order_line_item,
    count(*) as record_count

from {{ ref('fct_sales') }}

group by
    order_number,
    order_line_item

having count(*) > 1
with sales as (

    select *
    from {{ ref('stg_sales') }}

),

products as (

    select
        product_key,
        product_cost,
        product_price

    from {{ ref('dim_product') }}

)

select
    s.order_date,
    s.stock_date,
    s.order_number,
    s.order_line_item,
    s.product_key,
    s.customer_key,
    s.territory_key,
    s.order_quantity,

    p.product_price,
    p.product_cost,

    {{ calculate_revenue(
        's.order_quantity',
        'p.product_price'
    ) }} as revenue,

    cast(
        s.order_quantity * p.product_cost
        as decimal(18, 2)
    ) as cost,

    cast(
        (s.order_quantity * p.product_price)
        -
        (s.order_quantity * p.product_cost)
        as decimal(18, 2)
    ) as profit

from sales s

left join products p
    on s.product_key = p.product_key
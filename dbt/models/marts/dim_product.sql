select
    p.product_key,
    p.product_sku,
    p.product_name,
    p.model_name,
    p.product_description,
    p.product_color,
    p.product_size,
    p.product_style,
    p.product_cost,
    p.product_price,

    sc.product_subcategory_key,
    sc.subcategory_name,

    c.product_category_key,
    c.category_name

from {{ ref('stg_products') }} p

left join {{ ref('stg_product_subcategories') }} sc
    on p.product_subcategory_key = sc.product_subcategory_key

left join {{ ref('stg_product_categories') }} c
    on sc.product_category_key = c.product_category_key
{% macro calculate_revenue(quantity_column, price_column) %}

    cast(
        {{ quantity_column }} * {{ price_column }}
        as decimal(18, 2)
    )

{% endmacro %}
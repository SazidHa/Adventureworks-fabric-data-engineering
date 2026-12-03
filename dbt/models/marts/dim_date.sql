select
    calendar_date,

    year(calendar_date) as year,
    datepart(quarter, calendar_date) as quarter,
    month(calendar_date) as month_number,
    cast(datename(month, calendar_date) as varchar(20)) as month_name,
    day(calendar_date) as day_of_month,
    datepart(weekday, calendar_date) as day_of_week,
    cast(datename(weekday, calendar_date) as varchar(20)) as day_name,

    cast(
        concat(
            year(calendar_date),
            '-',
            right(
                '0' + cast(month(calendar_date) as varchar(2)),
                2
            )
        )
        as varchar(7)
    ) as year_month

from {{ ref('stg_calendar') }}
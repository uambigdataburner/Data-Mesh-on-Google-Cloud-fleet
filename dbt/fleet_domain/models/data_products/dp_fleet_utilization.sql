with rentals as (

    select
        inventory_id,

        count(*) as total_rentals,

        sum(
            date_diff(
                date(return_date),
                date(rental_date),
                day
            )
        ) as rental_days,

        max(return_date) as last_rental_date

    from {{ ref('stg_rental') }}

    group by inventory_id

),

fleet as (

    select
        i.inventory_id,
        i.store_id,
        i.fuel_type,
        i.create_date,

        c.producer,
        c.model,
        c.rental_rate

    from {{ ref('stg_inventory') }} i

    left join {{ ref('stg_car') }} c
        on i.car_id = c.car_id

)

select

    f.inventory_id,
    f.store_id,

    f.producer,
    f.model,

    f.fuel_type,

    f.rental_rate,

    coalesce(r.total_rentals, 0) as total_rentals,

    coalesce(r.rental_days, 0) as rental_days,

    date_diff(
        current_date(),
        date(f.create_date),
        day
    ) as fleet_days,

    round(
        safe_divide(
            coalesce(r.rental_days, 0),

            date_diff(
                current_date(),
                date(f.create_date),
                day
            )
        ) * 100,
        2
    ) as utilization_pct,

    r.last_rental_date,

    case
        when r.last_rental_date < date_sub(current_date(), interval 30 day) or r.last_rental_date is null
            then true
        else false
    end as low_activity_flag

from fleet f

left join rentals r
    on f.inventory_id = r.inventory_id
with latest_rental as (

    select

        inventory_id,

        max(return_date) as last_return_date

    from {{ ref('stg_rental') }}

    group by inventory_id

),

fleet as (

    select

        i.inventory_id,
        i.store_id,

        i.production_year,
        i.fuel_type,

        i.license_plates,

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

    f.production_year,

    f.fuel_type,

    f.rental_rate,

    f.license_plates,

    l.last_return_date,

    case
        when l.last_return_date is null
            then true

        when l.last_return_date <= current_date()
            then true

        else false
    end as available_flag

from fleet f

left join latest_rental l
    on f.inventory_id = l.inventory_id
WITH rentals AS (

    SELECT *
    FROM {{ ref('fct_rentals') }}

),

inventory AS (

    SELECT *
    FROM {{ ref('stg_inventory') }}

),

cars AS (

    SELECT *
    FROM {{ ref('stg_car') }}

)

SELECT

    i.inventory_id,

    i.license_plates,

    c.producer,
    c.model,

    i.production_year,
    i.vehicle_age_group,

    i.store_id,

    COALESCE(r.total_rentals, 0) AS total_rentals,

    CASE
        WHEN COALESCE(r.total_rentals, 0) = 0
            THEN 'VERY_LOW'

        WHEN r.total_rentals < 5
            THEN 'LOW'

        WHEN r.total_rentals < 15
            THEN 'MEDIUM'

        ELSE 'HIGH'
    END AS rental_performance_segment

FROM inventory i

LEFT JOIN cars c
    ON i.car_id = c.car_id

LEFT JOIN rentals r
    ON i.inventory_id = r.inventory_id
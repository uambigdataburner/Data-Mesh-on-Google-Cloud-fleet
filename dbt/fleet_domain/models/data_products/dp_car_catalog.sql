SELECT

    i.inventory_id,
    i.license_plates,

    c.producer,
    c.model,

    i.production_year,
    i.vehicle_age,
    i.vehicle_age_group,

    i.fuel_type,

    i.store_id,

    c.rental_rate,
    i.purchase_price,
    i.sell_price

FROM {{ ref('stg_inventory') }} i

LEFT JOIN {{ ref('stg_car') }} c
    ON i.car_id = c.car_id
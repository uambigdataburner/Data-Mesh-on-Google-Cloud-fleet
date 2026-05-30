SELECT
    inventory_id,
    car_id,
    store_id,

    production_year,
    fuel_type,

    CAST(purchase_price AS NUMERIC) AS purchase_price,
    CAST(sell_price AS NUMERIC) AS sell_price,

    license_plates,

    create_date,
    last_update,

    -- 🔹 derived fields
    EXTRACT(YEAR FROM CURRENT_DATE()) - production_year
        AS vehicle_age,

    CASE
        WHEN production_year >= 2020 THEN 'NEW'
        WHEN production_year >= 2015 THEN 'MID'
        ELSE 'OLD'
    END AS vehicle_age_group

FROM {{ source('wheelie', 'inventory') }}
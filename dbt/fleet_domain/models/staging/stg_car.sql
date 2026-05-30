SELECT
    car_id,
    producer,
    model,

    CAST(rental_rate AS NUMERIC) AS rental_rate,

    create_date,
    last_update

FROM {{ source('wheelie', 'car') }}
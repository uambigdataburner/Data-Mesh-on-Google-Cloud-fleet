select
  inventory_id,
  count(*) as total_rentals
from {{ ref('stg_rental') }}
group by inventory_id
with cnt_overdue_payments as (
SELECT 
    inventory_id
    ,countif(is_paid_after_deadline) as occ_paid_after_deadline 
    ,avg(days_from_payment_deadline) as avg_days_overdue
FROM {{ ref('dp_rental_payment_ledger')}} as pl 
group by inventory_id
)

select
  crp.inventory_id
  ,crp.total_rentals
  ,crp.rental_performance_segment
  ,crp.vehicle_age_group
  ,pl.occ_paid_after_deadline
  ,pl.avg_days_overdue
from {{ ref('dp_car_rental_performance') }} as crp
left join cnt_overdue_payments as pl    
on crp.inventory_id = pl.inventory_id
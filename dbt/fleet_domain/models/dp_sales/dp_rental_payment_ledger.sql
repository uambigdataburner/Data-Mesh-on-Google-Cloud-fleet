select *
from {{ source('sales_products', 'dp_rental_payment_ledger') }}
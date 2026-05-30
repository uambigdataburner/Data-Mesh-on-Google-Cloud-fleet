select *
from {{ source('sales_products', 'dp_customer_sales_activity') }}
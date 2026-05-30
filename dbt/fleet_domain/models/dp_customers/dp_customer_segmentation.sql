select *
from {{ source('crm_data_products', 'dp_customer_segmentation') }}
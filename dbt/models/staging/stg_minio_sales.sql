{{ config(materialized='view') }}

-- Development/demo MinIO-origin sales fixture is exposed through the
-- PostgreSQL_BusinessDB Dremio source until the physical MinIO source is wired.
-- Replace this source relation only when the production MinIO VDS is available.
SELECT
    sale_id,
    sale_date,
    category,
    product_name,
    quantity,
    unit_price,
    discount,
    region,
    total_amount
FROM PostgreSQL_BusinessDB."public".minio_sales_simulation

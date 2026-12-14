{{ config(materialized='view') }}

-- Development fixture for the MinIO-origin customer feed. The synthetic
-- relation is PostgreSQL-backed until the physical MinIO Dremio VDS is wired.
SELECT
    customer_id,
    name as customer_name,
    email,
    phone,
    city,
    country
FROM PostgreSQL_BusinessDB."public".minio_customers_simulation

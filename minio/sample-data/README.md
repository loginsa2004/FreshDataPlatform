# ArcaP MinIO sample data (synthetic development fixtures)

These files were imported from ArcaP's MinIO sample-data directory to preserve
its useful object-store demonstration data in the unified platform.

| File | Purpose | Key fields |
|---|---|---|
| customers_external.csv | External customer feed | customer_id, name, email, address, city, country, customer_tier |
| products_catalog.csv | Product catalogue | product_sku, product_name, category, supplier_code, quality_rating |
| inventory_detailed.csv | Inventory snapshot | product_id, cost, retail_price, inventory_on_hand, reorder_level |
| transactions_2025.csv | Transaction feed | transaction_id, customer_id, transaction_date, amount, currency, status |
| analytics_summary.json | Aggregated sales/operations sample | sales, product performance, customer segments, inventory and fulfillment metrics |

All records are fixtures for development, connector tests and data-quality
demonstrations. They are not verified production data and must not be used as
real customer records. The customer CSV includes synthetic contact fields.

The Compose bucket initializer copies these files into:
`s3://bronze/arcap_sample/`

Register the MinIO endpoint as an S3-compatible Dremio source only after
configuring a read-only Dremio identity and verifying the bucket contents.

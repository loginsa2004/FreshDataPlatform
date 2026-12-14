-- Unified ArcaP business source bootstrap.
-- Synthetic development fixtures only; never load customer/production data here.
-- Mounted into the arcap-postgres container and run once for a fresh data volume.

CREATE TABLE IF NOT EXISTS public.customers (
    id BIGSERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(32),
    address VARCHAR(255),
    city VARCHAR(100),
    country VARCHAR(100),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS public.orders (
    id BIGSERIAL PRIMARY KEY,
    customer_id BIGINT NOT NULL REFERENCES public.customers(id),
    order_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(32) NOT NULL DEFAULT 'pending',
    total_amount NUMERIC(12, 2) NOT NULL CHECK (total_amount >= 0)
);

-- Phase-3 comparison fixture representing a second (MinIO-origin) customer feed.
CREATE TABLE IF NOT EXISTS public.minio_customers_simulation (
    customer_id BIGINT PRIMARY KEY,
    name VARCHAR(201) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(32),
    city VARCHAR(100),
    country VARCHAR(100),
    signup_date TIMESTAMPTZ
);

-- Synthetic sales records shaped to match dbt/models/staging/stg_minio_sales.sql.
CREATE TABLE IF NOT EXISTS public.minio_sales_simulation (
    sale_id VARCHAR(64) PRIMARY KEY,
    sale_date DATE NOT NULL,
    category VARCHAR(100),
    product_name VARCHAR(200),
    quantity INTEGER NOT NULL CHECK (quantity >= 0),
    unit_price NUMERIC(12, 2) NOT NULL CHECK (unit_price >= 0),
    discount NUMERIC(8, 2) NOT NULL DEFAULT 0 CHECK (discount >= 0),
    region VARCHAR(100),
    total_amount NUMERIC(14, 2) NOT NULL CHECK (total_amount >= 0)
);

INSERT INTO public.customers
    (id, first_name, last_name, email, phone, address, city, country)
VALUES
    (1, 'Asha', 'Rao', 'asha.rao@example.invalid', '+91-9000000001', 'Demo Road 1', 'Chennai', 'India'),
    (2, 'Kiran', 'Das', 'kiran.das@example.invalid', '+91-9000000002', 'Demo Road 2', 'Bengaluru', 'India'),
    (3, 'Mira', 'Sen', 'mira.sen@example.invalid', '+91-9000000003', 'Demo Road 3', 'Kolkata', 'India'),
    (4, 'Dev', 'Iyer', 'dev.iyer@example.invalid', '+91-9000000004', 'Demo Road 4', 'Chennai', 'India'),
    (5, 'Nila', 'Kumar', 'nila.kumar@example.invalid', '+91-9000000005', 'Demo Road 5', 'Coimbatore', 'India')
ON CONFLICT (id) DO NOTHING;

SELECT setval(
    pg_get_serial_sequence('public.customers', 'id'),
    GREATEST(COALESCE((SELECT MAX(id) FROM public.customers), 1), 1),
    true
);

INSERT INTO public.orders (id, customer_id, order_date, status, total_amount)
VALUES
    (1, 1, '2026-01-10T10:00:00Z', 'completed', 1250.00),
    (2, 2, '2026-01-11T11:00:00Z', 'completed', 850.50),
    (3, 3, '2026-01-12T12:00:00Z', 'processing', 420.00),
    (4, 1, '2026-01-13T13:00:00Z', 'completed', 300.00),
    (5, 5, '2026-01-14T14:00:00Z', 'pending', 990.00)
ON CONFLICT (id) DO NOTHING;

SELECT setval(
    pg_get_serial_sequence('public.orders', 'id'),
    GREATEST(COALESCE((SELECT MAX(id) FROM public.orders), 1), 1),
    true
);

INSERT INTO public.minio_customers_simulation
    (customer_id, name, email, phone, city, country, signup_date)
VALUES
    (1, 'Asha Rao', 'asha.rao@example.invalid', '+91-9100000001', 'Chennai', 'India', '2026-01-01T00:00:00Z'),
    (2, 'Kiran Das', 'kiran.das@example.invalid', '+91-9100000002', 'Bengaluru', 'India', '2026-01-02T00:00:00Z'),
    (4, 'Dev Iyer', 'dev.iyer@example.invalid', '+91-9100000004', 'Chennai', 'India', '2026-01-04T00:00:00Z'),
    (6, 'Tara Bose', 'tara.bose@example.invalid', '+91-9100000006', 'Kolkata', 'India', '2026-01-06T00:00:00Z')
ON CONFLICT (customer_id) DO NOTHING;

INSERT INTO public.minio_sales_simulation
    (sale_id, sale_date, category, product_name, quantity, unit_price, discount, region, total_amount)
VALUES
    ('sale-demo-001', '2026-01-10', 'Stationery', 'Notebook', 10, 50.00, 0.00, 'South', 500.00),
    ('sale-demo-002', '2026-01-11', 'Stationery', 'Pen Set', 5, 80.00, 10.00, 'South', 390.00),
    ('sale-demo-003', '2026-01-12', 'Office', 'Desk Organizer', 3, 250.00, 25.00, 'West', 725.00),
    ('sale-demo-004', '2026-01-13', 'Stationery', 'Sketch Book', 4, 120.00, 0.00, 'East', 480.00)
ON CONFLICT (sale_id) DO NOTHING;

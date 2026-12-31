-- MCMP117 Term Project - PostgreSQL Schema & Seed Data (Role R4)
-- Two related tables (brands, products) with >= 10 rows each.

CREATE TABLE IF NOT EXISTS brands (
    brand_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    country VARCHAR(60) NOT NULL,
    founded_year INT NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
    product_id SERIAL PRIMARY KEY,
    brand_id INT NOT NULL REFERENCES brands(brand_id) ON DELETE CASCADE,
    sku VARCHAR(40) NOT NULL UNIQUE,
    product_name VARCHAR(120) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    stock_qty INT NOT NULL CHECK (stock_qty >= 0)
);

INSERT INTO brands (name, country, founded_year) VALUES
    ('Nike', 'United States', 1964),
    ('Jordan', 'United States', 1984),
    ('Adidas', 'Germany', 1949),
    ('Puma', 'Germany', 1948),
    ('New Balance', 'United States', 1906),
    ('ASICS', 'Japan', 1949),
    ('Salomon', 'France', 1947),
    ('On Running', 'Switzerland', 2010),
    ('Reebok', 'United Kingdom', 1958),
    ('Converse', 'United States', 1908),
    ('Vans', 'United States', 1966),
    ('Hoka', 'France', 2009)
ON CONFLICT (name) DO NOTHING;

INSERT INTO products (brand_id, sku, product_name, category, unit_price, stock_qty)
SELECT b.brand_id, v.sku, v.product_name, v.category, v.unit_price, v.stock_qty
FROM (VALUES
    ('Nike', 'NK-AF1-01', 'Air Force 1 07', 'Footwear', 115.00, 45),
    ('Nike', 'NK-PEG-41', 'Pegasus 41', 'Running', 140.00, 30),
    ('Jordan', 'JD-AJ1-85', 'Air Jordan 1 Retro High', 'Footwear', 180.00, 22),
    ('Jordan', 'JD-AJ4-SB', 'Air Jordan 4 Retro', 'Footwear', 215.00, 15),
    ('Adidas', 'AD-SAM-OG', 'Samba OG', 'Footwear', 100.00, 60),
    ('Adidas', 'AD-UB5-01', 'Ultraboost 5', 'Running', 180.00, 25),
    ('Puma', 'PM-PAL-01', 'Palermo Leather', 'Footwear', 90.00, 40),
    ('New Balance', 'NB-990-V6', '990v6 Made in USA', 'Running', 200.00, 18),
    ('ASICS', 'AS-GEL-K31', 'Gel-Kayano 31', 'Running', 165.00, 28),
    ('Salomon', 'SL-XT6-01', 'XT-6 Gore-Tex', 'Trail', 220.00, 14),
    ('On Running', 'ON-CLD-50', 'Cloud 5', 'Running', 149.00, 35),
    ('Reebok', 'RB-CLB-85', 'Club C 85 Vintage', 'Footwear', 95.00, 50),
    ('Converse', 'CV-CT7-01', 'Chuck 70 High', 'Footwear', 90.00, 42),
    ('Vans', 'VN-OLD-SK', 'Old Skool', 'Footwear', 75.00, 55),
    ('Hoka', 'HK-CLF-09', 'Clifton 9', 'Running', 145.00, 32)
) AS v(brand_name, sku, product_name, category, unit_price, stock_qty)
JOIN brands b ON b.name = v.brand_name
ON CONFLICT (sku) DO NOTHING;
SELECT
    (SELECT COUNT(*) FROM brands) AS brands_count,
    (SELECT COUNT(*) FROM products) AS products_count;

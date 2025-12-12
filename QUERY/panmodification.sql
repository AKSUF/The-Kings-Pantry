create database panti;
use panti;


CREATE TABLE vendors (
    vendor_id INT PRIMARY KEY,
    vendor_name VARCHAR(100),
    region VARCHAR(100),
    contact_first_name VARCHAR(50),
    contact_last_name VARCHAR(50),
    supply_type VARCHAR(50),
    is_active_flag BOOLEAN,
    preferred_vendor_flag BOOLEAN
);

CREATE TABLE sales_order_detail (
    sales_order_detail_id VARCHAR(50) PRIMARY KEY,
    sales_order_id VARCHAR(50),
    product_id INT,
    quantity_ordered INT,
    unit_price DECIMAL(10,2),
    discount_per_unit DECIMAL(10,2),
    discount_pct DECIMAL(10,2),
    line_subtotal DECIMAL(10,2),
    line_tax DECIMAL(10,2),
    net_sales DECIMAL(10,2),
    cost DECIMAL(10,2),
    margin DECIMAL(10,2),
    line_status VARCHAR(20),
    category VARCHAR(100),
    brand_name VARCHAR(100)
);

CREATE TABLE sales_order (
    sales_order_id VARCHAR(50) PRIMARY KEY,
    order_date DATE,
    customer_id INT,
    sales_channel VARCHAR(50),
    order_status VARCHAR(30),
    payment_method VARCHAR(30),
    subtotal DECIMAL(10,2),
    discount_total DECIMAL(10,2),
    tax_total DECIMAL(10,2),
    order_total DECIMAL(10,2),
    created_date DATE
);

CREATE TABLE sales_channel_dim (
    sales_channel VARCHAR(50) PRIMARY KEY,
    prefix VARCHAR(10),
    real_world_equivalent VARCHAR(100)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(200),
    item_taxonomy_1 VARCHAR(100),
    item_taxonomy_2 VARCHAR(100),
    brand_name VARCHAR(100),
    is_private_label BOOLEAN,
    private_label_tier VARCHAR(50),
    vendor_id INT NULL,
    purchase_cost DECIMAL(10,2),
    landed_cost DECIMAL(10,2),
    base_price DECIMAL(10,2),
    margin_percentage DECIMAL(10,2),
    is_active_flag BOOLEAN,
    is_stock_item BOOLEAN,
    is_discontinued_flag BOOLEAN,
    unit_size VARCHAR(50),
    brand_id INT
);

CREATE TABLE tax_category (
    category_type VARCHAR(150) PRIMARY KEY,
    rate_pct DECIMAL(5,2),
    note VARCHAR(200)
);
CREATE TABLE discount_behavior (
    channel VARCHAR(50) PRIMARY KEY,
    ranges VARCHAR(20),
    behavior VARCHAR(150)
);
CREATE TABLE customer_type_dim (
    type VARCHAR(50) PRIMARY KEY,
    definition VARCHAR(200),
    channels VARCHAR(200),
    approx_pct DECIMAL(5,2),
    notes VARCHAR(200)
);

CREATE TABLE category_distribution (
    category VARCHAR(100) PRIMARY KEY,
    raven_prime DECIMAL(5,2),
    market_stall DECIMAL(5,2),
    guild_supply DECIMAL(5,2),
    court_catering DECIMAL(5,2)
);

-- 1. Create table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    customer_type VARCHAR(50),
    b2b_flag BOOLEAN,
    account_type VARCHAR(50),
    loyalty_id VARCHAR(100),
    tax_id VARCHAR(100),
    payment_terms VARCHAR(50),
    credit_limit DECIMAL(12,2),
    parent_customer_id INT NULL,
    is_active_flag BOOLEAN,
    date_opened DATE,
    manor_or_quarter VARCHAR(100),
    holdfast_name VARCHAR(100),
    town_or_keep VARCHAR(100),
    realm VARCHAR(100),
    status VARCHAR(50)
);
CREATE TABLE brand (
    vendor_id INT PRIMARY KEY,
    vendor_name VARCHAR(100),
    region VARCHAR(50),
    contact_first_name VARCHAR(50),
    contact_last_name VARCHAR(50),
    supply_type VARCHAR(50),
    is_active_flag BOOLEAN,
    preferred_vendor_flag BOOLEAN
);

show tables;
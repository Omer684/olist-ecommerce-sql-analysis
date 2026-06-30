USE olist;
-- Create tables with correct types
CREATE TABLE olist_customers_dataset (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(5)
);

CREATE TABLE olist_orders_dataset (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);

CREATE TABLE olist_order_items_dataset (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2)
);

CREATE TABLE olist_order_payments_dataset (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2)
);

CREATE TABLE olist_order_reviews_dataset (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title VARCHAR(255),
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);

CREATE TABLE olist_products_dataset (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE olist_sellers_dataset (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(5)
);

CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

-- STEP 3: Add indexes (before loading data)
ALTER TABLE olist_customers_dataset ADD INDEX idx_customer_id (customer_id);
ALTER TABLE olist_customers_dataset ADD INDEX idx_customer_unique_id (customer_unique_id);

ALTER TABLE olist_orders_dataset ADD INDEX idx_order_id (order_id);
ALTER TABLE olist_orders_dataset ADD INDEX idx_customer_id (customer_id);

ALTER TABLE olist_order_items_dataset ADD INDEX idx_order_id (order_id);
ALTER TABLE olist_order_items_dataset ADD INDEX idx_product_id (product_id);
ALTER TABLE olist_order_items_dataset ADD INDEX idx_seller_id (seller_id);

ALTER TABLE olist_order_payments_dataset ADD INDEX idx_order_id (order_id);

ALTER TABLE olist_order_reviews_dataset ADD INDEX idx_order_id (order_id);

ALTER TABLE olist_products_dataset ADD INDEX idx_product_id (product_id);

ALTER TABLE olist_sellers_dataset ADD INDEX idx_seller_id (seller_id);

ALTER TABLE product_category_name_translation ADD INDEX idx_category_name (product_category_name);


--  Load data
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Orders: handles blank date fields by converting them to NULL
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE olist_orders_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, @purchase_ts, @approved_ts, @carrier_date, @delivered_date, @estimated_date)
SET
    order_purchase_timestamp = IF(@purchase_ts = '', NULL, @purchase_ts),
    order_approved_at = IF(@approved_ts = '', NULL, @approved_ts),
    order_delivered_carrier_date = IF(@carrier_date = '', NULL, @carrier_date),
    order_delivered_customer_date = IF(@delivered_date = '', NULL, @delivered_date),
    order_estimated_delivery_date = IF(@estimated_date = '', NULL, @estimated_date);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE olist_order_payments_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
IGNORE INTO TABLE olist_order_reviews_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE olist_products_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_category_name, @name_len, @desc_len, @photos_qty, @weight, @length, @height, @width)
SET
    product_name_lenght = IF(@name_len = '', NULL, @name_len),
    product_description_lenght = IF(@desc_len = '', NULL, @desc_len),
    product_photos_qty = IF(@photos_qty = '', NULL, @photos_qty),
    product_weight_g = IF(@weight = '', NULL, @weight),
    product_length_cm = IF(@length = '', NULL, @length),
    product_height_cm = IF(@height = '', NULL, @height),
    product_width_cm = IF(@width = '', NULL, @width);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE olist_sellers_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE product_category_name_translation
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- STEP 5: Verify row counts
SELECT
  (SELECT COUNT(*) FROM olist_customers_dataset) AS customers,
  (SELECT COUNT(*) FROM olist_orders_dataset) AS orders,
  (SELECT COUNT(*) FROM olist_order_items_dataset) AS order_items,
  (SELECT COUNT(*) FROM olist_order_payments_dataset) AS payments,
  (SELECT COUNT(*) FROM olist_order_reviews_dataset) AS reviews,
  (SELECT COUNT(*) FROM olist_products_dataset) AS products,
  (SELECT COUNT(*) FROM olist_sellers_dataset) AS sellers,
  (SELECT COUNT(*) FROM product_category_name_translation) AS translation;
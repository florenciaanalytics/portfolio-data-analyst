IF DB_ID('olist') IS NULL
    CREATE DATABASE olist;
GO

USE olist;
GO

DROP TABLE IF EXISTS order_reviews;
DROP TABLE IF EXISTS order_payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS product_category;
DROP TABLE IF EXISTS geolocation;
DROP TABLE IF EXISTS sellers;
DROP TABLE IF EXISTS customers;
GO

/* =========================
   TABLAS PADRE
   ========================= */

CREATE TABLE customers (
    customer_id               VARCHAR(32)   NOT NULL PRIMARY KEY,
    customer_unique_id        VARCHAR(32)   NOT NULL,
    customer_zip_code_prefix  VARCHAR(5)    NOT NULL,
    customer_city             NVARCHAR(60)  NOT NULL,
    customer_state            CHAR(2)       NOT NULL
);

-- NUEVO: traducción de categorías
CREATE TABLE product_category (
    product_category_name          VARCHAR(60)  NOT NULL PRIMARY KEY,
    product_category_name_english  VARCHAR(60)  NOT NULL
);

-- NUEVO: vendedores
CREATE TABLE sellers (
    seller_id               VARCHAR(32)   NOT NULL PRIMARY KEY,
    seller_zip_code_prefix  VARCHAR(5)    NOT NULL,
    seller_city             NVARCHAR(60)  NOT NULL,
    seller_state            CHAR(2)       NOT NULL
);

-- NUEVO: geolocalización (sin clave primaria: el código postal se repite)
CREATE TABLE geolocation (
    geolocation_zip_code_prefix  VARCHAR(5)    NOT NULL,
    geolocation_lat              FLOAT         NOT NULL,
    geolocation_lng              FLOAT         NOT NULL,
    geolocation_city             NVARCHAR(60)  NOT NULL,
    geolocation_state            CHAR(2)       NOT NULL
);

-- NUEVO: productos
-- La FK hacia product_category se agrega en 02_dml.sql, después de
-- cargar los datos, porque hay categorías sin traducción.
CREATE TABLE products (
    product_id                  VARCHAR(32)  NOT NULL PRIMARY KEY,
    product_category_name       VARCHAR(60)  NULL,
    product_name_lenght         INT          NULL,   -- "lenght": así viene en el dataset
    product_description_lenght  INT          NULL,
    product_photos_qty          INT          NULL,
    product_weight_g            INT          NULL,
    product_length_cm           INT          NULL,
    product_height_cm           INT          NULL,
    product_width_cm            INT          NULL
);

/* =========================
   PEDIDOS
   ========================= */

CREATE TABLE orders (
    order_id                       VARCHAR(32)   NOT NULL PRIMARY KEY,
    customer_id                    VARCHAR(32)   NOT NULL,
    order_status                   VARCHAR(20)   NOT NULL,
    order_purchase_timestamp       DATETIME2(0)  NOT NULL,
    order_approved_at              DATETIME2(0)  NULL,
    order_delivered_carrier_date   DATETIME2(0)  NULL,
    order_delivered_customer_date  DATETIME2(0)  NULL,
    order_estimated_delivery_date  DATE          NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

/* =========================
   TABLAS QUE DEPENDEN DE ORDERS
   (claves compuestas: van al final con CONSTRAINT)
   ========================= */

-- NUEVO: ítems de cada pedido
CREATE TABLE order_items (
    order_id             VARCHAR(32)    NOT NULL,
    order_item_id        INT            NOT NULL,
    product_id           VARCHAR(32)    NOT NULL,
    seller_id            VARCHAR(32)    NOT NULL,
    shipping_limit_date  DATETIME2(0)   NOT NULL,
    price                DECIMAL(10,2)  NOT NULL,
    freight_value        DECIMAL(10,2)  NOT NULL,
    CONSTRAINT PK_order_items PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id),
    FOREIGN KEY (seller_id)  REFERENCES sellers (seller_id)
);

-- NUEVO: pagos
CREATE TABLE order_payments (
    order_id              VARCHAR(32)    NOT NULL,
    payment_sequential    INT            NOT NULL,
    payment_type          VARCHAR(20)    NOT NULL,
    payment_installments  INT            NOT NULL,
    payment_value         DECIMAL(10,2)  NOT NULL,
    CONSTRAINT PK_order_payments PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);

-- NUEVO: reseñas
CREATE TABLE order_reviews (
    review_id                VARCHAR(32)    NOT NULL,
    order_id                 VARCHAR(32)    NOT NULL,
    review_score             INT            NOT NULL,
    review_comment_title     NVARCHAR(100)  NULL,
    review_comment_message   NVARCHAR(MAX)  NULL,
    review_creation_date     DATETIME2(0)   NOT NULL,
    review_answer_timestamp  DATETIME2(0)   NOT NULL,
    CONSTRAINT PK_order_reviews PRIMARY KEY (review_id, order_id),
    FOREIGN KEY (order_id) REFERENCES orders (order_id)
);
GO

/* =========================
   ALTER TABLE
   Regla de negocio: la nota de una reseña va de 1 a 5
   ========================= */

ALTER TABLE order_reviews
    ADD CONSTRAINT CK_order_reviews_score
    CHECK (review_score BETWEEN 1 AND 5);
GO

SELECT TOP 10 * FROM customers;
SELECT TOP 10 * FROM product_category;
SELECT TOP 10 * FROM sellers;
SELECT TOP 10 * FROM geolocation;
SELECT TOP 10 * FROM products;
SELECT TOP 10 * FROM orders;
SELECT TOP 10 * FROM order_items;
SELECT TOP 10 * FROM order_payments;
SELECT TOP 10 * FROM order_reviews;
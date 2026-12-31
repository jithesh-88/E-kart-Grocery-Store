-- Creates the database that the backend uses.
-- Run once:  mysql -u root -p < database/schema.sql

CREATE DATABASE IF NOT EXISTS emart_inventory;
USE emart_inventory;

CREATE TABLE IF NOT EXISTS products (
    product_id     BIGINT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(255),
    category       VARCHAR(255),
    price          DOUBLE,
    stock_quantity INT
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(255),
    phone       VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS suppliers (
    supplier_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(255),
    contact     VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS stock_updates (
    update_id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id     BIGINT NOT NULL,
    supplier_id    BIGINT NOT NULL,
    quantity_added INT NOT NULL,
    update_date    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id)  REFERENCES products (product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id     BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id  BIGINT,
    order_date   DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DOUBLE,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE IF NOT EXISTS order_item (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id   BIGINT,
    product_id BIGINT,
    quantity   INT NOT NULL,
    subtotal   DOUBLE NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

DROP PROCEDURE IF EXISTS place_order;

DELIMITER //

-- Saves an order and reduces the stock together, or changes nothing.
CREATE PROCEDURE place_order(IN p_customer BIGINT, IN p_product BIGINT, IN p_quantity INT)
BEGIN
    DECLARE v_price DOUBLE;
    DECLARE v_stock INT;
    DECLARE v_order BIGINT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be more than zero';
    END IF;

    START TRANSACTION;

    -- FOR UPDATE makes two orders for the same product wait for each other
    SELECT price, stock_quantity INTO v_price, v_stock
    FROM products WHERE product_id = p_product FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
    END IF;
    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
    END IF;

    INSERT INTO orders (customer_id, order_date, total_amount)
    VALUES (p_customer, NOW(), v_price * p_quantity);
    SET v_order = LAST_INSERT_ID();

    INSERT INTO order_item (order_id, product_id, quantity, subtotal)
    VALUES (v_order, p_product, p_quantity, v_price * p_quantity);

    UPDATE products SET stock_quantity = stock_quantity - p_quantity
    WHERE product_id = p_product;

    COMMIT;
END //

DELIMITER ;

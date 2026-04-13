CREATE TABLE products (
                          product_id SERIAL PRIMARY KEY,
                          name VARCHAR(50),
                          stock INT
);
CREATE TABLE sales (
                       sale_id SERIAL PRIMARY KEY,
                       product_id INT REFERENCES products(product_id),
                       quantity INT
);
INSERT INTO products (name, stock) VALUES ('Laptop Dell', 10);
INSERT INTO products (name, stock) VALUES ('iPhone 15', 5);
CREATE OR REPLACE FUNCTION check_stock_before_sale()
    RETURNS TRIGGER AS $$
DECLARE
    current_stock INT;
BEGIN
    SELECT stock INTO current_stock
    FROM products
    WHERE product_id = NEW.product_id;
    IF current_stock < NEW.quantity THEN
        RAISE EXCEPTION 'Không đủ hàng trong kho! Hiện còn: %, bạn muốn mua: %', current_stock, NEW.quantity;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
CREATE TRIGGER trg_check_stock
    BEFORE INSERT ON sales
    FOR EACH ROW
EXECUTE FUNCTION check_stock_before_sale();
INSERT INTO sales (product_id, quantity) VALUES (1, 3);
INSERT INTO sales (product_id, quantity) VALUES (2, 10);
INSERT INTO sales (product_id, quantity) VALUES (2, 10);
DROP SCHEMA IF EXISTS brsmv07 CASCADE;

CREATE SCHEMA brsmv07;

SET search_path TO brsmv07, public;

CREATE TABLE Categories (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE Staff (
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position  VARCHAR(100) NOT NULL,
    hire_date DATE         NOT NULL
);

CREATE TABLE Items (
    id          SERIAL PRIMARY KEY,
    category_id INTEGER NOT NULL REFERENCES Categories (id),
    name        VARCHAR(200)   NOT NULL CHECK (name LIKE '%Brsmv07%'),
    price       NUMERIC(10, 2) NOT NULL CHECK (price BETWEEN 180 AND 1450),
    stock       INTEGER        NOT NULL CHECK (stock >= 0),
    keyword_tag VARCHAR(100)   NOT NULL CHECK (keyword_tag LIKE '%Brsmv07%')
);

CREATE TABLE Sales (
    id        SERIAL PRIMARY KEY,
    item_id   INTEGER NOT NULL REFERENCES Items (id),
    staff_id  INTEGER NOT NULL REFERENCES Staff (id),
    quantity  INTEGER NOT NULL CHECK (quantity > 0),
    sale_date DATE    NOT NULL
);

CREATE INDEX idx_items_category ON Items (category_id);
CREATE INDEX idx_items_price ON Items (price);
CREATE INDEX idx_sales_item ON Sales (item_id);
CREATE INDEX idx_sales_staff ON Sales (staff_id);
CREATE INDEX idx_sales_date ON Sales (sale_date);

COMMENT ON SCHEMA brsmv07 IS 'ПМ.02, задание А, вариант 1 (Кондитерский цех), ключ студента Brsmv07';
COMMENT ON TABLE Categories IS 'Категории кондитерских изделий (Brsmv07)';
COMMENT ON TABLE Items IS 'Товары кондитерского цеха, ключ Brsmv07 встроен в name и keyword_tag';
COMMENT ON TABLE Staff IS 'Сотрудники цеха (Brsmv07)';
COMMENT ON TABLE Sales IS 'Продажи по товарам и сотрудникам (Brsmv07)';

-- =====================================================================
-- Выпускной проект DA11: Wildberries, бренд MENIKI
-- 01. Создание таблиц и загрузка данных (PostgreSQL)
--
-- CSV-файлы создаёт ноутбук Python/02_data_processing.ipynb в папке Processed_Data.
-- Запуск из корня проекта:
--     psql -d <имя_базы> -f SQL/01_create_tables.sql
-- В pgAdmin команды \copy не работают: создайте таблицы этим скриптом,
-- а CSV загрузите через Import/Export (Format: csv, Header: Yes, Encoding: UTF8).
-- =====================================================================

DROP SCHEMA IF EXISTS wb CASCADE;
CREATE SCHEMA wb;

-- Товары: воронка продаж по карточкам за 12.11.2025 – 12.11.2026 (суммы в сомах)
CREATE TABLE wb.products (
    revenue_rank          INTEGER,        -- место по выручке выкупов
    seller_sku            TEXT,           -- артикул продавца
    nm_id                 BIGINT PRIMARY KEY, -- артикул WB
    name                  TEXT,
    subject               TEXT,           -- предмет (Поло, Футболки…)
    product_line          TEXT,           -- линейка
    audience              TEXT,           -- Детская / Взрослая
    size_grid             TEXT,           -- размерная сетка
    abc_class             CHAR(1),
    card_rating           NUMERIC(4,1),
    review_rating         NUMERIC(3,1),
    wb_revenue_share_pct  NUMERIC(5,1),
    card_visits           INTEGER,        -- переходы в карточку
    add_to_cart           INTEGER,
    add_to_wishlist       INTEGER,
    ordered_qty           INTEGER,
    bought_qty            INTEGER,
    cancelled_qty         INTEGER,
    in_transit_qty        INTEGER,
    ordered_sum           NUMERIC(14,2),
    bought_sum            NUMERIC(14,2),  -- выручка выкупов
    cancelled_sum         NUMERIC(14,2),
    avg_price             NUMERIC(10,2),
    avg_buyer_price       NUMERIC(10,2),
    buyer_discount        NUMERIC(8,6),
    cr_cart               NUMERIC(8,6),
    cr_order              NUMERIC(8,6),
    cr_visit_order        NUMERIC(8,6),
    buyout_rate           NUMERIC(8,6),
    avg_orders_per_day    NUMERIC(8,2),
    club_ordered_qty      INTEGER,
    club_bought_qty       INTEGER,
    club_cancelled_qty    INTEGER,
    club_ordered_sum      NUMERIC(14,2),
    club_bought_sum       NUMERIC(14,2),
    club_cancelled_sum    NUMERIC(14,2),
    stock_wb              INTEGER,
    stock_own             INTEGER,
    stock_total           INTEGER,
    stock_value           NUMERIC(14,2),
    out_of_stock          TEXT,           -- 'Да' / 'Нет'
    delivery_hours        NUMERIC(6,1)
);

-- Продажи: артикул × размер × склад (суммы — в валюте отчёта WB, в шапке «руб.»)
CREATE TABLE wb.sales_sizes (
    nm_id              BIGINT REFERENCES wb.products (nm_id),
    seller_sku         TEXT,
    subject            TEXT,
    collection         TEXT,
    name               TEXT,
    barcode            TEXT,
    size               TEXT,
    size_grid          TEXT,
    size_order         NUMERIC(8,1),
    warehouse          TEXT,
    warehouse_type     TEXT,           -- Склад WB / Свой склад / Прочие
    warehouse_country  TEXT,
    ordered_qty        INTEGER,
    bought_qty         INTEGER,
    stock_qty          INTEGER,
    ordered_sum_net    NUMERIC(14,2),
    payout_sum         NUMERIC(14,2)
);

-- Реклама: кампании за 13.10 – 12.11.2026 (суммы в сомах)
CREATE TABLE wb.ads (
    campaign_id     BIGINT PRIMARY KEY,
    campaign_name   TEXT,
    bid_type        TEXT,              -- Ручная / Единая
    placement       TEXT,              -- Поиск / Полки (каталог) / …
    product_line    TEXT,
    color           TEXT,
    status          TEXT,
    start_at        TIMESTAMP,
    end_at          TIMESTAMP,
    duration_hours  NUMERIC(8,2),
    frequency       NUMERIC(5,2),
    impressions     INTEGER,
    clicks          INTEGER,
    carts           INTEGER,
    orders          INTEGER,
    spend           NUMERIC(12,2),
    ctr             NUMERIC(10,6),
    cpc             NUMERIC(10,2),
    cpm             NUMERIC(10,2),
    cr              NUMERIC(10,6),
    cpo             NUMERIC(10,2),
    est_avg_price   NUMERIC(10,2),
    est_order_sum   NUMERIC(14,2),
    est_drr         NUMERIC(10,6)
);

\copy wb.products    FROM 'Processed_Data/products.csv'    WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy wb.sales_sizes FROM 'Processed_Data/sales_sizes.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy wb.ads         FROM 'Processed_Data/ads.csv'         WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

-- Проверка загрузки: должно быть 31, 437 и 37 строк
SELECT 'products' AS table_name, COUNT(*) AS rows FROM wb.products
UNION ALL SELECT 'sales_sizes', COUNT(*) FROM wb.sales_sizes
UNION ALL SELECT 'ads', COUNT(*) FROM wb.ads;

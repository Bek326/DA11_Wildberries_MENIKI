-- =====================================================================
-- Выпускной проект DA11: Wildberries, бренд MENIKI
-- 02. Аналитические запросы (PostgreSQL)
-- Запуск после 01_create_tables.sql:  psql -d <имя_базы> -f SQL/02_analysis_queries.sql
-- Процент выкупа считаем как WB: выкуплено / (выкуплено + отменено)
-- =====================================================================


-- 1. Общая воронка за год
SELECT
    SUM(card_visits)                                                        AS visits,
    SUM(add_to_cart)                                                        AS carts,
    SUM(ordered_qty)                                                        AS orders,
    SUM(bought_qty)                                                         AS bought,
    SUM(cancelled_qty)                                                      AS cancelled,
    ROUND(100.0 * SUM(add_to_cart) / SUM(card_visits), 1)                   AS cr_cart_pct,
    ROUND(100.0 * SUM(ordered_qty) / SUM(add_to_cart), 1)                   AS cr_order_pct,
    ROUND(100.0 * SUM(bought_qty) / (SUM(bought_qty) + SUM(cancelled_qty)), 1) AS buyout_pct,
    SUM(bought_sum)                                                         AS revenue_som,
    SUM(cancelled_sum)                                                      AS cancelled_som
FROM wb.products;


-- 2. Линейки: доли трафика, заказов и выручки (оконные функции)
SELECT
    product_line,
    COUNT(*)                                                                     AS skus,
    ROUND(100.0 * SUM(card_visits) / SUM(SUM(card_visits)) OVER (), 1)           AS visits_share_pct,
    ROUND(100.0 * SUM(ordered_qty) / SUM(SUM(ordered_qty)) OVER (), 1)           AS orders_share_pct,
    ROUND(100.0 * SUM(bought_sum)  / SUM(SUM(bought_sum))  OVER (), 1)           AS revenue_share_pct,
    ROUND(100.0 * SUM(add_to_cart) / SUM(card_visits), 1)                        AS cr_cart_pct,
    ROUND(100.0 * SUM(bought_qty) / (SUM(bought_qty) + SUM(cancelled_qty)), 1)   AS buyout_pct,
    ROUND(SUM(ordered_sum) / SUM(ordered_qty))                                   AS avg_price_som
FROM wb.products
GROUP BY product_line
ORDER BY revenue_share_pct DESC;


-- 3. ABC-анализ: накопленная доля выручки
SELECT
    revenue_rank,
    seller_sku,
    product_line,
    bought_sum,
    ROUND(100.0 * SUM(bought_sum) OVER (ORDER BY bought_sum DESC)
                / SUM(bought_sum) OVER (), 1)                                    AS cumulative_share_pct,
    abc_class
FROM wb.products
ORDER BY revenue_rank;


-- 4. Аномалия: спортивные костюмы против среднего по магазину
WITH shop AS (
    SELECT SUM(add_to_cart)::NUMERIC / SUM(card_visits) AS cr_cart,
           SUM(ordered_qty)::NUMERIC / SUM(card_visits) AS cr_visit_order
    FROM wb.products
)
SELECT
    p.seller_sku,
    p.card_visits,
    ROUND(100 * p.cr_cart, 1)                       AS cr_cart_pct,
    ROUND(100 * s.cr_cart, 1)                       AS shop_cr_cart_pct,
    ROUND(p.cr_cart / s.cr_cart, 2)                 AS vs_shop_ratio,
    ROUND(100 * p.buyout_rate, 1)                   AS buyout_pct,
    p.avg_price
FROM wb.products p
CROSS JOIN shop s
WHERE p.product_line = 'Спортивные костюмы'
ORDER BY p.card_visits DESC;


-- 5. Гипотеза H1: выкуп взрослого и детского поло
SELECT
    audience,
    SUM(bought_qty)                                                              AS bought,
    SUM(cancelled_qty)                                                           AS cancelled,
    ROUND(100.0 * SUM(bought_qty) / (SUM(bought_qty) + SUM(cancelled_qty)), 1)   AS buyout_pct
FROM wb.products
WHERE subject = 'Поло'
GROUP BY audience;


-- 6. Товары, которых нет в наличии, и их выкуп
SELECT
    out_of_stock,
    COUNT(*)                                                                     AS skus,
    ROUND(100.0 * SUM(bought_qty) / (SUM(bought_qty) + SUM(cancelled_qty)), 1)   AS buyout_pct,
    SUM(avg_orders_per_day)                                                      AS orders_per_day,
    STRING_AGG(seller_sku, ', ' ORDER BY seller_sku)                             AS skus_list
FROM wb.products
GROUP BY out_of_stock;


-- 7. Где лежат остатки и откуда идут заказы
SELECT
    'Остатки (снимок на 12.11.2026)'                             AS metric,
    ROUND(100.0 * SUM(stock_wb)  / SUM(stock_total), 1)          AS wb_warehouse_pct,
    ROUND(100.0 * SUM(stock_own) / SUM(stock_total), 1)          AS own_warehouse_pct
FROM wb.products
UNION ALL
SELECT
    'Заказы за год',
    ROUND(100.0 * SUM(ordered_qty) FILTER (WHERE warehouse_type = 'Склад WB')   / SUM(ordered_qty), 1),
    ROUND(100.0 * SUM(ordered_qty) FILTER (WHERE warehouse_type = 'Свой склад') / SUM(ordered_qty), 1)
FROM wb.sales_sizes;


-- 8. Размеры школьного поло: спрос, выкуп, остаток
SELECT
    size,
    SUM(ordered_qty)                                                             AS ordered,
    ROUND(100.0 * SUM(ordered_qty) / SUM(SUM(ordered_qty)) OVER (), 1)           AS orders_share_pct,
    ROUND(100.0 * SUM(bought_qty) / SUM(ordered_qty), 1)                         AS bought_of_ordered_pct,
    SUM(stock_qty)                                                               AS stock
FROM wb.sales_sizes
WHERE size_grid = 'Возраст'
GROUP BY size, size_order
ORDER BY size_order;


-- 9. Выкуп по размерам взрослого поло (JOIN продаж и товаров)
SELECT
    s.size,
    SUM(s.ordered_qty)                                                           AS ordered,
    ROUND(100.0 * SUM(s.bought_qty) / SUM(s.ordered_qty), 1)                     AS bought_of_ordered_pct
FROM wb.sales_sizes s
JOIN wb.products p ON p.nm_id = s.nm_id
WHERE p.product_line = 'Поло хлопок (взрослое)'
GROUP BY s.size, s.size_order
ORDER BY s.size_order;


-- 10. Реклама: итог и сравнение типов ставки
SELECT
    COALESCE(bid_type, 'ИТОГО')                                    AS bid_type,
    COUNT(*)                                                       AS campaigns,
    SUM(spend)                                                     AS spend_som,
    SUM(orders)                                                    AS orders,
    ROUND(100.0 * SUM(clicks) / SUM(impressions), 2)               AS ctr_pct,
    ROUND(100.0 * SUM(orders) / SUM(clicks), 2)                    AS cr_pct,
    ROUND(SUM(spend) / SUM(orders))                                AS cpo_som,
    ROUND(100.0 * SUM(spend) / SUM(est_order_sum), 1)              AS est_drr_pct
FROM wb.ads
GROUP BY ROLLUP (bid_type)
ORDER BY cpo_som;


-- 11. Реклама по цвету товара
SELECT
    color,
    COUNT(*)                                                       AS campaigns,
    SUM(spend)                                                     AS spend_som,
    SUM(orders)                                                    AS orders,
    ROUND(SUM(spend) / SUM(clicks), 1)                             AS cpc_som,
    ROUND(100.0 * SUM(clicks) / SUM(impressions), 2)               AS ctr_pct,
    ROUND(SUM(spend) / SUM(orders))                                AS cpo_som
FROM wb.ads
GROUP BY color
ORDER BY cpo_som DESC;


-- 12. Неэффективные кампании: CPO выше 500 сом
SELECT
    campaign_name,
    bid_type,
    spend,
    orders,
    cpo,
    est_avg_price,
    ROUND(100 * est_drr, 1)                                        AS est_drr_pct,
    RANK() OVER (ORDER BY cpo DESC)                                AS worst_rank
FROM wb.ads
WHERE cpo > 500
ORDER BY cpo DESC;

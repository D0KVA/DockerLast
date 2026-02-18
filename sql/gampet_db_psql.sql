CREATE OR REPLACE FUNCTION tr_product_after_insert()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO "ProductChangesLog" ("ProductID", change_type, changed_at)
    VALUES (NEW.id_product, 'INSERT', NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION tr_product_after_update()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO "ProductChangesLog" ("ProductID", change_type, changed_at)
    VALUES (NEW.id_product, 'UPDATE', NOW());
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION tr_product_after_delete()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO "ProductChangesLog" ("ProductID", change_type, changed_at)
    VALUES (NULL, 'DELETE', NOW());
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS product_after_insert ON "Products";
CREATE TRIGGER product_after_insert
    AFTER INSERT ON "Products"
    FOR EACH ROW EXECUTE PROCEDURE tr_product_after_insert();

DROP TRIGGER IF EXISTS product_after_update ON "Products";
CREATE TRIGGER product_after_update
    AFTER UPDATE ON "Products"
    FOR EACH ROW EXECUTE PROCEDURE tr_product_after_update();

DROP TRIGGER IF EXISTS product_after_delete ON "Products";
CREATE TRIGGER product_after_delete
    AFTER DELETE ON "Products"
    FOR EACH ROW EXECUTE PROCEDURE tr_product_after_delete();

-- ============================================================================
-- ЗАЩИТА INSERT: журнал аудита для всех таблиц
-- ============================================================================

CREATE TABLE IF NOT EXISTS "AuditInsertLog" (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    record_id INTEGER,
    changed_at TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION tr_audit_insert()
RETURNS TRIGGER AS $$
DECLARE rec_id INTEGER := NULL;
BEGIN
    CASE TG_TABLE_NAME
        WHEN 'Users' THEN rec_id := NEW.id_user;
        WHEN 'Orders' THEN rec_id := NEW.id_order;
        WHEN 'OrderItems' THEN rec_id := NEW.id_order_item;
        WHEN 'Games' THEN rec_id := NEW.id_game;
        WHEN 'Products' THEN rec_id := NEW.id_product;
        WHEN 'Publishers' THEN rec_id := NEW.id_publisher;
        WHEN 'Genres' THEN rec_id := NEW.id_genre;
        WHEN 'Platforms' THEN rec_id := NEW.id_platform;
        WHEN 'Roles' THEN rec_id := NEW.id_role;
        WHEN 'PaymentMethods' THEN rec_id := NEW.id_payment_method;
        WHEN 'Statuses' THEN rec_id := NEW.id_status;
        WHEN 'UniqueNumbers' THEN rec_id := NEW.id_unique_number;
        WHEN 'Manufacture' THEN rec_id := NEW.id_manufacture;
        WHEN 'GameGenres' THEN rec_id := NEW.id_game_genre;
        ELSE rec_id := NULL;
    END CASE;
    INSERT INTO "AuditInsertLog" (table_name, record_id, changed_at)
    VALUES (TG_TABLE_NAME, rec_id, NOW());
    RETURN NEW;
EXCEPTION WHEN OTHERS THEN RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS audit_insert_users ON "Users";
CREATE TRIGGER audit_insert_users AFTER INSERT ON "Users" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_orders ON "Orders";
CREATE TRIGGER audit_insert_orders AFTER INSERT ON "Orders" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_orderitems ON "OrderItems";
CREATE TRIGGER audit_insert_orderitems AFTER INSERT ON "OrderItems" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_games ON "Games";
CREATE TRIGGER audit_insert_games AFTER INSERT ON "Games" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_products ON "Products";
CREATE TRIGGER audit_insert_products AFTER INSERT ON "Products" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_publishers ON "Publishers";
CREATE TRIGGER audit_insert_publishers AFTER INSERT ON "Publishers" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_genres ON "Genres";
CREATE TRIGGER audit_insert_genres AFTER INSERT ON "Genres" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_platforms ON "Platforms";
CREATE TRIGGER audit_insert_platforms AFTER INSERT ON "Platforms" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_roles ON "Roles";
CREATE TRIGGER audit_insert_roles AFTER INSERT ON "Roles" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_paymentmethods ON "PaymentMethods";
CREATE TRIGGER audit_insert_paymentmethods AFTER INSERT ON "PaymentMethods" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_statuses ON "Statuses";
CREATE TRIGGER audit_insert_statuses AFTER INSERT ON "Statuses" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_uniquenumbers ON "UniqueNumbers";
CREATE TRIGGER audit_insert_uniquenumbers AFTER INSERT ON "UniqueNumbers" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_manufacture ON "Manufacture";
CREATE TRIGGER audit_insert_manufacture AFTER INSERT ON "Manufacture" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();
DROP TRIGGER IF EXISTS audit_insert_gamegenres ON "GameGenres";
CREATE TRIGGER audit_insert_gamegenres AFTER INSERT ON "GameGenres" FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- ============================================================================
-- ЧАСТЬ 2. ПРЕДСТАВЛЕНИЯ (VIEWS)
-- ============================================================================

CREATE OR REPLACE VIEW v_products_full AS
SELECT 
    p.id_product,
    g.name_game,
    g.description_game,
    g.create_date as game_release_date,
    pub.name_publisher,
    pub.country_publisher,
    pl.name_platform,
    m.name_manufacture as platform_manufacturer,
    p.edition_product,
    p.price_product,
    p.count_product,
    CASE 
        WHEN p.count_product = 0 THEN 'Нет в наличии'
        WHEN p.count_product < 10 THEN 'Мало'
        ELSE 'В наличии'
    END as stock_status,
    STRING_AGG(DISTINCT gen.name_genre, ', ') as genres
FROM "Products" p
JOIN "Games" g ON p."Game_ID" = g.id_game
JOIN "Publishers" pub ON g."Publisher_ID" = pub.id_publisher
JOIN "Platforms" pl ON p."Platform_ID" = pl.id_platform
JOIN "Manufacture" m ON pl."Manufacture_ID" = m.id_manufacture
LEFT JOIN "GameGenres" gg ON g.id_game = gg."Game_ID"
LEFT JOIN "Genres" gen ON gg."Genre_ID" = gen.id_genre
GROUP BY 
    p.id_product, g.name_game, g.description_game, g.create_date,
    pub.name_publisher, pub.country_publisher, pl.name_platform,
    m.name_manufacture, p.edition_product, p.price_product, p.count_product;

CREATE OR REPLACE VIEW v_orders_statistics AS
SELECT 
    o.id_order,
    o.order_date,
    u.first_name_user || ' ' || u.last_name_user as customer_name,
    u.email_user,
    r.name_role as customer_role,
    pm.name_payment_method,
    s.name_status,
    un.name_unique_number as order_number,
    COUNT(oi.id_order_item) as items_count,
    SUM(oi.quantity_order_item) as total_quantity,
    SUM(oi.price_order_item) as total_amount
FROM "Orders" o
JOIN "Users" u ON o."User_ID" = u.id_user
LEFT JOIN "Roles" r ON u."Role_ID" = r.id_role
JOIN "PaymentMethods" pm ON o."PaymentMethod_ID" = pm.id_payment_method
JOIN "Statuses" s ON o."Status_ID" = s.id_status
JOIN "UniqueNumbers" un ON o."UniqueNumber_ID" = un.id_unique_number
LEFT JOIN "OrderItems" oi ON o.id_order = oi."Order_ID"
GROUP BY 
    o.id_order, o.order_date, u.first_name_user, u.last_name_user,
    u.email_user, r.name_role, pm.name_payment_method, s.name_status,
    un.name_unique_number;

CREATE OR REPLACE VIEW v_product_sales_analytics AS
SELECT 
    p.id_product,
    g.name_game,
    pl.name_platform,
    p.edition_product,
    p.price_product,
    p.count_product as current_stock,
    COALESCE(sales.total_sold, 0) as total_sold,
    COALESCE(sales.total_revenue, 0) as total_revenue,
    COALESCE(sales.orders_count, 0) as orders_count,
    CASE 
        WHEN COALESCE(sales.total_sold, 0) = 0 THEN 0
        ELSE ROUND(COALESCE(sales.total_revenue, 0) / COALESCE(sales.total_sold, 0), 2)
    END as avg_price_per_unit
FROM "Products" p
JOIN "Games" g ON p."Game_ID" = g.id_game
JOIN "Platforms" pl ON p."Platform_ID" = pl.id_platform
LEFT JOIN (
    SELECT 
        oi."Product_ID",
        SUM(oi.quantity_order_item) as total_sold,
        SUM(oi.price_order_item) as total_revenue,
        COUNT(DISTINCT oi."Order_ID") as orders_count
    FROM "OrderItems" oi
    GROUP BY oi."Product_ID"
) sales ON p.id_product = sales."Product_ID"
ORDER BY total_revenue DESC;

CREATE OR REPLACE VIEW v_user_activity AS
SELECT 
    u.id_user,
    u.first_name_user || ' ' || u.last_name_user as full_name,
    u.email_user,
    u.phone_user,
    r.name_role,
    COUNT(DISTINCT o.id_order) as total_orders,
    COALESCE(SUM(order_totals.total), 0) as total_spent,
    MAX(o.order_date) as last_order_date,
    CASE 
        WHEN COUNT(DISTINCT o.id_order) = 0 THEN 'Нет заказов'
        WHEN COUNT(DISTINCT o.id_order) < 5 THEN 'Новый клиент'
        WHEN COUNT(DISTINCT o.id_order) < 10 THEN 'Постоянный клиент'
        ELSE 'VIP клиент'
    END as customer_category
FROM "Users" u
LEFT JOIN "Roles" r ON u."Role_ID" = r.id_role
LEFT JOIN "Orders" o ON u.id_user = o."User_ID"
LEFT JOIN (
    SELECT "Order_ID", SUM(price_order_item) as total
    FROM "OrderItems"
    GROUP BY "Order_ID"
) order_totals ON o.id_order = order_totals."Order_ID"
GROUP BY u.id_user, u.first_name_user, u.last_name_user, 
         u.email_user, u.phone_user, r.name_role;

CREATE OR REPLACE VIEW v_low_stock_products AS
SELECT 
    p.id_product,
    g.name_game,
    pl.name_platform,
    p.edition_product,
    p.count_product,
    p.price_product,
    COALESCE(recent_sales.sold_last_30_days, 0) as sold_last_30_days,
    CASE 
        WHEN p.count_product = 0 THEN 'КРИТИЧНО'
        WHEN p.count_product < 5 THEN 'СРОЧНО'
        WHEN p.count_product < 10 THEN 'ВНИМАНИЕ'
        ELSE 'НОРМА'
    END as urgency_level
FROM "Products" p
JOIN "Games" g ON p."Game_ID" = g.id_game
JOIN "Platforms" pl ON p."Platform_ID" = pl.id_platform
LEFT JOIN (
    SELECT 
        oi."Product_ID",
        SUM(oi.quantity_order_item) as sold_last_30_days
    FROM "OrderItems" oi
    JOIN "Orders" o ON oi."Order_ID" = o.id_order
    WHERE o.order_date >= CURRENT_DATE - INTERVAL '30 days'
    GROUP BY oi."Product_ID"
) recent_sales ON p.id_product = recent_sales."Product_ID"
WHERE p.count_product < 10
ORDER BY p.count_product ASC, recent_sales.sold_last_30_days DESC;

-- ============================================================================
-- ЧАСТЬ 3. ХРАНИМЫЕ ПРОЦЕДУРЫ И ФУНКЦИИ
-- ============================================================================

CREATE OR REPLACE FUNCTION create_order_with_items(
    p_user_id INTEGER,
    p_payment_method_id INTEGER,
    p_items JSONB
) RETURNS INTEGER AS $$
DECLARE
    v_order_id INTEGER;
    v_unique_number_id INTEGER;
    v_item JSONB;
    v_product_id INTEGER;
    v_quantity INTEGER;
    v_price DECIMAL(10,2);
    v_available_count INTEGER;
BEGIN
    INSERT INTO "UniqueNumbers" (name_unique_number)
    VALUES ((SELECT COALESCE(MAX(name_unique_number), 0) + 1 FROM "UniqueNumbers"))
    RETURNING id_unique_number INTO v_unique_number_id;
    
    INSERT INTO "Orders" ("User_ID", order_date, "PaymentMethod_ID", "Status_ID", "UniqueNumber_ID")
    VALUES (p_user_id, CURRENT_DATE, p_payment_method_id, 1, v_unique_number_id)
    RETURNING id_order INTO v_order_id;
    
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_product_id := (v_item->>'product_id')::INTEGER;
        v_quantity := (v_item->>'quantity')::INTEGER;
        
        SELECT count_product, price_product INTO v_available_count, v_price
        FROM "Products" WHERE id_product = v_product_id;
        
        IF v_available_count < v_quantity THEN
            RAISE EXCEPTION 'Недостаточно товара на складе. ID: %, Доступно: %, Запрошено: %', 
                v_product_id, v_available_count, v_quantity;
        END IF;
        
        INSERT INTO "OrderItems" ("Order_ID", "Product_ID", quantity_order_item, price_order_item)
        VALUES (v_order_id, v_product_id, v_quantity, v_price * v_quantity);
        
        UPDATE "Products" SET count_product = count_product - v_quantity
        WHERE id_product = v_product_id;
    END LOOP;
    
    RETURN v_order_id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION calculate_sales_statistics(p_start_date DATE, p_end_date DATE)
RETURNS TABLE (total_orders INTEGER, total_revenue DECIMAL(10,2), avg_order_value DECIMAL(10,2), total_items_sold INTEGER) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(DISTINCT o.id_order)::INTEGER,
        COALESCE(SUM(oi.price_order_item), 0)::DECIMAL(10,2),
        COALESCE(AVG(order_totals.total), 0)::DECIMAL(10,2),
        COALESCE(SUM(oi.quantity_order_item), 0)::INTEGER
    FROM "Orders" o
    LEFT JOIN "OrderItems" oi ON o.id_order = oi."Order_ID"
    LEFT JOIN (SELECT "Order_ID", SUM(price_order_item) as total FROM "OrderItems" GROUP BY "Order_ID") order_totals ON o.id_order = order_totals."Order_ID"
    WHERE o.order_date BETWEEN p_start_date AND p_end_date;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION update_product_stock(p_product_id INTEGER, p_quantity_change INTEGER, p_operation VARCHAR(10))
RETURNS VOID AS $$
DECLARE v_current_stock INTEGER;
BEGIN
    SELECT count_product INTO v_current_stock FROM "Products" WHERE id_product = p_product_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Товар с ID % не найден', p_product_id; END IF;
    
    IF p_operation = 'ADD' THEN
        UPDATE "Products" SET count_product = count_product + p_quantity_change WHERE id_product = p_product_id;
    ELSIF p_operation = 'REMOVE' THEN
        IF v_current_stock < p_quantity_change THEN
            RAISE EXCEPTION 'Недостаточно товара для списания. Доступно: %, Запрошено: %', v_current_stock, p_quantity_change;
        END IF;
        UPDATE "Products" SET count_product = count_product - p_quantity_change WHERE id_product = p_product_id;
    ELSE
        RAISE EXCEPTION 'Неверная операция: %. Используйте ADD или REMOVE', p_operation;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_top_products(p_start_date DATE, p_end_date DATE, p_limit INTEGER DEFAULT 10)
RETURNS TABLE (product_id INTEGER, product_name VARCHAR, platform_name VARCHAR, total_sold INTEGER, total_revenue DECIMAL(10,2)) AS $$
BEGIN
    RETURN QUERY
    SELECT p.id_product, g.name_game, pl.name_platform,
           SUM(oi.quantity_order_item)::INTEGER, SUM(oi.price_order_item)::DECIMAL(10,2)
    FROM "Products" p
    JOIN "Games" g ON p."Game_ID" = g.id_game
    JOIN "Platforms" pl ON p."Platform_ID" = pl.id_platform
    JOIN "OrderItems" oi ON p.id_product = oi."Product_ID"
    JOIN "Orders" o ON oi."Order_ID" = o.id_order
    WHERE o.order_date BETWEEN p_start_date AND p_end_date
    GROUP BY p.id_product, g.name_game, pl.name_platform
    ORDER BY SUM(oi.quantity_order_item) DESC LIMIT p_limit;
END;
$$ LANGUAGE plpgsql;

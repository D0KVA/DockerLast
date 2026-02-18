-- ============================================================================
-- ТРИГГЕРЫ ЗАЩИТЫ INSERT ДЛЯ GaMPT Shop
-- ============================================================================
-- Логирование операций INSERT в общую таблицу аудита для контроля изменений БД
-- Выполнять ПОСЛЕ миграций Django (таблицы должны существовать)
-- ============================================================================

-- Таблица для логов INSERT по всем таблицам
CREATE TABLE IF NOT EXISTS "AuditInsertLog" (
    id SERIAL PRIMARY KEY,
    table_name VARCHAR(50) NOT NULL,
    record_id INTEGER,
    changed_at TIMESTAMP DEFAULT NOW()
);

COMMENT ON TABLE "AuditInsertLog" IS 'Журнал операций INSERT для аудита и защиты БД';

-- Универсальная функция: логирует INSERT с учётом имени таблицы и ID записи
CREATE OR REPLACE FUNCTION tr_audit_insert()
RETURNS TRIGGER AS $$
DECLARE
    rec_id INTEGER := NULL;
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
EXCEPTION
    WHEN OTHERS THEN
        RETURN NEW;  -- Не блокировать INSERT при ошибке лога
END;
$$ LANGUAGE plpgsql;


-- ============================================================================
-- ТРИГГЕРЫ INSERT ДЛЯ КАЖДОЙ ТАБЛИЦЫ
-- ============================================================================

-- Users
DROP TRIGGER IF EXISTS audit_insert_users ON "Users";
CREATE TRIGGER audit_insert_users
    AFTER INSERT ON "Users"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Orders
DROP TRIGGER IF EXISTS audit_insert_orders ON "Orders";
CREATE TRIGGER audit_insert_orders
    AFTER INSERT ON "Orders"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- OrderItems
DROP TRIGGER IF EXISTS audit_insert_orderitems ON "OrderItems";
CREATE TRIGGER audit_insert_orderitems
    AFTER INSERT ON "OrderItems"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Games
DROP TRIGGER IF EXISTS audit_insert_games ON "Games";
CREATE TRIGGER audit_insert_games
    AFTER INSERT ON "Games"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Products
DROP TRIGGER IF EXISTS audit_insert_products ON "Products";
CREATE TRIGGER audit_insert_products
    AFTER INSERT ON "Products"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Publishers
DROP TRIGGER IF EXISTS audit_insert_publishers ON "Publishers";
CREATE TRIGGER audit_insert_publishers
    AFTER INSERT ON "Publishers"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Genres
DROP TRIGGER IF EXISTS audit_insert_genres ON "Genres";
CREATE TRIGGER audit_insert_genres
    AFTER INSERT ON "Genres"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Platforms
DROP TRIGGER IF EXISTS audit_insert_platforms ON "Platforms";
CREATE TRIGGER audit_insert_platforms
    AFTER INSERT ON "Platforms"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Roles
DROP TRIGGER IF EXISTS audit_insert_roles ON "Roles";
CREATE TRIGGER audit_insert_roles
    AFTER INSERT ON "Roles"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- PaymentMethods
DROP TRIGGER IF EXISTS audit_insert_paymentmethods ON "PaymentMethods";
CREATE TRIGGER audit_insert_paymentmethods
    AFTER INSERT ON "PaymentMethods"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Statuses
DROP TRIGGER IF EXISTS audit_insert_statuses ON "Statuses";
CREATE TRIGGER audit_insert_statuses
    AFTER INSERT ON "Statuses"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- UniqueNumbers
DROP TRIGGER IF EXISTS audit_insert_uniquenumbers ON "UniqueNumbers";
CREATE TRIGGER audit_insert_uniquenumbers
    AFTER INSERT ON "UniqueNumbers"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- Manufacture
DROP TRIGGER IF EXISTS audit_insert_manufacture ON "Manufacture";
CREATE TRIGGER audit_insert_manufacture
    AFTER INSERT ON "Manufacture"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

-- GameGenres
DROP TRIGGER IF EXISTS audit_insert_gamegenres ON "GameGenres";
CREATE TRIGGER audit_insert_gamegenres
    AFTER INSERT ON "GameGenres"
    FOR EACH ROW EXECUTE PROCEDURE tr_audit_insert();

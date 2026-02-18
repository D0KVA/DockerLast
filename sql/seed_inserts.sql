-- ============================================================================
-- ТЕСТОВЫЕ ДАННЫЕ ДЛЯ GaMPT Shop
-- ============================================================================
-- Выполнять ПОСЛЕ миграций и gampet_db_psql.sql
-- ВАЖНО: при повторном запуске сначала очистите таблицы (OrderItems → Orders → ... → Roles)
-- ============================================================================

-- 1. Роли
INSERT INTO "Roles" (name_role)
VALUES 
    ('админ'),
    ('директор'),
    ('поставщик'),
    ('покупатель');

-- 2. Способы оплаты
INSERT INTO "PaymentMethods" (name_payment_method)
VALUES 
    ('Банковская карта'),
    ('Наличные'),
    ('СБП');

-- 3. Статусы заказов
INSERT INTO "Statuses" (name_status)
VALUES 
    ('В обработке'),
    ('Выполнен'),
    ('Отменён');

-- 4. Производители платформ
INSERT INTO "Manufacture" (name_manufacture)
VALUES 
    ('Sony'),
    ('Microsoft'),
    ('PC'),
    ('Nintendo');

-- 5. Издатели
INSERT INTO "Publishers" (name_publisher, country_publisher)
VALUES 
    ('CD Projekt', 'Польша'),
    ('Electronic Arts', 'США'),
    ('Valve', 'США'),
    ('Rockstar Games', 'США');

-- 6. Пользователи (пароль 123456, SHA-256 хеш)
INSERT INTO "Users" (first_name_user, last_name_user, middle_name_user, email_user, phone_user, password_user, "Role_ID")
VALUES 
    ('Админ', 'Админов', NULL, 'admin@gampt.ru', '79001111111', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 1),
    ('Директор', 'Директоров', 'Иванович', 'director@gampt.ru', '79002222222', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 2),
    ('Поставщик', 'Поставщиков', NULL, 'supplier@gampt.ru', '79003333333', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 3),
    ('Иван', 'Покупателей', 'Петрович', 'customer@gampt.ru', '79004444444', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 4),
    ('Мария', 'Тестова', 'Сергеевна', 'user2@gampt.ru', '79005555555', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', 4);

-- 7. Жанры
INSERT INTO "Genres" (name_genre, description_genre)
VALUES 
    ('RPG', 'Ролевые игры'),
    ('Экшен', 'Экшен-приключения'),
    ('Стратегия', 'Стратегии'),
    ('Гонки', 'Гонки'),
    ('Шутер', 'Шутеры от первого лица');

-- 8. Платформы
INSERT INTO "Platforms" (name_platform, "Manufacture_ID")
VALUES 
    ('PlayStation 5', 1),
    ('Xbox Series X', 2),
    ('PC', 3),
    ('Nintendo Switch', 4);

-- 9. Игры
INSERT INTO "Games" (name_game, create_date, "Publisher_ID", description_game)
VALUES 
    ('The Witcher 3', '2015-05-19', 1, 'Ролевая игра от CD Projekt Red'),
    ('Cyberpunk 2077', '2020-12-10', 1, 'Киберпанк RPG в открытом мире'),
    ('FIFA 24', '2023-09-29', 2, 'Футбольный симулятор'),
    ('Half-Life 2', '2004-11-16', 3, 'Культовый шутер от Valve'),
    ('GTA V', '2013-09-17', 4, 'Экшен-приключение в открытом мире');

-- 10. Игры-Жанры (связь многие-ко-многим)
INSERT INTO "GameGenres" ("Game_ID", "Genre_ID")
VALUES 
    (1, 1),
    (2, 1),
    (2, 2),
    (3, 3),
    (4, 5),
    (5, 2);

-- 11. Товары (игра + платформа + цена + количество)
INSERT INTO "Products" ("Game_ID", "Platform_ID", edition_product, price_product, count_product, image_url)
VALUES 
    (1, 3, 'GOTY', 599.99, 50, NULL),
    (1, 1, 'Стандарт', 2999.00, 30, NULL),
    (2, 3, 'Deluxe', 2499.00, 45, NULL),
    (2, 1, 'Стандарт', 3499.00, 20, NULL),
    (3, 1, 'Стандарт', 4999.00, 15, NULL),
    (4, 3, 'Стандарт', 299.00, 100, NULL),
    (5, 3, 'Premium', 1999.00, 40, NULL),
    (5, 1, 'Стандарт', 2499.00, 25, NULL);

-- 12. Уникальные номера заказов
INSERT INTO "UniqueNumbers" (name_unique_number)
VALUES 
    (1001),
    (1002),
    (1003);

-- 13. Заказы
INSERT INTO "Orders" ("User_ID", order_date, "PaymentMethod_ID", "Status_ID", "UniqueNumber_ID")
VALUES 
    (4, '2025-01-15', 1, 2, 1),
    (4, '2025-02-01', 2, 1, 2),
    (5, '2025-02-10', 1, 2, 3);

-- 14. Позиции заказов
INSERT INTO "OrderItems" ("Order_ID", "Product_ID", quantity_order_item, price_order_item)
VALUES 
    (1, 1, 2, 1199.98),
    (1, 6, 1, 299.00),
    (2, 3, 1, 2499.00),
    (3, 7, 2, 3998.00),
    (3, 2, 1, 2999.00);

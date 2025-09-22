-- Очистка всех таблиц и сброс идентификаторов
TRUNCATE TABLE voucher_accommodation RESTART IDENTITY CASCADE;
TRUNCATE TABLE route_guide RESTART IDENTITY CASCADE;
TRUNCATE TABLE voucher RESTART IDENTITY CASCADE;
TRUNCATE TABLE tourist_route RESTART IDENTITY CASCADE;
TRUNCATE TABLE guide RESTART IDENTITY CASCADE;
TRUNCATE TABLE client RESTART IDENTITY CASCADE;
TRUNCATE TABLE accommodation RESTART IDENTITY CASCADE;

-- 3.1 INSERT
-- a. Без указания списка полей
INSERT INTO accommodation VALUES 
(DEFAULT, 'Горный Отель', 'ул. Альпийская, 15', 50, '+79181234567', 4.5),
(DEFAULT, 'Морской Бриз', 'наб. Приморская, 22', 30, '+79187654321', 4.8);

INSERT INTO client VALUES
(DEFAULT, 'Иван', 'Петров', 'ivan@mail.com', '+79161112233', '1234567890'),
(DEFAULT, 'Анна', 'Сидорова', 'anna@mail.com', '+79162223344', '0987654321');

-- b. С указанием списка полей
INSERT INTO guide (first_name, last_name, phone, email) 
VALUES 
('Ольга', 'Иванова', '+79163334455', 'olga@mail.com'),
('Дмитрий', 'Смирнов', '+79164445566', 'dmitry@mail.com');

INSERT INTO tourist_route (route_name, description, duration_days, max_group_size)
VALUES
('Альпийское приключение', 'Тур по швейцарским Альпам', 7, 15),
('Морской круиз', 'Путешествие по Средиземному морю', 10, 20);

-- c. С чтением значения из другой таблицы
INSERT INTO voucher (route_id, client_id, start_date, end_date)
SELECT 
    (SELECT route_id FROM tourist_route WHERE route_name = 'Альпийское приключение'),
    client_id,
    '2024-06-01',
    '2024-06-08'
FROM client WHERE last_name = 'Петров';

-- 3.2 DELETE
-- a. Всех записей (уже выполнено TRUNCATE выше)
-- b. По условию
DELETE FROM guide WHERE email = 'olga@mail.com';

-- 3.3 UPDATE
-- a. Всех записей
UPDATE accommodation SET rating = rating + 0.1;
-- b. По условию (один атрибут)
UPDATE client SET phone = '+79160000000' WHERE email = 'ivan@mail.com';
-- c. По условию (несколько атрибутов)
UPDATE tourist_route 
SET duration_days = duration_days + 1, max_group_size = max_group_size + 5 
WHERE route_name LIKE '%Альпийское%';

-- 3.4 SELECT
-- a. С набором атрибутов
SELECT first_name, last_name, email FROM client;
-- b. Со всеми атрибутами
SELECT * FROM guide;
-- c. С условием
SELECT * FROM tourist_route WHERE duration_days > 7;

-- 3.5 SELECT ORDER BY + LIMIT
-- a. ASC + LIMIT
SELECT * FROM client ORDER BY last_name ASC LIMIT 1;
-- b. DESC
SELECT * FROM accommodation ORDER BY rating DESC LIMIT 1;
-- c. По двум атрибутам + LIMIT
SELECT * FROM guide ORDER BY last_name ASC, first_name DESC LIMIT 2;
-- d. По первому атрибуту SELECT
SELECT first_name, last_name, phone FROM client ORDER BY 1 ASC;

-- 3.6 Работа с датами
ALTER TABLE voucher ADD COLUMN IF NOT EXISTS booking_date TIMESTAMP DEFAULT NOW();
UPDATE voucher SET booking_date = 
    CASE 
        WHEN client_id = 1 THEN '2023-05-15 09:30:00'
        WHEN client_id = 2 THEN '2023-06-22 14:15:00'
        ELSE NOW() - (random() * INTERVAL '1 year')
    END;

-- a. WHERE по дате
SELECT * FROM voucher WHERE booking_date = '2023-05-15 09:30:00';
-- b. WHERE диапазон дат
SELECT * FROM voucher WHERE booking_date BETWEEN '2023-01-01' AND '2023-06-30';
-- c. Извлечение года
SELECT EXTRACT(YEAR FROM booking_date) AS booking_year, COUNT(*) 
FROM voucher GROUP BY booking_year;

-- 3.7 Функции агрегации
-- a. Количество записей
SELECT COUNT(*) FROM accommodation;
-- b. Уникальные записи
SELECT COUNT(DISTINCT (first_name, last_name)) FROM client;
-- c. Уникальные значения
SELECT DISTINCT rating FROM accommodation;
-- d. Максимальное значение
SELECT MAX(rating) FROM accommodation;
-- e. Минимальное значение
SELECT MIN(duration_days) FROM tourist_route;
-- f. GROUP BY
SELECT route_id, COUNT(*) FROM voucher GROUP BY route_id;

-- 3.8 GROUP BY + HAVING
SELECT client_id, COUNT(*) AS voucher_count
FROM voucher
GROUP BY client_id
HAVING COUNT(*) > 0
ORDER BY voucher_count DESC;

-- 3.9 JOIN
-- a. LEFT JOIN
SELECT c.first_name, c.last_name, v.start_date
FROM client c
LEFT JOIN voucher v ON c.client_id = v.client_id;

-- b. RIGHT JOIN
SELECT g.first_name, g.last_name, rg.route_id
FROM guide g
RIGHT JOIN route_guide rg ON g.guide_id = rg.guide_id;

-- c. LEFT JOIN трех таблиц
SELECT c.first_name, v.start_date, a.name
FROM client c
LEFT JOIN voucher v ON c.client_id = v.client_id
LEFT JOIN voucher_accommodation va ON v.voucher_id = va.voucher_id
LEFT JOIN accommodation a ON va.accommodation_id = a.accommodation_id
WHERE c.last_name = 'Петров';

-- d. INNER JOIN
SELECT tr.route_name, g.first_name, g.last_name
FROM tourist_route tr
INNER JOIN route_guide rg ON tr.route_id = rg.route_id
INNER JOIN guide g ON rg.guide_id = g.guide_id;

-- 3.10 Подзапросы
-- a. WHERE IN
SELECT * FROM client 
WHERE client_id IN (SELECT client_id FROM voucher WHERE start_date > '2024-01-01');

-- b. Подзапрос в SELECT
SELECT tr.route_name, 
       (SELECT COUNT(*) FROM voucher WHERE route_id = tr.route_id) AS bookings_count
FROM tourist_route tr;

-- c. SELECT FROM подзапрос
SELECT * FROM (SELECT * FROM accommodation WHERE rating > 4.5) AS top_accommodations;

-- d. JOIN с подзапросом
SELECT c.first_name, c.last_name, v.voucher_count
FROM client c
JOIN (SELECT client_id, COUNT(*) AS voucher_count FROM voucher GROUP BY client_id) v
ON c.client_id = v.client_id;

-- Проверка данных
SELECT * FROM accommodation;
SELECT * FROM client;
SELECT * FROM guide;
SELECT * FROM tourist_route;
SELECT * FROM route_guide;
SELECT * FROM voucher;
SELECT * FROM voucher_accommodation;
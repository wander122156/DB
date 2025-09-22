select * from public.room;
-- 1
ALTER TABLE booking
ADD CONSTRAINT fk_booking_client
FOREIGN KEY (id_client) REFERENCES client(id_client);

ALTER TABLE room
ADD CONSTRAINT fk_room_hotel
FOREIGN KEY (id_hotel) REFERENCES hotel(id_hotel);

ALTER TABLE room
ADD CONSTRAINT fk_room_category
FOREIGN KEY (id_room_category) REFERENCES room_category(id_room_category);

ALTER TABLE room_in_booking
ADD CONSTRAINT fk_rib_booking
FOREIGN KEY (id_booking) REFERENCES booking(id_booking);

ALTER TABLE room_in_booking
ADD CONSTRAINT fk_rib_room
FOREIGN KEY (id_room) REFERENCES room(id_room);
-- 2 Выдать информацию о клиентах гостиницы “Космос”, проживающих в номерах
-- категории “Люкс” на 1 апреля 2019г.
SELECT c.id_client, c.name, c.phone, rib.checkin_date
FROM client c
JOIN booking b ON c.id_client = b.id_client
JOIN room_in_booking rib ON b.id_booking = rib.id_booking
JOIN room r ON rib.id_room = r.id_room
JOIN hotel h ON r.id_hotel = h.id_hotel
JOIN room_category rc ON r.id_room_category = rc.id_room_category
WHERE h.name = 'Космос'
  AND rc.name = 'Люкс'
  AND rib.checkin_date <= '2019-04-01'
  AND rib.checkout_date > '2019-04-01';
-- 3 Дать список свободных номеров всех гостиниц на 22 апреля.
SELECT h.name AS hotel_name, r.number AS room_number, rc.name AS category_name
FROM room r
JOIN hotel h ON r.id_hotel = h.id_hotel
JOIN room_category rc ON r.id_room_category = rc.id_room_category
WHERE r.id_room NOT IN (
    SELECT rib.id_room
    FROM room_in_booking rib
    WHERE rib.checkin_date <= '2019-04-22'
      AND rib.checkout_date > '2019-04-22'
)
ORDER BY h.name, r.number;
-- 4 Дать количество проживающих в гостинице “Космос” на 23 марта по каждой
-- категории номеров
SELECT rc.name AS category_name, COUNT(DISTINCT c.id_client) AS guest_count
FROM client c
JOIN booking b ON c.id_client = b.id_client
JOIN room_in_booking rib ON b.id_booking = rib.id_booking
JOIN room r ON rib.id_room = r.id_room
JOIN hotel h ON r.id_hotel = h.id_hotel
JOIN room_category rc ON r.id_room_category = rc.id_room_category
WHERE h.name = 'Космос'
  AND rib.checkin_date <= '2019-03-23'
  AND rib.checkout_date > '2019-03-23'
GROUP BY rc.name
ORDER BY guest_count DESC;
-- 5 Дать список последних проживавших клиентов по всем комнатам гостиницы
-- “Космос”, выехавшим в апреле с указанием даты выезда.
WITH last_checkouts AS (
    SELECT 
        r.id_room,
        r.number AS room_number,
        c.id_client,
        c.name AS client_name,
        rib.checkout_date,
        ROW_NUMBER() OVER (PARTITION BY r.id_room 
		ORDER BY rib.checkout_date DESC) AS rn
		--данные разбиваются на группы по значению r.id_room
		--внутри каждой группы строки сортируются по дате выезда (checkout_date)
    FROM room_in_booking rib
    JOIN booking b ON rib.id_booking = b.id_booking
    JOIN client c ON b.id_client = c.id_client
    JOIN room r ON rib.id_room = r.id_room
    JOIN hotel h ON r.id_hotel = h.id_hotel
    WHERE h.name = 'Космос'
      AND rib.checkout_date BETWEEN '2019-04-01' AND '2019-04-30'
)
SELECT 
    room_number,
    client_name,
    checkout_date
FROM last_checkouts
WHERE rn = 1
ORDER BY room_number;
-- 6 Продлить на 2 дня дату проживания в гостинице “Космос” всем клиентам
-- комнат категории “Бизнес”, которые заселились 10 мая.
UPDATE room_in_booking rib
SET checkout_date = checkout_date + INTERVAL '2 days'
FROM room r
JOIN hotel h ON r.id_hotel = h.id_hotel
JOIN room_category rc ON r.id_room_category = rc.id_room_category
WHERE rib.id_room = r.id_room
  AND h.name = 'Космос'
  AND rc.name = 'Бизнес'
  AND rib.checkin_date = '2023-05-10';
-- 7 Найти все "пересекающиеся" варианты проживания. Правильное состояние: не
-- может быть забронирован один номер на одну дату несколько раз, т.к. нельзя
-- заселиться нескольким клиентам в один номер. Записи в таблице
-- room_in_booking с id_room_in_booking = 5 и 2154 являются примером
-- неправильного состояния, которые необходимо найти. Результирующий кортеж
-- выборки должен содержать информацию о двух конфликтующих номерах.
SELECT
    rib1.id_room_in_booking AS booking1_id,
    rib2.id_room_in_booking AS booking2_id,
    rib1.id_room,
    rib1.checkin_date AS booking1_checkin,
    rib1.checkout_date AS booking1_checkout,
    rib2.checkin_date AS booking2_checkin,
    rib2.checkout_date AS booking2_checkout
FROM room_in_booking rib1
JOIN room_in_booking rib2
    ON rib1.id_room = rib2.id_room
    AND rib1.id_room_in_booking < rib2.id_room_in_booking
    AND rib1.checkin_date < rib2.checkout_date
    AND rib2.checkin_date < rib1.checkout_date
ORDER BY rib1.id_room, rib1.id_room_in_booking, rib2.id_room_in_booking;
--8. Создать бронирование в транзакции
BEGIN;

WITH new_booking AS (
    INSERT INTO booking (id_client, booking_date)
    VALUES (1, CURRENT_DATE)
    RETURNING id_booking
)
INSERT INTO room_in_booking (id_booking, id_room, checkin_date, checkout_date)
SELECT id_booking, 5, '2025-01-01', '2025-02-01'
FROM new_booking;

COMMIT;
SELECT * FROM booking
where booking_date = CURRENT_DATE
order by id_client;
--9 индексы
CREATE INDEX idx_hotel_name ON hotel(name);
CREATE INDEX idx_room_hotel ON room(id_hotel);
CREATE INDEX idx_room_category ON room(id_room_category);
CREATE INDEX idx_client_name ON client(name);
CREATE INDEX idx_booking_client ON booking(id_client);
CREATE INDEX idx_room_in_booking_booking ON room_in_booking(id_booking);
CREATE INDEX idx_room_in_booking_room ON room_in_booking(id_room);
CREATE INDEX idx_room_in_booking_checkin ON room_in_booking(checkin_date);
CREATE INDEX idx_room_in_booking_checkout ON room_in_booking(checkout_date);

-- Удаляем все существующие данные и обнуляем PK
TRUNCATE TABLE "Polyclinic" RESTART IDENTITY CASCADE ;
DELETE FROM "Doctor"  CASCADE;
TRUNCATE TABLE "Patient" RESTART IDENTITY CASCADE;
TRUNCATE TABLE "Appointment" RESTART IDENTITY CASCADE;
    
--3.1 a
INSERT INTO "Polyclinic" 
VALUES 
	(DEFAULT, 'saintStefano', '88005553535', 'lightstreet'),
	(DEFAULT, 'DefGroup', '81235545532', 'blackstreet');
	
--3.1 b
INSERT INTO "Doctor"(id_polyclinic ,"first name", "last name", "phone number", specialty)
VALUES 
	(1 ,'LENA', 'GOLOVA', '89876543210', 'Pediatr'),
	(1 ,'PETY', 'FOLD', '89846374234', 'Pediatr'),
	(1 ,'KRENA', 'VOLGA', '8987612345', 'Travmotolog'),
	(1 ,'Саша', 'Корка', '89845546260', 'Pediatr'),
	(2 ,'Даша', 'Шорка', '89846123454', 'Travmotolog'),
	(2 ,'Маша', 'Воркаут', '89468945634', 'Travmotolog');

INSERT INTO "Patient"("date of birth", "first name", "last name")
VALUES 
    ('15.03.1990', 'Анна', 'Иванова'),
    ('22.07.1985', 'Дмитрий', 'Петров'),
    ('03.11.1978', 'Ольга', 'Сидорова'),
    ('30.05.2001', 'Артем', 'Кузнецов'),
    ('14.09.1995', 'Елена', 'Смирнова'),
	('4.10.2005', 'Елена', 'Смирнова'),
	('29.01.1988', 'Юлия', 'Волкова'),
    ('17.06.1985', 'Андрей', 'Алексеев'),
    ('23.08.2008', 'Мария', 'Лебедева'),
    ('09.03.1975', 'Иван', 'Семенов'),
    ('31.12.1997', 'Ксения', 'Козлова'),
    ('12.05.2005', 'Павел', 'Егоров'),
    ('27.09.2003', 'Алиса', 'Орлова'),
    ('06.11.2005', 'Константин', 'Макаров'),
    ('18.02.1987', 'Татьяна', 'Зайцева'),
    ('14.07.2006', 'Роман', 'Борисов');
	

INSERT INTO "Appointment"(id_patient,"id_doctor", "date", "treatment")
VALUES 
	(1, 1,'27.04.2025', 'dont smoke and do bad things'),
	(4, 1,'12.07.2022', 'watch and run oftener'),
	(2, 2,'20.10.1998', 'take that and drink it');

--3.1 c
INSERT INTO "Patient" ("date of birth", "first name", "last name") 
VALUES('12.12.2012', (SELECT "first name" FROM "Doctor" WHERE "id_doctor" = 1), 'POLENO');

--3.2. DELETE
--a выше
--b
CREATE TABLE IF NOT EXISTS "Backup_Patient" AS TABLE "Patient" ; 
INSERT INTO "Backup_Patient"("id_patient", "date of birth", "first name", "last name")
VALUES (21 ,'11.11.1111', 'Andrew', 'Vanderw');

DELETE FROM "Backup_Patient" WHERE "first name" = 'Andrew';
SELECT * FROM "Backup_Patient";

TRUNCATE TABLE "Backup_Patient" RESTART IDENTITY CASCADE;

--3.3 UPDATE
--a
UPDATE "Polyclinic" SET "name" = 'MortiPol' 
WHERE "name" = 'saintStefano';
--b
UPDATE "Polyclinic" SET "name" = 'RickPol', "address"='newStreet' 
WHERE "name" = 'DefGroup';

--3.4 SELECT
--a
SELECT "first name", "last name" FROM "Patient";
--b ниже
--c
SELECT "first name" FROM "Patient" WHERE "last name" = 'Иванова';

--3.5. SELECT ORDER BY + TOP (LIMIT)
--a
SELECT "first name", "last name", "date of birth"
FROM "Patient"
ORDER BY "date of birth" ASC 
LIMIT 5;
--b
SELECT "date", "treatment"
FROM "Appointment"
ORDER BY "date" DESC;
--c
SELECT "first name", "last name", specialty
FROM "Doctor"
ORDER BY 
    specialty ASC,          
    "last name" DESC       
LIMIT 2;
--d
SELECT 
    "first name" AS name,  
    "last name", 
    "phone number"
FROM "Doctor"
ORDER BY 1 ASC  -- первый столбец 
LIMIT 3;

--3.6
ALTER TABLE "Patient" ADD COLUMN IF NOT EXISTS "registration_datetime" TIMESTAMP;
UPDATE "Patient" SET "registration_datetime" = 
    CASE 
        WHEN "last name" = 'Иванова' THEN '2023-05-15 09:30:00'
        WHEN "last name" = 'Петров' THEN '2023-06-22 14:15:00'
        WHEN "last name" = 'Сидорова' THEN '2023-03-11 10:45:00'
        ELSE NOW() - (random() * INTERVAL '1 year')
    END;
--a WHERE по дате
SELECT "first name", "last name", "registration_datetime" 
FROM "Patient"
WHERE "registration_datetime" = '2023-05-15';
--b
SELECT "first name", "last name", "registration_datetime"
FROM "Patient"
WHERE "registration_datetime" BETWEEN '2023-01-01' AND '2023-04-01';
--c
SELECT "first name", "last name",
EXTRACT(YEAR FROM "registration_datetime") AS registration_year
FROM "Patient" ;

--3.7. Функции агрегации
--a
SELECT COUNT("id_patient") AS "all_patient" FROM "Patient" ;
--b
SELECT COUNT(DISTINCT ("first name", "last name")) AS unicue_patients FROM "Patient" ;
--c
SELECT DISTINCT "last name" AS unique_last_names
FROM "Patient";
--d
SELECT MAX("registration_datetime") AS last_registrartion
FROM "Patient";
--e
SELECT min("registration_datetime") AS first_registrartion
FROM "Patient";
--f
SELECT 
    EXTRACT(YEAR FROM "date of birth") AS birth_year,
    COUNT(*) AS patients_count
FROM "Patient"
GROUP BY birth_year
ORDER BY birth_year;

--3.8. SELECT GROUP BY + HAVING
--1
SELECT 
    EXTRACT(YEAR FROM "date of birth") AS birth_year,
	COUNT(*) AS birth_count
FROM "Patient"
GROUP BY birth_year
HAVING COUNT(*) > 2 
ORDER BY birth_year;
--2
SELECT 
    EXTRACT(MONTH FROM "date of birth") AS birth_month,
	COUNT(*) AS birth_month_count
FROM "Patient"
GROUP BY birth_month
HAVING COUNT(*) = 2 AND EXTRACT(MONTH FROM "date of birth") > 6 
ORDER BY birth_month;
--3
SELECT 
	id_polyclinic,
	COUNT (*) AS total_polyclinic_doctor
FROM "Doctor"
GROUP BY id_polyclinic
HAVING COUNT (*) >= 2
ORDER BY id_polyclinic
;

--3.9. SELECT JOIN
--a. LEFT JOIN двух таблиц и WHERE по одному из атрибутов
SELECT 
	d."first name", 
	d."last name",
	p."name" -- благодаря left если бы не было name то строка все равно бы осталась, т.к берутся все строки из Doctor
FROM "Doctor" d
	LEFT JOIN "Polyclinic" p ON d.id_polyclinic = p.id_polyclinic
WHERE "name" = 'MortiPol';
	
--b. RIGHT JOIN. Получить такую же выборку, как и в 3.9 a
SELECT 
	d."first name", 
	d."last name",
	p."name" -- благодаря left если бы не было name то строка все равно бы осталась, т.к берутся все строки из Doctor
FROM "Doctor" d
	RIGHT JOIN "Polyclinic" p ON d.id_polyclinic = p.id_polyclinic
WHERE "name" = 'MortiPol';

--c. LEFT JOIN трех таблиц + WHERE по атрибуту из каждой таблицы
SELECT 
    d."last name" AS doctor_name,
	d.specialty AS docto_specialty,
    p."last name" AS patient_name,
	p."date of birth",
    a."date" AS appointment_date
FROM "Appointment" a
JOIN "Doctor" d ON d.id_doctor = a.id_doctor
JOIN "Patient" p ON p.id_patient = a.id_patient
WHERE 
    d.specialty = 'Pediatr'               
	AND p."date of birth" > '1900-01-01'  
	AND a."date" BETWEEN '2000-01-01' AND '2026-12-31'  
ORDER BY a."date" DESC;
	
--d. INNER JOIN двух таблиц
SELECT 
    d."last name" AS doctor_name,
    p.name AS polyclinic_name
FROM "Doctor" d
INNER JOIN "Polyclinic" p ON d.id_polyclinic = p.id_polyclinic;
--3.10. Подзапросы	
-- a. Написать запрос с условием WHERE IN (подзапрос)
-- Найти всех пациентов, которые записаны к педиатрам
SELECT 
    "first name", 
    "last name"
FROM "Patient"
WHERE id_patient IN (
    SELECT id_patient 
    FROM "Appointment" 
    WHERE id_doctor IN (
        SELECT id_doctor
        FROM "Doctor" 
        WHERE specialty = 'Pediatr'
    )
);

-- b. Написать запрос SELECT atr1, atr2, (подзапрос) FROM ...
-- Список докторов + количество их пациентов
SELECT 
    "last name" AS doctor_name,
    specialty,
    (
        SELECT COUNT(*) 
        FROM "Appointment" 
        WHERE id_doctor = d.id_doctor
    ) AS patient_count
FROM "Doctor" d;

-- c. Написать запрос вида SELECT * FROM (подзапрос)
-- 5 самых молодых пациентов
SELECT *
FROM (
    SELECT 
        "first name",
        "last name",
        "date of birth"
    FROM "Patient"
    ORDER BY "date of birth" DESC
    LIMIT 5
) AS youngest_patients;
-- d. Написать запрос вида SELECT * FROM table JOIN (подзапрос) ON …
-- Доктора с количеством их записей c приема
SELECT 
    d."last name",
    app_stats.appointment_count
FROM "Doctor" d
JOIN (
    SELECT 
        id_doctor,
        COUNT(*) AS appointment_count
    FROM "Appointment"
    GROUP BY id_doctor
) AS app_stats ON d.id_doctor = app_stats.id_doctor;

SELECT * FROM "Polyclinic";
SELECT * FROM "Doctor";
SELECT * FROM "Patient";
SELECT * FROM "Appointment";
SELECT * FROM "Backup_Doctor";


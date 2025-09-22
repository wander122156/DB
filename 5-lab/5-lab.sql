-- 1
ALTER TABLE dealer
ADD CONSTRAINT fk_dealer_id_company
FOREIGN KEY (id_company) REFERENCES company(id_company);

ALTER TABLE "order"
ADD CONSTRAINT fk_order_production
FOREIGN KEY (id_production) REFERENCES production(id_production);

ALTER TABLE "order"
ADD CONSTRAINT fk_order_dealer
FOREIGN KEY (id_dealer) REFERENCES dealer(id_dealer);

ALTER TABLE "order"
ADD CONSTRAINT fk_order_pharmacy
FOREIGN KEY (id_pharmacy) REFERENCES pharmacy(id_pharmacy);

ALTER TABLE production
ADD CONSTRAINT fk_production_medicine
FOREIGN KEY (id_medicine) REFERENCES medicine(id_medicine);

ALTER TABLE production
ADD CONSTRAINT fk_production_company
FOREIGN KEY (id_company) REFERENCES company(id_company);
--2
SELECT 
    m.name AS medicine_name,
    c.name AS company_name,
    p.name AS pharmacy_name,
    o.date AS order_date,
    o.quantity AS order_quantity
FROM 
    "order" o
JOIN 
    production pr ON o.id_production = pr.id_production
JOIN 
    medicine m ON pr.id_medicine = m.id_medicine
JOIN 
    company c ON pr.id_company = c.id_company
JOIN 
    pharmacy p ON o.id_pharmacy = p.id_pharmacy
WHERE 
    m.name = 'Кордерон' AND c.name = 'Аргус'
ORDER BY 
    o.date DESC;

--3
SELECT "name" 
FROM medicine 
WHERE id_medicine IN (
	SELECT id_medicine
	FROM production
	WHERE 
	id_company IN (
		SELECT id_company
		FROM company
		WHERE "name" = 'Фарма'
	) 
	AND id_production NOT IN (
		SELECT id_production
		FROM "order"
		WHERE 
			"date" > '2019-01-25'
	)
);

--4
SELECT
	(select "name" from company where p.id_company = id_company),
	MAX(p.rating) AS max_rating,
    MIN(p.rating) AS min_rating
FROM production p
JOIN "order" o ON o.id_production = p.id_production
GROUP BY p.id_company
HAVING COUNT(o.id_order) >= 120
ORDER BY p.id_company;

--5
SELECT 
	o.id_order,
    d.name AS dealer_name,
    ph.name AS pharmacy_name,
    ph.id_pharmacy
FROM 
    company c
JOIN 
    dealer d ON c.id_company = d.id_company
LEFT JOIN 
    "order" o ON d.id_dealer = o.id_dealer
LEFT JOIN 
    pharmacy ph ON o.id_pharmacy = ph.id_pharmacy
WHERE 
    c.name = 'AstraZeneca'
ORDER BY 
    d.name, ph.name;

--6
UPDATE production p
SET price = price * 0.8
FROM medicine m
WHERE 
    p.id_medicine = m.id_medicine
    AND p.price::numeric > 3000  -- money в numeric
    AND m.cure_duration <= 7;

SELECT 
    m.name AS medicine_name,
    m.cure_duration,
    p.price AS new_price
FROM 
    production p
JOIN 
    medicine m ON p.id_medicine = m.id_medicine;
--7
-- Для 2 
CREATE INDEX IF NOT EXISTS idx_medicine_name ON medicine(name);
CREATE INDEX IF NOT EXISTS idx_company_name ON company(name);
-- Для 3 
CREATE INDEX IF NOT EXISTS idx_order_date ON "order"(date);
-- для 4
CREATE INDEX IF NOT EXISTS idx_production_rating ON production(rating);
CREATE INDEX IF NOT EXISTS idx_order_production_count ON "order"(id_production);
-- для 6
CREATE INDEX IF NOT EXISTS idx_medicine_duration ON medicine(cure_duration) WHERE cure_duration <= 7;

SELECT tablename, indexname, indexdef 
FROM pg_indexes 
WHERE tablename IN ('order', 'production', 'medicine', 'company', 'pharmacy', 'dealer')
ORDER BY tablename;

SELECT * FROM pharmacy;
SELECT * FROM medicine;
SELECT * FROM production order by id_company asc;
SELECT * FROM company;
SELECT * FROM dealer;
SELECT * FROM "order"; 
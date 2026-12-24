-- Задание: 1 (Serge I: 2004-09-08)
-- Добавить в таблицу PC следующую модель:
-- code: 20
-- model: 2111
-- speed: 950
-- ram: 512
-- hd: 60
-- cd: 52x
-- price: 1100

-- Решение через Insert Into
BEGIN TRANSACTION

SELECT @@TRANCOUNT

SELECT *
FROM Product
WHERE model = '2111'

INSERT INTO Product
VALUES ('BSU', '2111', 'PC')

INSERT INTO PC
VALUES (20, '2111', 950, 512, 60, '52x', 1100)

SELECT *
FROM PC

ROLLBACK

-- Решение через INSERT SELECT
BEGIN TRANSACTION

SELECT *
FROM Product

SELECT *
FROM PC

INSERT INTO Product
SELECT 'BSU', '2111', 'PC'

INSERT INTO PC
SELECT 20, '2111', 950, 512, 60, '52x', 1100

ROLLBACK


-- Задание: 2 (Serge I: 2004-09-08)
-- Добавить в таблицу Product следующие продукты производителя Z:
-- принтер модели 4003, ПК модели 4001 и блокнот модели 4002
BEGIN TRAN
SELECT @@TRANCOUNT

SELECT *
FROM Product

INSERT INTO Product
VALUES ('Z', '4003', 'Printer')
     , ('Z', '4001', 'PC')
     , ('Z', '4002', 'Laptop')

ROLLBACK

-- Через Select
BEGIN TRAN
SELECT @@TRANCOUNT

SELECT *
FROM Product

INSERT INTO Product
SELECT 'Z', '4003', 'Printer'
UNION ALL
SELECT 'Z', '4001', 'PC'
UNION ALL
SELECT 'Z', '4002', 'Laptop'

ROLLBACK


-- Задание: 3 (Serge I: 2004-09-08)
-- Добавить в таблицу PC модель 4444 с кодом 22, имеющую
-- скорость процессора 1200 и цену 1350.
--
-- Отсутствующие характеристики должны быть восполнены
-- значениями по умолчанию, принятыми для соответствующих столбцов.
BEGIN TRAN
SELECT @@TRANCOUNT

SELECT *
FROM Product

INSERT INTO PC
VALUES ( 22, '4444', 1200, DEFAULT, DEFAULT, DEFAULT
       , 1350)

INSERT INTO PC(model, code, speed, price)
VALUES ('4444', 22, 1200, 1350)

INSERT INTO PC(model, code, speed, price)
SELECT '4444', 22, 1200, 1350

ROLLBACK


-- Задание: 4 (Serge I: 2025-09-05)
-- Для каждого из тех дней, когда на пункте с ежедневной отчетностью был расход,
-- но не было прихода,
-- добавить в таблицу income_o за этот день для соответствующего пункта запись с inc,
-- равным округленному до сотен значению out.
BEGIN TRAN
SELECT @@TRANCOUNT

INSERT INTO Income_o(point, date, inc)
SELECT O.point, O.date, ROUND(O.out, -2) AS OutRounded
FROM Outcome_o AS O
         LEFT JOIN Income_o AS I ON O.date = I.date AND O.point = I.point
WHERE I.inc IS NULL


-- Задание: 5 (Serge I: 2004-09-08)
-- Удалить из таблицы PC компьютеры, имеющие минимальный объем диска или памяти.
BEGIN TRAN
SELECT @@TRANCOUNT

SELECT *
FROM PC

DELETE
FROM PC
WHERE ram = (SELECT MIN(ram) FROM PC)
   OR hd = (SELECT MIN(hd) FROM PC)

ROLLBACK


-- Задание: 6 (Serge I: 2004-09-08)
-- Удалить все блокноты, выпускаемые производителями, которые не выпускают принтеры.
BEGIN TRAN
SELECT @@TRANCOUNT
;
WITH t1 AS (SELECT maker
            FROM Product
            WHERE type = 'Laptop'
            EXCEPT
            SELECT maker
            FROM Product
            WHERE type = 'Printer')
DELETE
FROM Laptop
WHERE model NOT IN (SELECT model
                    FROM Product
                    WHERE maker NOT IN (SELECT maker FROM t1))

ROLLBACK


-- Задание: 7 (Serge I: 2005-03-05)
-- Для кораблей, которые принимали участие всего в двух сражениях,
-- поменять результаты (result) этих сражений.
--
-- Например, если в битве 1 результат был "ok", а в битве 2 - "sunk",
-- то должно стать "ok" для битвы 2 и "sunk" - для битвы 1.

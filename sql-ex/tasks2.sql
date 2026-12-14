--Задание: 11 (1. "Компьютерная фирма")

--Найдите среднюю скорость ПК.
SELECT AVG(speed * 1.0) AS avg_speed
FROM PC

--Задание: 12 (1. "Компьютерная фирма")

--Найдите среднюю скорость ПК-блокнотов,
-- цена которых превышает 1000 дол.
SELECT AVG(speed * 1.0) AS avg_speed
FROM Laptop
WHERE price > 1000

--Задание: 22 (1. "Компьютерная фирма")

--Для каждого значения скорости ПК,
-- превышающего 600 МГц,
-- определите среднюю цену ПК с такой же скоростью.
-- Вывести: speed, средняя цена.
SELECT speed, AVG(price) AS avg_price
FROM PC
WHERE price > 6000
GROUP BY speed

--: 40 (2. "Компьютерная фирма")

--Найти производителей, которые выпускают более одной модели,
-- при этом все выпускаемые производителем модели являются
-- продуктами одного типа.

--Вывести: maker, type

SELECT maker, MIN(type) AS type
FROM Product
GROUP BY maker
HAVING COUNT(model) > 1
   AND COUNT(DISTINCT type) = 1


--Задание: 38 (1. "Корабли")

--Найдите страны, имевшие когда-либо классы обычных боевых кораблей
--('bb') и имевшие когда-либо классы крейсеров ('bc').

SELECT country
FROM Classes
WHERE type = 'bc'
   OR type = 'bb'
GROUP BY country
HAVING COUNT(DISTINCT type) = 2

--Задание: 53 (2. "Корабли")

--Определите среднее число орудий для классов линейных кораблей.

--Получить результат с точностью до 2-х десятичных знаков.

SELECT CAST(AVG(numGuns * 1.0) AS DECIMAL(5, 2)) AS avg_guns_amount
FROM Classes
WHERE type = 'bb'

-- 85 (2. "Компьютерная фирма")

--Найти производителей, которые выпускают только принтеры или только PC.

--При этом искомые производители PC должны выпускать не менее 3 моделей.

SELECT maker
FROM Product
GROUP BY maker
HAVING COUNT(DISTINCT type) = 1
   AND ((MIN(type) = 'PC' AND COUNT(model) >= 3) OR MIN(type) = 'Printer')


--Задание: 86 (2. "Компьютерная фирма")

--Для каждого производителя перечислить в алфавитном порядке с разделителем "/" все типы выпускаемой им продукции.

--Вывод: maker, список типов продукции

SELECT maker,
       CHOOSE(COUNT(DISTINCT type),
              MIN(type),
              CONCAT(MIN(type), '/', MAX(type)),
              'Laptop/PC/Printer')
FROM Product
GROUP BY maker

SELECT maker, STRING_AGG(t.type, '/') WITHIN GROUP ( ORDER BY t.type) AS types
FROM (SELECT DISTINCT maker,type FROM Product) AS t
GROUP BY maker
--Задание: 18 (2. "Компьютерная фирма")

--Найдите производителей самых дешевых цветных принтеров. Вывести: maker, price
SELECT DISTINCT TOP (1) WITH TIES maker, price
FROM Product AS P
         JOIN Printer AS Pr
              ON P.model = Pr.model
WHERE Pr.color = 'y'
ORDER BY price

--Задание: 77 (2. "Аэрофлот")

--Определить дни, когда было выполнено максимальное
-- число рейсов из Ростова ('Rostov'). Вывод: число рейсов, дата.
SELECT *
FROM Trip
SELECT *
FROM Pass_in_trip

SELECT TOP (1) WITH TIES COUNT(DISTINCT T.trip_no) AS Trips, date
FROM Trip AS T
         JOIN Pass_in_trip AS Pit
              ON T.trip_no = Pit.trip_no
WHERE T.town_from = 'Rostov'
GROUP BY date
ORDER BY Trips DESC

--Задание: 24 (2. "Компьютерная фирма")

--Перечислите номера моделей любых типов, имеющих самую высокую цену
--по всей имеющейся в базе данных продукции.

;
WITH AllPrices AS (SELECT model, price
                   FROM PC
                   UNION
                   SELECT model, price
                   FROM Laptop
                   UNION
                   SELECT model, price
                   FROM Printer)
SELECT TOP (1) WITH TIES model
FROM AllPrices
ORDER BY price DESC
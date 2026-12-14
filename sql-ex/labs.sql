SELECT maker,
       COUNT(model)         AS ModelQuantity,
       COUNT(DISTINCT type) AS TypeQuantity
FROM Product
GROUP BY maker
HAVING COUNT(model) > 3

--10
SELECT DISTINCT model, price
FROM Printer
WHERE price = (SELECT MAX(price) FROM Printer)

SELECT DISTINCT TOP (1) WITH TIES model, price
FROM Printer
ORDER BY price DESC

--90
SELECT *
FROM Product
ORDER BY model
OFFSET 3 ROWS FETCH NEXT (SELECT COUNT(model) FROM Product) - 3 - 3 ROWS ONLY

SELECT GETDATE()
;
WITH t AS (SELECT maker, type
           FROM Product
           GROUP BY maker, type)
SELECT *
FROM t

--SELECT *
--FROM () as t1

--cte
--          WITH t1 AS
--          (
--
--          ), t2 as (
--
--          )
-- SELECT *
-- FROM t1

-- 24
;
WITH t1 AS (SELECT model, price
            FROM PC
            UNION
            SELECT model, price
            FROM Laptop
            UNION
            SELECT model, price
            FROM Printer)
SELECT model
FROM t1
WHERE price = (SELECT MAX(price) FROM t1)

WITH t1 AS (SELECT model, price
            FROM PC
            UNION ALL
            SELECT model, price
            FROM Laptop
            UNION ALL
            SELECT model, price
            FROM Printer)
SELECT DISTINCT model
FROM t1
WHERE price = (SELECT MAX(price) FROM t1)


--6
--with join
SELECT DISTINCT P.maker, L.speed
FROM dbo.Product AS P
         LEFT JOIN Laptop AS L ON P.model = L.model
WHERE hd >= 10

--subquery
SELECT DISTINCT (SELECT maker FROM Product WHERE model = Laptop.model) AS maker, speed
FROM Laptop
WHERE hd >= 10

--9
--join
SELECT DISTINCT P.maker
FROM Product AS P
         INNER JOIN Pc ON P.model = Pc.model
WHERE speed >= 450

--subquery 1
SELECT DISTINCT (SELECT maker FROM Product WHERE PC.model = Product.model) AS maker
FROM PC
WHERE speed >= 450

--subquery 2
SELECT DISTINCT maker
FROM Product
WHERE model = ANY (SELECT model FROM PC WHERE speed >= 450)

--13
--join
SELECT AVG(PC.speed * 1.0) AS avg_speed
FROM Product AS P
         INNER JOIN PC ON P.model = PC.model
WHERE P.maker = 'A'

--subquery
SELECT AVG(speed * 1.0) AS avg_speed
FROM PC
WHERE model IN (SELECT model FROM Product WHERE maker = 'A' AND type = 'PC')

--16
--join
SELECT DISTINCT A.model, B.model, A.speed, A.ram
FROM PC AS A
         INNER JOIN PC AS B ON A.speed = B.speed AND A.ram = B.ram AND A.model > B.model

--29
SELECT COALESCE(I.point, O.point) AS Point
     , COALESCE(I.date, O.date)   AS Date
     , I.inc
     , O.out
FROM Income_o AS I
         FULL JOIN Outcome_o AS O ON I.point = O.point AND I.date = O.date




-- Задача с портала
DECLARE @Start AS INT = 10000;
DECLARE @Count AS INT = 10;
WITH T1 AS
    (
        SELECT 1 AS num, 1 AS len
        UNION ALL
        SELECT num + 1, len + LEN(num + 1)
        FROM T1
        WHERE len < @Start + @Count - 1
    )
SELECT SUBSTRING(STRING_AGG(CAST(num AS varchar(max)), ''), @Start, @Count)
FROM T1
OPTION (MAXRECURSION 0)
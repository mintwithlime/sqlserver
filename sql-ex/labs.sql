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
         (SELECT 1 AS num, 1 AS len
          UNION ALL
          SELECT num + 1, len + LEN(num + 1)
          FROM T1
          WHERE len < @Start + @Count - 1)
SELECT SUBSTRING(STRING_AGG(CAST(num AS varchar(max)), ''), @Start, @Count)
FROM T1
OPTION (MAXRECURSION 0)


-- Задание: 84 (Serge I: 2003-06-05)
-- Для каждой компании подсчитать количество перевезенных пассажиров
-- (если они были в этом месяце) по декадам апреля 2003. При этом учитывать только дату вылета.
-- Вывод: название компании, количество пассажиров за каждую декаду
;
WITH t1 AS (SELECT C.ID_comp,
                   C.name,
                   PIT.ID_psg,
                   CASE
                       WHEN Pit.date <= '20030410' THEN 1
                       WHEN PIT.date <= '20030420' THEN 2
                       ELSE 3
                       END AS decade
            FROM Company AS C
                     JOIN Trip AS T ON C.ID_comp = t.ID_comp
                     JOIN Pass_in_Trip AS PIT ON T.trip_no = PIT.trip_no
            WHERE PIT.date BETWEEN '20030401' AND '20030430')
SELECT p.name, p.[1], p.[2], p.[3]
FROM t1
         PIVOT (
         COUNT(ID_psg) FOR decade IN ([1],[2],[3])
         ) AS p


-- Задание: 109 (qwrqwr: 2011-01-13)
-- Вывести:
-- 1. Названия всех квадратов черного или белого цвета.
-- 2. Общее количество белых квадратов.
-- 3. Общее количество черных квадратов.
;
WITH t1 AS (SELECT utq.Q_ID,
                   utQ.Q_NAME,
                   utB.B_VOL,
                   utV.V_COLOR
            FROM utQ
                     LEFT JOIN utB ON utQ.Q_ID = utB.B_Q_ID
                     LEFT JOIN utV ON utB.B_V_ID = utV.V_ID),
     t2 AS (SELECT *, IIF(R = 255, 'white', 'black')
            FROM t1
                     PIVOT (SUM(t1.B_VOL) FOR V_COLOR IN (R,G,B)) AS p
            WHERE (R = 255 AND G = 255 AND B = 255)
               OR (R IS NULL AND G IS NULL AND B IS NULL))
SELECT Q_NAME,
       COUNT(*) OVER(PARTITION BY color)
FROM t2
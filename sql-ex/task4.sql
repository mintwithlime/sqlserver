-- 38
SELECT country
FROM Classes
WHERE type = 'bb'
INTERSECT
SELECT country
FROM Classes
WHERE type = 'bc'

-- 44
SELECT name
FROM Ships
WHERE name LIKE 'R%'
UNION
SELECT ship
FROM Outcomes
WHERE ship LIKE 'R%'

-- 45
SELECT name
FROM Ships
WHERE name LIKE '% % %'
UNION
SELECT ship
FROM Outcomes
WHERE ship LIKE '% % %'

-- 73
SELECT C.country, B.name AS battle
FROM Classes AS C,
     Battles AS B
EXCEPT
SELECT C.country, O.battle
FROM Outcomes AS O
         LEFT JOIN Ships AS S ON O.ship = S.name
         INNER JOIN Classes AS C ON C.class = S.class OR C.class = O.ship


-- 90
SELECT *
FROM Product
EXCEPT
SELECT *
FROM (SELECT TOP 3 * FROM Product ORDER BY model) AS smallest
EXCEPT
SELECT *
FROM (SELECT TOP 3 * FROM Product ORDER BY model DESC) AS biggest

-- 49
SELECT S.name
FROM Ships AS S
         JOIN Classes AS C ON S.class = C.class
WHERE C.bore = 16
UNION
SELECT O.ship
FROM Outcomes AS O
         JOIN Classes AS C ON O.ship = C.class
WHERE C.bore = 16

-- 50
SELECT DISTINCT O.battle
FROM Outcomes AS O
    JOIN Ships AS S ON O.ship = S.name
WHERE S.class = 'Kongo'

-- 52
SELECT S.name
FROM Ships AS S
    JOIN Classes AS C ON S.class = C.class
WHERE (C.type = 'bb' OR C.type IS NULL)
  AND (C.country = 'Japan' OR C.country IS NULL)
  AND (C.numGuns >= 9 OR C.numGuns IS NULL)
  AND (C.bore < 19 OR C.bore IS NULL)
  AND (C.displacement <= 65000 OR C.displacement IS NULL)

-- 55
SELECT C.class, MIN(S.launched)
FROM Ships AS S
    Right JOIN Classes AS C ON S.class = C.class
GROUP BY C.class

-- 56
SELECT C.class, COUNT(T.ship) AS sunk
FROM Classes AS C
    LEFT JOIN (
        SELECT O.ship, ISNULL(S.class, O.ship) AS class_key
        FROM Outcomes AS O
            LEFT JOIN Ships AS S ON O.ship = S.name
        WHERE O.result = 'sunk'
    ) AS T ON T.class_key = C.class
GROUP BY C.class

SELECT C.class, COUNT(DISTINCT O.ship) AS sunk
FROM Classes AS C
         LEFT JOIN Ships AS S
                   ON S.class = C.class
         LEFT JOIN Outcomes AS O
                   ON (O.ship = S.name OR O.ship = C.class) --из-за бисмарка
                       AND O.result = 'sunk'
GROUP BY C.class

-- 66
;WITH T1(date) AS
    (
    SELECT CAST('20030401' as datetime)
    UNION ALL
    SELECT CAST('20030402' as datetime)
    UNION ALL
    SELECT CAST('20030403' as datetime)
    UNION ALL
    SELECT CAST('20030404' as datetime)
    UNION ALL
    SELECT CAST('20030405' as datetime)
    UNION ALL
    SELECT CAST('20030406' as datetime)
    UNION ALL
    SELECT CAST('20030407' as datetime)
    )
 SELECT *
FROM T1
LEFT JOIN Pass_in_trip AS P ON T1.date = P.date



   -- INNER JOIN Pass_in_trip AS P ON T.trip_no = P.trip_no AND T.town_from = 'Rostov' AND P.date BETWEEN '20030401' AND '20030407'

;WITH T1(date) AS
          (
              SELECT CAST('20030401' as date)
              UNION ALL
              SELECT DATEADD(DAY, 1, date)
              FROM T1
              WHERE date < '20030407'
          )
SELECT T1.date, COUNT(DISTINCT P.trip_no) AS Qt_trip
FROM Trip AS T
INNER JOIN Pass_in_trip AS P ON T.trip_no = P.trip_no AND T.town_from = 'Rostov'
RIGHT JOIN T1 ON P.date = T1.date
GROUP BY T1.date

-----


-- 71
Select P.maker
FROM Product AS P
    LEFT JOIN PC ON PC.model = P.model
WHERE P.type = 'PC'
GROUP BY P.maker
HAVING COUNT(PC.model) = COUNT(P.model)

-- 43
SELECT B.name
FROM Battles AS B
WHERE YEAR(B.date) NOT IN (
    SELECT S.launched
    FROM Ships AS S
    WHERE S.launched IS NOT NULL
);

-- 63
SELECT P.name
FROM Passenger AS P
WHERE P.id_psg IN (
    SELECT PIT.id_psg
    FROM Pass_in_trip AS PIT
    GROUP BY PIT.id_psg, PIT.place
    HAVING COUNT(*) > 1
)

-- 95
SELECT C.name
     , COUNT(DISTINCT CONCAT(P.trip_no, '@' ,P.date))
     , COUNT(DISTINCT T.plane)
     , COUNT(DISTINCT P.ID_psg)
     , COUNT(P.ID_psg)
FROM Pass_in_trip AS P
INNER JOIN Trip AS T ON P.trip_no = T.trip_no
RIGHT JOIN Company AS C ON T.ID_comp = C.ID_comp
GROUP BY C.ID_comp, C.name
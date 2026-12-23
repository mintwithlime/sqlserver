-- Задание: 61 (Serge I: 2003-02-14)
-- Посчитать остаток денежных средств на всех пунктах приема для базы данных
-- с отчетностью не чаще одного раза в день.
SELECT SUM(t.inc - t.out)
FROM (SELECT inc, 0 AS out
      FROM Income_o
      UNION ALL
      SELECT 0, out
      FROM Outcome_o) AS T


-- Задание: 67 (Serge I: 2010-03-27)
-- Найти количество маршрутов, которые обслуживаются наибольшим числом рейсов.
-- Замечания.
-- 1) A - B и B - A считать РАЗНЫМИ маршрутами.
-- 2) Использовать только таблицу Trip
;
WITH t1 AS (SELECT COUNT(trip_no) AS trip_amount
            FROM Trip
            GROUP BY town_from, town_to)
SELECT COUNT(*)
FROM t1
WHERE t1.trip_amount = (SELECT MAX(trip_amount)
                        FROM t1)


-- Задание: 68 (Serge I: 2010-03-27)
-- Найти количество маршрутов, которые обслуживаются наибольшим числом рейсов.
-- Замечания.
-- 1) A - B и B - A считать ОДНИМ И ТЕМ ЖЕ маршрутом.
-- 2) Использовать только таблицу Trip
;
WITH t1 AS (SELECT COUNT(trip_no) AS trip_amount
            FROM Trip
            GROUP BY IIF(town_to < town_from, town_to, town_from),
                     IIF(town_to < town_from, town_from, town_to))
SELECT COUNT(*)
FROM t1
WHERE t1.trip_amount = (SELECT MAX(trip_amount) FROM t1)


-- Задание: 83 (dorin_larsen: 2006-03-14)
-- Определить названия всех кораблей из таблицы Ships,
-- которые удовлетворяют, по крайней мере,
-- комбинации любых четырёх критериев из следующего списка:
-- numGuns = 8
-- bore = 15
-- displacement = 32000
-- type = bb
-- launched = 1915
-- class=Kongo
-- country=USA
;
WITH t1 AS (SELECT S.name,
                   IIF(numGuns = 8, 1, 0) +
                   IIF(bore = 15, 1, 0) +
                   IIF(displacement = 32000, 1, 0) +
                   IIF(type = 'bb', 1, 0) +
                   IIF(launched = 1915, 1, 0) +
                   IIF(S.class = 'Kongo', 1, 0) +
                   IIF(country = 'USA', 1, 0) AS criteria
            FROM Ships AS S
                     LEFT JOIN Classes AS C ON S.class = C.class)
SELECT name
FROM t1
WHERE criteria >= 4


-- Задание: 88 (Serge I: 2003-04-29)
-- Среди тех, кто пользуется услугами только одной компании,
-- определить имена разных пассажиров, летавших чаще других.
-- Вывести: имя пассажира, число полетов и название компании.
SELECT *
FROM Trip

SELECT *
FROM Pass_in_trip

SELECT *
FROM Passenger

SELECT *
FROM Company
;
WITH flights AS (SELECT T.ID_comp, T.trip_no, PIT.ID_psg
                 FROM Trip AS T
                          JOIN Company AS C ON T.ID_comp = C.ID_comp
                          JOIN Pass_in_trip AS PIT ON PIT.trip_no = T.trip_no
                          JOIN Passenger AS P ON P.ID_psg = PIT.ID_psg),
     stats AS (SELECT ID_psg,
                      COUNT(trip_no)          AS flights,
                      COUNT(DISTINCT ID_comp) as comp_count,
                      MAX(F.ID_comp)          as ID_comp
               FROM flights as F
               GROUP BY ID_psg)
SELECT P.name, S.flights, C.name
FROM stats AS S
         JOIN Passenger AS P ON S.ID_psg = P.ID_psg
         JOIN Company AS C ON C.ID_comp = S.ID_comp
WHERE s.comp_count = 1
  AND S.flights = (SELECT MAX(flights)
                   FROM stats
                   WHERE comp_count = 1)


-- Задание: 91 (Serge I: 2015-03-20)
-- C точностью до двух десятичных знаков определить среднее
-- количество краски на квадрате.
SELECT *
FROM utQ

SELECT *
FROM utV

SELECT *
FROM utB
;
WITH t AS (SELECT COALESCE(SUM(B_VOL), 0) AS sum
           FROM utB
                    RIGHT JOIN utQ ON utB.B_Q_ID = utQ.Q_ID
           GROUP BY utQ.Q_ID)
SELECT CAST(SUM(sum) * 1.0 / COUNT(*) AS DECIMAL(6, 2))
FROM t


-- Задание: 102 (Serge I: 2003-04-29)
-- Определить имена разных пассажиров, которые летали
-- только между двумя городами (туда и/или обратно).
SELECT *
FROM Trip

SELECT *
FROM Pass_in_trip

SELECT *
FROM Passenger
;
WITH t AS (SELECT P.ID_psg, T.town_from
           FROM Trip AS T
                    JOIN Pass_in_trip AS PIT ON T.trip_no = PIT.trip_no
                    JOIN Passenger AS P ON PIT.ID_psg = P.ID_psg
           UNION
           SELECT P.ID_psg, T.town_to
           FROM Trip AS T
                    JOIN Pass_in_trip AS PIT ON T.trip_no = PIT.trip_no
                    JOIN Passenger AS P ON PIT.ID_psg = P.ID_psg)
SELECT name
FROM Passenger
WHERE ID_psg IN (SELECT ID_psg
                 FROM t
                 GROUP BY ID_psg
                 HAVING COUNT(*) = 2)


-- Задание: 99 (qwrqwr: 2013-03-01)
-- Рассматриваются только таблицы Income_o и Outcome_o.
-- Известно, что прихода/расхода денег в воскресенье не бывает.
-- Для каждой даты прихода денег на каждом из пунктов определить
-- дату инкассации по следующим правилам:
-- 1. Дата инкассации совпадает с датой прихода,
-- если в таблице Outcome_o нет записи о выдаче денег в эту дату на этом пункте.
-- 2. В противном случае - первая возможная дата после даты прихода денег,
-- которая не является воскресеньем и в Outcome_o не отмечена выдача денег
-- сдатчикам вторсырья в эту дату на этом пункте.
-- Вывод: пункт, дата прихода денег, дата инкассации.

SELECT *
FROM Income_o


SELECT *
FROM Outcome_o

SET DATEFIRST 1;
;
WITH t AS (SELECT point,
                  date AS inc_date,
                  date AS candidate
           FROM Income_o
           UNION ALL
           SELECT point, inc_date, DATEADD(day, 1, candidate)
           FROM t
           WHERE DATEPART(weekday, candidate) = 7
              OR EXISTS (SELECT 1
                         FROM Outcome_o AS O
                         WHERE O.point = t.point
                           AND O.date = t.candidate))
SELECT point, inc_date, MAX(candidate)
FROM t
GROUP BY point, inc_date


-- Задание: 140 (no_more: 2017-07-07)
-- Определить, сколько битв произошло в течение каждого десятилетия,
-- начиная с даты первого сражения в базе данных и до даты последнего.
-- Вывод: десятилетие в формате "1940s", количество битв.
SELECT YEAR(MIN(date)) / 10 * 10 as decade
FROM Battles
;
WITH bounds AS (SELECT YEAR(MIN(date)) / 10 * 10 AS first_decade,
                       YEAR(MAX(date)) / 10 * 10 AS last_decade
                FROM Battles),
     t AS (SELECT first_decade AS decade
           FROM bounds
           UNION ALL
           SELECT t.decade + 10
           FROM t,
                bounds
           WHERE decade + 10 <= bounds.last_decade)
SELECT CONCAT(decade, 's'),
       (SELECT COUNT(*)
        FROM Battles AS B
        WHERE YEAR(B.date) >= t.decade
          AND YEAR(B.date) < t.decade + 10)
FROM t


-- Задание: 132 (pаparome: 2005-12-02)
-- Предполагая, что не существует номера рейса большего 65535,
-- вывести номер рейса и его представление в двоичной системе счисления (без ведущих нулей)
;
WITH t AS (SELECT trip_no,
                  trip_no                 as n,
                  CAST('' AS varchar(20)) AS bits
           FROM Trip
           UNION ALL
           SELECT trip_no,
                  n / 2,
                  CAST(CAST(n % 2 AS varchar(1)) + bits AS varchar(20))
           FROM t
           WHERE n > 0)
SELECT trip_no, IIF(bits = '', '0', bits)
FROM t
WHERE n = 0


-- Найти число, состоящее из 10 цифр, которое можно получить если в последовательности
-- подряд записанных чисел Фибоначчи 1123581321345589… взять число, состоящее из десяти
-- цифр, начиная слева с цифры под номером 3000. Т. е. необходимо в последовательности 1123581321345589…
-- выбрать цифры начиная с позиции 3000 до 3009.
;
WITH fib AS (SELECT CAST(1 AS decimal(38, 0))  AS prev,
                    CAST(1 AS decimal(38, 0))  AS curr,
                    CAST('11' AS varchar(max)) AS s
             UNION ALL
             SELECT curr,
                    prev + curr,
                    s + CAST(prev + curr AS varchar(max))
             FROM fib
             WHERE LEN(s) < 3009)
SELECT SUBSTRING(s, 3000, 10) AS result
FROM fib
WHERE LEN(s) >= 3009
OPTION (MAXRECURSION 0);

;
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
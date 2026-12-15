--Задание: 1 (Serge I: 2002-09-30)
--размер жесткого диска для всех ПК стоимостью менее 500 дол.
-- Вывести: model, speed и hd
SELECT model, speed, hd
FROM PC
WHERE price < 500


-- Задание: 2 (Serge I: 2002-09-21)
-- Найдите производителей принтеров. Вывести: maker
SELECT DISTINCT maker
FROM Product
WHERE type = 'Printer'


-- Задание: 3 (Serge I: 2002-09-30)
-- Найдите номер модели, объем памяти и размеры экранов ноутбуков,
-- цена которых превышает 1000 дол.
SELECT model, ram, screen
FROM Laptop
WHERE price > 1000


-- Задание: 4 (Serge I: 2002-09-21)
-- Найдите все записи таблицы Printer для цветных принтеров.
SELECT *
FROM Printer
WHERE color = 'y'


-- Задание: 5 (Serge I: 2002-09-30)
-- Найдите номер модели, скорость и размер жесткого диска ПК,
-- имеющих 12x или 24x CD и цену менее 600 дол.
SELECT model, speed, hd
FROM PC
WHERE (cd = '12x' OR cd = '24x')
  AND price < 600


-- Задание: 6 (Serge I: 2002-10-28)
-- Для каждого производителя, выпускающего ноутбуки c объёмом
-- жесткого диска не менее 10 Гбайт,
-- найти скорости таких ноутбуков.
-- Вывод: производитель, скорость.
SELECT DISTINCT P.maker, L.speed
FROM Product AS P
         JOIN Laptop AS L ON P.model = L.model
WHERE L.hd >= 10


-- Задание: 7 (Serge I: 2002-11-02)
-- Найдите номера моделей и цены всех имеющихся в продаже продуктов (любого типа)
-- производителя B (латинская буква).
SELECT PC.model, PC.price
FROM PC
         INNER JOIN Product AS P ON PC.model = P.model
WHERE P.maker = 'B'
UNION
SELECT L.model, L.price
FROM Laptop AS L
         INNER JOIN Product AS P ON L.model = P.model
WHERE P.maker = 'B'
UNION
SELECT Pr.model, Pr.price
FROM Printer AS Pr
         INNER JOIN Product AS P ON Pr.model = P.model
WHERE P.maker = 'B';

WITH B_models AS (SELECT model
                  FROM Product
                  WHERE maker = 'B')
SELECT model, price
FROM PC
WHERE model IN (SELECT model FROM B_models)
UNION
SELECT model, price
FROM Laptop
WHERE model IN (SELECT model FROM B_models)
UNION
SELECT model, price
FROM Printer
WHERE model IN (SELECT model FROM B_models);


-- Задание: 8 (Serge I: 2003-02-03)
-- Найдите производителя, выпускающего ПК, но не ноутбуки.
SELECT maker
FROM Product
WHERE type = 'PC'
EXCEPT
SELECT maker
FROM Product
WHERE type = 'Laptop'


-- Задание: 9 (Serge I: 2002-11-02)
-- Найдите производителей ПК с процессором не менее 450 Мгц.
-- Вывести: Maker
SELECT DISTINCT maker
FROM Product AS P
         JOIN PC ON P.model = PC.model
WHERE PC.speed >= 450


-- Задание: 10 (Serge I: 2002-09-23)
-- Найдите модели принтеров, имеющих самую высокую цену.
-- Вывести: model, price
SELECT TOP 1 WITH TIES model, price
FROM Printer
ORDER BY price DESC


-- Задание: 11 (Serge I: 2002-11-02)
-- Найдите среднюю скорость ПК.
SELECT AVG(speed)
FROM PC


-- Задание: 12 (Serge I: 2002-11-02)
-- Найдите среднюю скорость ноутбуков, цена которых превышает 1000 дол.
SELECT AVG(speed)
FROM Laptop
WHERE price > 1000


-- Задание: 13 (Serge I: 2002-11-02)
-- Найдите среднюю скорость ПК, выпущенных производителем A.
SELECT AVG(PC.speed)
FROM PC
WHERE model IN (SELECT model
                FROM Product
                WHERE maker = 'A')

SELECT AVG(PC.speed)
FROM PC
         JOIN Product AS P ON P.model = Pc.model
WHERE maker = 'A'


-- Задание: 14 (Serge I: 2002-11-05)
-- Найдите класс, имя и страну для кораблей из таблицы Ships,
-- имеющих не менее 10 орудий.
SELECT S.class, S.name, C.country
FROM Ships AS S
         JOIN Classes AS C ON S.class = C.class
WHERE C.numGuns >= 10


-- Задание: 15 (Serge I: 2003-02-03)
-- Найдите размеры жестких дисков, совпадающих у двух и более PC.
-- Вывести: HD
SELECT hd
FROM PC
GROUP BY hd
HAVING COUNT(hd) >= 2


-- Задание: 16 (Serge I: 2003-02-03)
-- Найдите пары моделей PC, имеющих одинаковые скорость и RAM.
-- В результате каждая пара указывается только один раз,
-- т.е. (i,j), но не (j,i),
-- Порядок вывода: модель с большим номером,
-- модель с меньшим номером,
-- скорость и RAM.
SELECT DISTINCT IIF(P1.model > P2.model, P1.model, P2.model),
                IIF(P1.model < P2.model, P1.model, P2.model),
                P1.speed,
                P1.ram
FROM PC AS P1
         JOIN PC AS P2 ON P1.ram = P2.ram AND P1.speed = P2.speed
WHERE P1.model <> P2.model


-- Задание: 17 (Serge I: 2003-02-03)
-- Найдите модели ноутбуков,
-- скорость которых меньше скорости каждого из ПК.
-- Вывести: type, model, speed
SELECT DISTINCT P.type, L.model, L.speed
FROM Laptop AS L
         JOIN Product AS P ON L.model = P.model
WHERE L.speed < ALL (SELECT (speed) FROM PC)


-- Задание: 18 (Serge I: 2003-02-03)
-- Найдите производителей самых дешевых цветных принтеров.
-- Вывести: maker, price
SELECT DISTINCT P.maker, Pr.price
FROM Product AS P
         JOIN Printer AS Pr ON P.model = Pr.model
WHERE Pr.color = 'y'
  AND Pr.price = (SELECT MIN(price)
                  FROM Printer
                  WHERE color = 'y')


-- Задание: 19 (Serge I: 2003-02-13)
-- Для каждого производителя,
-- имеющего модели в таблице Laptop,
-- найдите средний размер экрана выпускаемых им ноутбуков.
-- Вывести: maker, средний размер экрана.
SELECT maker, AVG(L.screen)
FROM Product AS P
         JOIN Laptop AS L ON P.model = L.model
GROUP BY maker


-- Задание: 20 (Serge I: 2003-02-13)
-- Найдите производителей, выпускающих по меньшей мере
-- три различных модели ПК.
-- Вывести: Maker, число моделей ПК.
SELECT maker, COUNT(model)
FROM Product
WHERE type = 'PC'
GROUP BY maker
HAVING COUNT(model) >= 3


-- Задание: 21 (Serge I: 2003-02-13)
-- Найдите максимальную цену ПК, выпускаемых каждым
-- производителем, у которого есть модели
-- в таблице PC.
-- Вывести: maker, максимальная цена.
SELECT maker, MAX(PC.price)
FROM Product AS P
         JOIN PC ON P.model = PC.model
GROUP BY maker


-- Задание: 22 (Serge I: 2003-02-13)
-- Для каждого значения скорости ПК, превышающего 600 МГц,
-- определите среднюю цену ПК с такой же скоростью.
-- Вывести: speed, средняя цена.
SELECT speed, AVG(price)
FROM PC
WHERE speed > 600
GROUP BY speed


-- Задание: 23 (Serge I: 2003-02-14)
-- Найдите производителей, которые производили бы как ПК
-- со скоростью не менее 750 МГц, так и ноутбуки со скоростью не менее 750 МГц.
-- Вывести: Maker
SELECT maker
FROM Product AS P
         INNER JOIN PC ON P.model = PC.model
WHERE PC.speed >= 750
INTERSECT
SELECT maker
FROM Product AS P
         INNER JOIN Laptop AS L ON P.model = L.model
WHERE L.speed >= 750;



-- Задание: 24 (Serge I: 2003-02-03)
-- Перечислите номера моделей любых типов, имеющих самую высокую цену
-- по всей имеющейся в базе данных продукции.
WITH t AS (SELECT model, price
           FROM PC
           UNION
           SELECT model, price
           FROM Laptop
           UNION
           SELECT model, price
           FROM Printer)
SELECT model
FROM t
WHERE price = (SELECT MAX(price) FROM t);


-- Задание: 25 (Serge I: 2003-02-14)
-- Найдите производителей принтеров, которые производят ПК
-- с наименьшим объемом RAM и с самым быстрым процессором среди всех ПК,
-- имеющих наименьший объем RAM.
-- Вывести: Maker
SELECT DISTINCT maker
FROM Product AS P
         JOIN PC ON P.model = PC.model
WHERE PC.ram = (SELECT MIN(ram)
                FROM PC)
  AND PC.speed = (SELECT MAX(speed)
                  FROM PC
                  WHERE ram = (SELECT MIN(ram)
                               FROM PC))
  AND P.maker IN (SELECT maker
                  FROM Product
                  WHERE Product.type = 'Printer')


-- Задание: 26 (Serge I: 2003-02-14)
-- Найдите среднюю цену ПК и ноутбуков,
-- выпущенных производителем A (латинская буква).
-- Вывести: одна общая средняя цена.
WITH T1 AS
         (SELECT P.maker, PC.price
          FROM Product AS P
                   JOIN PC ON P.model = PC.model
          WHERE P.maker = 'A'
          UNION ALL
          SELECT P1.maker, L.price
          FROM Product AS P1
                   JOIN Laptop AS L ON P1.model = L.model
          WHERE P1.maker = 'A')
SELECT AVG(T1.price)
FROM T1


-- Задание: 27 (Serge I: 2003-02-03)
-- Найдите средний размер диска ПК каждого из тех производителей,
-- которые выпускают и принтеры.
-- Вывести: maker, средний размер HD.
SELECT P.maker, AVG(PC.hd)
FROM Product AS P
         JOIN PC ON P.model = PC.model
WHERE P.maker IN (SELECT maker
                  FROM Product
                  WHERE Product.type = 'Printer')
GROUP BY P.maker


-- Задание: 28 (Serge I: 2012-05-04)
-- Используя таблицу Product, определить количество производителей,
-- выпускающих по одной модели.
SELECT COUNT(maker) AS makers_count
FROM (SELECT maker
      FROM Product
      GROUP BY maker
      HAVING COUNT(model) = 1) AS t


-- Задание: 29 (Serge I: 2003-02-14)
-- В предположении, что приход и расход денег на каждом пункте приема
-- фиксируется не чаще одного раза в день [т.е. первичный ключ (пункт, дата)],
-- написать запрос с выходными данными (пункт, дата, приход, расход).
-- Использовать таблицы Income_o и Outcome_o.
SELECT *
FROM Income_o

SELECT *
FROM Outcome_o

SELECT COALESCE(I.point, O.point),
       COALESCE(I.date, O.date),
       I.inc,
       O.out
FROM Income_o AS I
         FULL JOIN Outcome_o AS O ON I.date = O.date AND I.point = O.point


-- Задание: 30 (Serge I: 2003-02-14)
-- В предположении, что приход и расход денег на каждом пункте приема
-- фиксируется произвольное число раз (первичным ключом в таблицах является
-- столбец code), требуется получить таблицу, в которой каждому пункту за
-- каждую дату выполнения операций будет соответствовать одна строка.
--
--  Вывод: point,
--         date,
--         суммарный расход пункта за день (out),
--         суммарный приход пункта за день (inc).
--         Отсутствующие значения считать неопределенными (NULL).
SELECT *
FROM Income

SELECT *
FROM Outcome

SELECT COALESCE(I.point, O.point), COALESCE(I.date, O.date), O.out, I.inc
FROM (SELECT point, date, SUM(inc) AS inc
      FROM Income
      GROUP BY point, date) AS I
         FULL JOIN (SELECT point, date, SUM(out) AS out
                    FROM Outcome
                    GROUP BY point, date) AS O ON I.point = O.point AND I.date = O.date

SELECT point, date, SUM(inc) AS inc, SUM(out) AS out
FROM (SELECT point, date, inc, NULL AS out
      FROM Income
      UNION ALL
      SELECT point, date, NULL, out
      FROM Outcome) AS t
GROUP BY point, date


-- Задание: 31 (Serge I: 2002-10-22)
-- Для классов кораблей, калибр орудий которых не менее 16 дюймов,
-- укажите класс и страну.
SELECT class, country
FROM Classes
WHERE bore >= 16


-- Задание: 32 (Serge I: 2003-02-17)
-- Одной из характеристик корабля является половина куба калибра его главных
-- орудий (mw). С точностью до 2 десятичных знаков определите среднее значение
-- mw для кораблей каждой страны, у которой есть корабли в базе данных.

SELECT C.country, CAST(AVG(C.bore * C.bore * C.bore * 1.0 / 2) AS DECIMAL(6, 2))
FROM Ships AS S
         JOIN Classes AS C ON S.class = C.class
GROUP BY C.country

SELECT C.country,
       CAST(AVG(C.bore * C.bore * C.bore * 1.0 / 2) AS DECIMAL(6, 2)) AS weight
FROM Classes AS C
         INNER JOIN (SELECT name, class
                     FROM Ships
                     UNION
                     SELECT ship, ship
                     FROM Outcomes) AS S
                    ON S.class = C.class
GROUP BY C.country;


-- Задание: 33 (Serge I: 2002-11-02)
-- Укажите корабли, потопленные в сражениях в
-- Северной Атлантике (North Atlantic). Вывод: ship.
SELECT ship
FROM Outcomes
WHERE result = 'sunk' AND battle = 'North Atlantic'


-- Задание: 34 (Serge I: 2002-11-04)
-- По Вашингтонскому международному договору от начала 1922 г. запрещалось
-- строить линейные корабли водоизмещением более 35 тыс.тонн.
-- Укажите корабли, нарушившие этот договор (учитывать только корабли c
-- известным годом спуска на воду). Вывести названия кораблей.
SELECT S.name
FROM Ships AS S
JOIN Classes AS C ON S.class = C.class
WHERE S.launched >= 1922 AND C.type = 'bb' AND C.displacement > 35000


-- Задание: 35 (qwrqwr: 2012-11-23)
-- В таблице Product найти модели, которые состоят только из цифр или
-- только из латинских букв (A-Z, без учета регистра).
-- Вывод: номер модели, тип модели.
SELECT model, type
FROM Product
WHERE model NOT LIKE '%[^abcdefghijklmnopqrstuvwxyz]%'
   OR model NOT LIKE '%[^1234567890]%'

--
-- Задание: 36 (Serge I: 2003-02-17)
-- Перечислите названия головных кораблей, имеющихся в базе данных
-- (учесть корабли в Outcomes).
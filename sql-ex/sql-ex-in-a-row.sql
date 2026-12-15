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
SELECT maker, COUNT(DISTINCT P.model)
FROM Product AS P
JOIN PC ON P.model = PC.model
GROUP BY maker
HAVING COUNT(DISTINCT P.model) >= 3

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
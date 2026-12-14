--Задание: 1 (Serge I: 2002-09-30)
--размер жесткого диска для всех ПК стоимостью менее 500 дол.
-- Вывести: model, speed и hd
SELECT model, speed, hd
FROM PC
WHERE price < 500


-- Задание: 2 (Serge I: 2002-09-21)
-- Найдите производителей принтеров. Вывести: maker
SELECT Distinct maker
FROM Product
Where type = 'Printer'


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
SELECT Distinct P.maker, L.speed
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
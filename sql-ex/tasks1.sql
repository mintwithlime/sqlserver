--Задание: 35 (2. "Компьютерная фирма")

--В таблице Product найти модели, которые состоят только
-- из цифр или только из латинских букв (A-Z, без учета регистра).

--Вывод: номер модели, тип модели.

SELECT model, type
FROM Product
WHERE model NOT LIKE '%[^0-9]%'
   OR model NOT LIKE '%[^A-Z]%'


--Задание: 42 (1. "Корабли")

--Найдите названия кораблей, потопленных в сражениях,
-- и название сражения, в котором они были потоплены.

SELECT ship, battle
FROM Outcomes
WHERE result = 'sunk'

--Задание: 97 (3. "Компьютерная фирма")

--Отобрать из таблицы Laptop те строки, для которых выполняется следующее условие:
-- значения из столбцов speed, ram, price, screen возможно расположить таким образом,
-- что каждое последующее значение будет превосходить предыдущее в 2 раза или более.

--Замечание: все известные характеристики ноутбуков больше нуля.

--Вывод: code, speed, ram, price, screen.

SELECT code, speed, ram, price, screen
FROM Laptop
WHERE (2 * speed <= ram OR 2 * ram <= speed)
  AND (2 * speed <= price OR 2 * price <= speed)
  AND (2 * speed <= screen OR 2 * screen <= speed)
  AND (2 * ram <= price OR 2 * price <= ram)
  AND (2 * ram <= screen OR 2 * screen <= ram)
  AND (2 * price <= screen OR 2 * screen <= price)
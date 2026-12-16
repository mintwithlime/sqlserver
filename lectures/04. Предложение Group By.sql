USE [AdventureWorks2025];
GO
/*
# 1. Предложение GROUP BY

GROUP BY (Transact-SQL) - группирует выбранный набор строк для получения набора сводных строк по значениям одного или нескольких столбцов или выражений в SQL Server.
Возвращается одна строка для каждой группы.
Агрегатные функции в списке select предложения SELECT предоставляют информацию о каждой группе, а не об отдельных строках. 

Предложение GROUP BY имеет два синтаксиса: совместимый c ISO и несовместимый c ISO.
В каждой отдельной инструкции SELECT может использоваться только один стиль синтаксиса.
Во всех новых разработках используйте совместимый c ISO синтаксис.
Синтаксис, несовместимый c ISO, служит для обеспечения обратной совместимости.

Предложение GROUP BY можно описать как общее или простое.
Общее предложение GROUP BY включает конструкции GROUPING SETS, CUBE, ROLLUP, WITH CUBE и WITH ROLLUP.
Простое предложение GROUP BY не включает конструкции GROUPING SETS, CUBE, ROLLUP, WITH CUBE и WITH ROLLUP.
Предложение GROUP BY (), предназначенное для определения общего итога, рассматривается как простое предложение GROUP BY.
 */

SELECT   Color
FROM     Production.Product -- Запрос возвращает 10 строк. 
GROUP BY Color;
GO

-- Запрос, расположенный ниже возвращает тот же набор строк, что и предыдущий запрос. План выполнения обоих запросов - одинаковый.  
SELECT DISTINCT Color
FROM   Production.Product;
GO
/*
# 2. Использование агрегатных функций

Агрегатные функции выполняют вычисление на наборе значений и возвращают одиночное значение.

Агрегатные функции, за исключением COUNT, не учитывают значения NULL.

Все агрегатные функции являются детерминированными. Это означает, что агрегатные функции возвращают одну и ту же величину при каждом их вызове на одном и том же наборе входных значений.
Предложение OVER может следовать за всеми агрегатными функциями, кроме GROUPING или GROUPING_ID. 

Агрегатные функции могут быть использованы в качестве выражений только в следующих случаях: 

	1) список выбора инструкции SELECT (вложенный или внешний запрос);
	2) предложение HAVING.

Список агрегатных функций: 

	AVG, CHECKSUM_AGG, COUNT, COUNT_BIG, GROUPING, GROUPING_ID, MAX, MIN, STDEV, STDEVP, SUM, VAR, VARP

 
## 2.1. Использование функции COUNT

Подсчитать общее количество товаров в таблице Production.Product. Обратите внимание, что в запросе используется агрегатная функция
COUNT(*), но явно не указаны столбцы группировки. Поэтому неявно группируются все строки таблицы Production.Product
и возвращается одно число - количество строк в этой таблице.
 */
SELECT   COUNT(*)
FROM     Production.Product;
GO

-- Предыдущий запрос c явным указанием, что группировка производится по всем полям
SELECT   COUNT(*)
FROM     Production.Product
GROUP BY ();
GO

-- Результат запроса присваивается в переменную @C:
DECLARE @C INT = (
                  SELECT COUNT(*)
                  FROM   Production.Product
                 );
SELECT @C;
GO

-- Подсчитать: 1)  количества строк в таблице Production.Product; 2) количества строк в таблице Production.Product в которых в столбце Color находится не NULL
SELECT COUNT(*), COUNT(Color), COUNT(Class), COUNT(Style), COUNT(Name)
FROM   Production.Product
GO
-- Подсчитать: 1)  количества строк в таблице Production.Product; 2) количества строк в таблице Production.Product в которых в столбце Color находится не NULL; 3) количества уникальных значений цвета (столбец Color), не учитывая значения NULL
SELECT COUNT(*), COUNT(Color), COUNT(DISTINCT Color)
FROM   Production.Product;
GO

-- Вывести количество товаров каждого цвета 
SELECT   Color, COUNT(*) AS [Количество товаров]
FROM     Production.Product
GROUP BY Color
ORDER BY [Количество товаров] DESC;
GO

-- Запрос c ошибкой (в предложении SELECT без агрегатной функции могут быть только те столбцы, которые указаны в предложении GROUP BY.
SELECT   Color, Style, COUNT(*) AS [Количество товаров]
FROM     Production.Product
GROUP BY Color
ORDER BY [Количество товаров];
GO
-- Наоборот можно. Т.е. можно не все поля указанные в предложении GROUP BY возвращать в предложении SELECT. Например, в нижеследующем запросе столбец Style используется в предложении GROUP BY, но не используется в предложении SELECT.
SELECT   Color, Style, COUNT(*) AS [Количество товаров]
FROM     Production.Product
GROUP BY Color, Style
ORDER BY [Количество товаров];
GO
/*
### Порядок выполнения запроса c группировкой

Вывести количество новых товаров за 2008 и 2011 года c разбивкой по цветам и годам (запрос c ошибкой)
*/

SELECT   Color
         , YEAR(SellStartDate) as [Год выпуска]
		 , COUNT(*) AS [Количество товаров]
FROM     Production.Product
WHERE    YEAR(SellStartDate) IN (2008, 2011)
GROUP BY Color, YEAR(SellStartDate)
ORDER BY [Год выпуска], Color;
GO

/*
Порядок выполнения предыдущего запроса:

https://learn.microsoft.com/en-us/sql/t-sql/queries/select-transact-sql
*/

SELECT   /* 4 */ Color, YEAR(SellStartDate) as [Год выпуска], COUNT(*) AS [Количество товаров]
FROM     /* 1 */ Production.Product
WHERE    /* 2 */ YEAR(SellStartDate) IN (2008, 2011)
GROUP BY /* 3 */ Color, [Год выпуска]
ORDER BY /* 5 */ [Год выпуска], Color;
GO

/*
## 2.2. Использование функций Max, Min, Avg

Найти максимальную, минимальную, среднюю цену и количество товаров. При вычислении минимальной и средней цены не учитывать товары c нулевой ценой.
*/
SELECT MAX(ListPrice) AS [Max]
       , MIN(ListPrice) AS [Min]--Минимальная цена ListPrice не должна быть ноль
       , AVG(ListPrice) AS [Avg]--В среднем не должны учитываться товары c нулевой ценой ListPrice
       , COUNT(*) AS [Count]
FROM   Production.Product;
GO

-- В предыдущем запросе минимальная цена ноль, что не совсем правильно. Аналогично некорректно вычисляется средняя цена, т.к. учитываются товары c нулевой ценой.  Изменим запрос, чтобы товары c нулевой ценой (ListPrice) не учитывались:
SELECT MAX(ListPrice) AS [Max]
       , MIN(ListPrice) AS [Min]
       , AVG(ListPrice) AS [Avg]
       , COUNT(*) AS [Count]
FROM   Production.Product--не правильно, [Count] должно быть 504 строки, а не 304.
WHERE  ListPrice>0;
GO

/*
Написанный выше вариант правильно возвращает минимальную цену и среднюю цену, но за счёт использования предложения WHERE уменьшает количество строк, поэтому неправильное значение в последнем столбце.

Правильный вариант запроса для решения задачи, поставленной в этом пункте
*/
SELECT MAX(ListPrice) AS [Max]
       , MIN(NULLIF(ListPrice,0)) AS [Min]
       , AVG(NULLIF(ListPrice,0)) AS [Avg]
       , COUNT(*) AS [Count]
FROM   Production.Product;
GO
/*
## 3. Использование предиката DISTINCT в статистических функциях

       COUNT ( { [ [ ALL | DISTINCT ] expression ] | * } ) 
       Аргументы:
         ALL - применяет агрегатную функцию ко всем значениям. По умолчанию задается параметр ALL.
         DISTINCT - указывает, что функция COUNT возвращает количество уникальных значений, не равных NULL.
         expression - выражение любого типа, за исключением text, image или ntext. 
         * - указывается, что при возврате общего числа строк в таблице необходимо посчитать все строки.
       Функция COUNT(*) не принимает аргументы и не может использоваться c ключевым словом DISTINCT.
         Типы возвращаемых данных:int
       Замечания:
         Функция COUNT(*) возвращает количество элементов в группе. Сюда входят значения NULL и повторяющиеся значения.
         Функция COUNT(ALL expression) оценивает expression для каждой строки в группе и возвращает количество значений, не равных NULL. 
         Функция COUNT(DISTINCT expression) оценивает expression для каждой строки в группе и возвращает количество уникальных значений, не равных NULL. 
       Для возвращаемых значений, больших 2^31-1, функция COUNT формирует сообщение об ошибке. Вместо этого следует использовать COUNT_BIG.


В таблице Production.Product товары 9 цветов и значение NULL: Black, Blue, Grey, Multi, Red, Silver, Silver/Black, White, Yellow и NULL.
В таблице Production.Product товары 3 стилей и значение NULL: M, U, W и NULL.
 */

SELECT   Color
         , COUNT(*) [Количество товаров]
         , COUNT(Style) [Количество товаров, у которых указан стиль]
         , COUNT(DISTINCT Style) [Количество уникальных стилей]
		 , MIN(Style) AS Min_style
		 , MAX(Style) AS Min_style
FROM     Production.Product
GROUP BY Color;
GO

/*
Из результатов запроса, например, видно, что производится 93 товара черного цвета, из которых стиль указан для 71 товара, производятся товары всех трёх стилей. Товаров синего цвета производится 26, из них стиль указан для 25 товаров и это товары только одного стиля (т.е. для двух стилей не производятся товары синего цвета).

Использование агрегатной функции SUM
  */
 
 SELECT *
 FROM   Sales.SalesOrderDetail
 GO
 
 -- Для каждого заказа посчитать стоимость заказа
 SELECT   SalesOrderID, SUM(LineTotal) AS [Сумма заказа]
 FROM     Sales.SalesOrderDetail
 GROUP BY SalesOrderID;
 GO


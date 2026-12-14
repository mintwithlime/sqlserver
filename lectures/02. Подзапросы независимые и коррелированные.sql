/*
# Подзапросы

Язык T-SQL поддерживает вложенные запросы (подзапросы). Подзапросы позволяют ссылаться на результаты одного запроса из другого запроса. Подзапрос может быть использован везде, где разрешены выражения. Запрос SELECT вложенного запроса всегда заключается в круглые скобки.
Вложенные запросы (подзапросы) могут быть независимыми, т. е. независимыми от внешнего запроса, или связанными, т. е. имеющими ссылку на столбец из таблицы во внешнем запросе. Что касается результата вложенного запроса, он может быть скалярным, многозначным или табличным.

## 1.  Независимые подзапросы, возвращающие одно значение

Независимые подзапросы — это вложенные запросы, которые не имеют зависимостей от внешнего запроса. При желании можно выделить внутренний запрос и запустить его независимо. Благодаря этому устранение неполадок при работе c независимыми подзапросами проще, чем при работе со связанными подзапросами. 
Вложенные запросы, которые возвращают единственное значение, или скалярные вложенные запросы, можно использовать там, где предполагается наличие выражения c единственным значением, как например на одной стороне сравнения.
*/

USE AdventureWorks2025;
GO
/*
Из таблицы товары выбрать все товары, стоимость которых совпадает c минимальной ненулевой стоимостью товаров красного цвета.
1 шаг решения. Напишем запрос,  возвращающий минимальную ненулевую стоимостью товаров красного цвета:
*/
SELECT MIN(ListPrice) -- Запрос возвращает одно число: 34,99.
FROM   Production.Product
WHERE  ListPrice > 0 AND Color = 'Red';
GO

-- 2 шаг решения. Напишем запрос, который возвращает все товары стоимостью 34,99.
SELECT * -- Запрос возвращает четыре товара с ценой 34,99.
FROM   Production.Product
WHERE  ListPrice = 34.99;
GO

-- 3 шаг решения. В предыдущем запросе вместо числа 34,99 вставим запрос, который и возвращает это число (минимальную ненулевую стоимостью товаров красного цвета). Обратите внимание, что такой запрос называется вложенным (или подзапросом) и всегда указывается в круглых скобках.                   
SELECT * -- Запрос возвращает четыре товара с ценой 34,99.
FROM   Production.Product
WHERE  ListPrice = (SELECT Min(ListPrice) -- Запрос возвращает одно число: 34,99.
                    FROM   Production.Product
                    WHERE ListPrice>0 AND Color='Red');
GO
/*
## 2.  Независимые подзапросы, возвращающие несколько значений в виде столбца 
Подзапрос также может возвращать несколько значений в виде столбца. Такой подзапрос можно использовать там, где ожидается многозначный результат, например, при использовании предиката IN.

Выбрать из таблицы Purchasing.ProductVendor товары, которые поставлялись поставщиками с кредитным рейтингом 4 и 5.
*/
 SELECT *
 FROM   Purchasing.ProductVendor
 WHERE  BusinessEntityID IN  (SELECT BusinessEntityID
                             FROM Purchasing.Vendor
                             WHERE CreditRating IN (4, 5));
GO
 /*
 ## 3. Коррелированные (связанные) подзапросы 
Коррелированные (связанные) подзапросы — это подзапросы, в которых внутренний запрос имеет ссылку на столбец таблицы во внешнем запросе. Их использование несколько сложнее по сравнению c независимыми подзапросами, поскольку невозможно просто выделить внутреннюю часть и запустить ее отдельно.

Для каждого продавца из таблицы  Purchasing.Vendor вывести его код, название и максимальную и минимальную цену последней поставки из связанной таблицы Purchasing.ProductVendor.
*/

SELECT BusinessEntityID
       , NAME
       , (SELECT MIN(LastReceiptCost)
          FROM   Purchasing.ProductVendor
          WHERE  BusinessEntityID = Vendor.BusinessEntityID) AS [Минимальная цена]
       --, (SELECT MAX(PV.LastReceiptCost)
       --   FROM   Purchasing.ProductVendor AS PV
       --   WHERE  PV.BusinessEntityID=V.BusinessEntityID) AS [Максимальная цена]
FROM   Purchasing.Vendor
GO

-- Тот же запрос через JOIN
SELECT   V.BusinessEntityID
         , V.NAME
         , MIN(PV.LastReceiptCost) AS [Минимальная цена]
         --, MAX(PV.LastReceiptCost) AS [Максимальная цена]
FROM     Purchasing.ProductVendor AS PV 
         RIGHT OUTER JOIN  Purchasing.Vendor AS V ON PV.BusinessEntityID=V.BusinessEntityID
GROUP BY V.BusinessEntityID, V.NAME;
GO

-- Пусть из таблицы Production.Product; нужно возвратить товары, имеющие минимальную ненулевую цену за единицу товара в каждом классе товаров (Class).
SELECT   P.ProductID, P.Name, P.Class, P.ListPrice
FROM     Production.Product AS P
WHERE    P.ListPrice IN (SELECT MIN(P2.ListPrice)
                         FROM Production.Product AS P2
                         WHERE (P2.Class=P.Class 
                                OR (P2.Class IS NULL AND P.Class IS NULL)) 
                          AND P2.ListPrice>0)
ORDER BY P.Class;
GO

-- Пусть из таблицы Production.Product нужно возвратить товары, имеющие максимальную цену за единицу товара в каждом классе товаров (Class). Вывести сначала класс H - High, затем M - Medium и затем L - Low.  
SELECT   P.ProductID, P.Name, P.Class, P.ListPrice
FROM     Production.Product AS P
WHERE    P.ListPrice IN (SELECT MAX(P2.ListPrice)
                         FROM Production.Product AS P2
                         WHERE (P2.Class=P.Class OR (P2.Class IS NULL AND P.Class IS NULL)) AND P2.ListPrice>0)
ORDER BY CASE P.Class
              WHEN 'H' THEN 1
              WHEN 'M' THEN 2
              WHEN 'L' THEN 3   
			  ELSE 4
         END;
GO
/*
Обратите внимание, что внутренний и внешний запросы ссылаются на разные экземпляры одной и той же таблицы Production.Product. Чтобы подзапрос мог различать их, разным экземплярам надо назначить различные псевдонимы.    
    
Для иллюстрации работы C подзапросами рассмотрим ещё один пример.    
Какие способы доставки использовались в заказах 01.10.2011?
Используем предикат Exists. Предикат EXISTS принимает подзапрос на вход и возвращает значение "истина", когда подзапрос возвращает хотя бы одну строку, в противном случае — "ложь".
Как предикат, EXISTS не обязан возвращать результирующий набор, он возвращает значение "истина" или "ложь" в зависимости от того, возвращает ли подзапрос какие-либо строки. По этой причине оптимизатор запросов SQL Server игнорирует список SELECT в подзапросе.
*/
 SELECT *
 FROM   Purchasing.ShipMethod AS SM
 WHERE  EXISTS (SELECT 1
                FROM   Sales.SalesOrderHeader AS SOH
                WHERE  SOH.ShipMethodID=SM.ShipMethodID 
                       AND (SOH.OrderDate >='20111001' 
                            AND SOH.OrderDate <'20111002'));
 GO   

-- Тот же результат можно получить используя предикат ANY               
 SELECT *
 FROM   Purchasing.ShipMethod AS SM
 WHERE  SM.ShipMethodID = ANY (SELECT SOH.ShipMethodID
                               FROM   Sales.SalesOrderHeader AS SOH
                               WHERE  SOH.ShipMethodID=SM.ShipMethodID 
                                      AND (SOH.OrderDate >='20111001' 
                                           AND SOH.OrderDate <'20111002'));
GO

-- Тот же результат можно получить используя предикат IN               
 SELECT *
 FROM   Purchasing.ShipMethod AS SM
 WHERE  SM.ShipMethodID IN (SELECT SOH.ShipMethodID
                            FROM    Sales.SalesOrderHeader AS SOH
                            WHERE   SOH.ShipMethodID=SM.ShipMethodID 
                                    AND (SOH.OrderDate >='20111001' 
                                         AND SOH.OrderDate <'20111002'));
GO

-- Тот же результат можно получить используя запрос c соединением вместо подзапросов                           
 SELECT DISTINCT SM.*
 FROM   Purchasing.ShipMethod AS SM 
        INNER JOIN Sales.SalesOrderHeader AS SOH ON SOH.ShipMethodID=SM.ShipMethodID
 WHERE  SOH.OrderDate >='20111001' 
        AND SOH.OrderDate <'20111002';
 GO     
-- Конец лекции 28.11.2025 3 курс, 1, 3, 10 группы
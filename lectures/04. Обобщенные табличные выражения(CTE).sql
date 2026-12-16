/*
# Обобщенные табличные выражения

Обобщенное табличное выражение (common table expression, CTE) подобно производной таблице в том смысле,
что это именованное табличное выражение, видимое только инструкции, которая его определяет. Так же как
запрос к производной таблице, запрос к CTE включает три основных части:
	1) внутренний запрос;
	2) имя, которое присваивается запросу и его столбцам;
	3) внешний запрос.

Однако в случае CTE, отличается расположение этих трех частей. Для производных таблиц внутренний запрос
появляется в предложении FROM внешнего запроса, т. е. один запрос в середине другого. В случае CTE,
сначала вы даете имя CTE, потом задаете внутренний запрос и затем внешний запрос. Это — более модульный подход.

	WITH <CTE_name>
	AS ( <внутренний_запрос> )
	<внешний_запрос>;

Постановка задачи:
Из таблицы Sales.SalesOrderDetail для каждого заказа вывести две строки с самыми дорогими товарами, указав их цену и название.
Решим последнюю задачу C использованием CTE:
*/
USE AdventureWorks2025;
GO

-- Из таблицы Sales.SalesOrderDetail для каждого заказа вывести две строки с самыми дорогими товарами, указав их цену и название.
;
WITH CTE_Desc AS 
(
 SELECT  ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice DESC, SOD.SalesOrderDetailID) AS [Номер строки]
         , SOD.SalesOrderID
         , P.Name
         , SOD.UnitPrice
 FROM    Sales.SalesOrderDetail AS SOD 
         INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
)
SELECT  SalesOrderID, Name, UnitPrice
FROM     CTE_Desc	  
WHERE   [Номер строки] <= 2;
GO

-- Возможен вариант, когда имена столбцам присваиваются после имени CTE:
;WITH CTE_Desc([Номер строки], SalesOrderID, Name, UnitPrice) AS 
(
 SELECT  ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice DESC, SOD.SalesOrderDetailID)
         , SOD.SalesOrderID
         , P.Name
         , SOD.UnitPrice
 FROM    Sales.SalesOrderDetail AS SOD INNER JOIN 
         Production.Product AS P ON SOD.ProductID=P.ProductID
)
SELECT  SalesOrderID, Name, UnitPrice
FROM    CTE_Desc	  
WHERE   [Номер строки] <= 2;	
GO

-- Пусть требуется найти самый дорогой и самый дешёвый товар в каждом заказе:
;WITH T1 AS 
(
 SELECT  ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice DESC, SOD.SalesOrderDetailID) AS [Номер строки DESC UnitPrice]
         , ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice ASC, SOD.SalesOrderDetailID) AS [Номер строки ASC UnitPrice]
         , SOD.SalesOrderID
         , P.Name
         , SOD.UnitPrice
 FROM    Sales.SalesOrderDetail AS SOD 
         INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
)
SELECT   SalesOrderID, Name, UnitPrice
FROM     T1	  
WHERE    [Номер строки DESC UnitPrice] = 1 OR [Номер строки ASC UnitPrice] = 1

GO
-- Конец лекции 19.11.2025 2 курс, 2, 6, 9 группы
-- Можно объявить несколько CTE
;WITH T1 AS 
(
 SELECT  ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice DESC, SOD.SalesOrderDetailID) AS [Номер строки]
         , SOD.SalesOrderID
         , P.Name
         , SOD.UnitPrice
 FROM    Sales.SalesOrderDetail AS SOD 
         INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
), T2 AS 
(
 SELECT  ROW_NUMBER() OVER (PARTITION BY SOD.SalesOrderID ORDER BY SOD.UnitPrice ASC, SOD.SalesOrderDetailID) AS [Номер строки]
         , SOD.SalesOrderID
         , P.Name
         , SOD.UnitPrice
 FROM    Sales.SalesOrderDetail AS SOD 
         INNER JOIN Production.Product AS P ON SOD.ProductID=P.ProductID
)
SELECT   SalesOrderID, Name, UnitPrice
FROM     T1	  
WHERE    [Номер строки] = 1
 UNION 
SELECT   SalesOrderID, Name, UnitPrice
FROM     T2	  
WHERE    [Номер строки] = 1
ORDER BY SalesOrderID, UnitPrice;
-- Конец лекции 3 курс 1, 3, 10 группы 12.12.2025 + рекурсивное CTE
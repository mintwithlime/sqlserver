--# Встроенные табличные функции

USE [AdventureWorks2025];
GO

SELECT *
FROM Production.Product
GO

/*
Что касается встроенных табличных функций, они в принципе очень похожи на представления;
но, как уже упоминалось, они поддерживают входные параметры. Так что если вам нужно определить нечто,
подобное представлению C параметрами, более всего для этого подходит встроенная табличная функция.

Например пусть требуется выбрать из таблицы Production.Product информацию о товарах определённого цвета, передаваемого как параметр
*/

DROP FUNCTION IF EXISTS funProductByColor;
GO

CREATE FUNCTION funProductByColor(@Color AS NVARCHAR(15)) 
RETURNS TABLE AS
RETURN
   SELECT Name, Weight, ListPrice, Color
   FROM   Production.Product
   WHERE  Color = @Color;
 GO
  
 -- Заметьте, заголовок присваивает функции имя (funProductByColor), определяет входной параметр (@Color AS NVARCHAR(15)) и указывает, что функция возвращает табличный результат (определенный возвращаемым запросом). Функция затем использует предложение RETURN, возвращающее результат запроса о товаре указанного цвета. При вызове этой функции вы передаете необходимый цвет, как показано в следующем примере:

SELECT *
FROM   funProductByColor('Red') ; 
GO

SELECT *
FROM   funProductByColor('Silver')
WHERE  ListPrice > 0 ; 
GO

SELECT 'Black' AS Цвет, AVG(ListPrice) AS [Средняя цена], COUNT(*) [Количество товаров]
FROM   funProductByColor('Black')
WHERE  ListPrice > 0 
 UNION
SELECT 'White' AS Цвет, AVG(ListPrice) AS [Средняя цена], COUNT(*) [Количество товаров]
FROM   funProductByColor('White')
WHERE  ListPrice > 0  
GO

/*
В таблице Production.Product товары 10 цветов, включая значение NULL: Black, Blue, Grey, Multi, Red, Silver, Silver/Black, White, Yellow, NULL.

Следующий пример взят из справки SQL Server
В следующем примере продемонстрировано создание встроенной функции C табличным значением. Для каждого из товаров, которые продаются в магазине, она возвращает три столбца ProductID, Name и статистику по магазину — Total . 
*/
  IF OBJECT_ID (N'Sales.funSalesByStore', N'IF') IS NOT NULL
     DROP FUNCTION Sales.funSalesByStore;
  GO
  CREATE FUNCTION Sales.funSalesByStore (@storeid int)
  RETURNS TABLE AS
  RETURN 
     (
      SELECT   P.ProductID, P.Name, SUM(SD.LineTotal) AS 'Total'
      FROM     Production.Product AS P INNER JOIN 
               Sales.SalesOrderDetail AS SD ON SD.ProductID = P.ProductID INNER JOIN 
               Sales.SalesOrderHeader AS SH ON SH.SalesOrderID = SD.SalesOrderID INNER JOIN 
               Sales.Customer AS C ON SH.CustomerID = C.CustomerID
      WHERE    C.StoreID = @storeid
      GROUP BY P.ProductID, P.Name
     );
  GO
  
  SELECT * FROM Sales.funSalesByStore (602);
  SELECT * FROM Sales.funSalesByStore (292);
  SELECT * FROM Sales.funSalesByStore (1994);
  
/*
***********************************
      SELECT Distinct StoreID
      FROM Sales.Customer
      WHERE StoreID IS  NOT NULL
      ORDER BY StoreID;
 *********************************** 
*/
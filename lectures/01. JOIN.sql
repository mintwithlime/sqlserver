 /*
 # Соединения таблиц

 ## 0. Основные типы соединения таблиц в предложении FROM
*/
USE master;

DROP DATABASE IF EXISTS Test_Join;

CREATE DATABASE Test_Join;
GO

USE Test_Join;
GO

CREATE TABLE Клиенты
(
 ID_клиента  INT PRIMARY KEY,
 Фамилия  NVARCHAR(50)	
);
GO

INSERT INTO Клиенты(ID_клиента, Фамилия)	
VALUES  (1, N'Иванов')
        , (2, N'Петров')
        , (3, N'Сидоров')
        , (4, N'Козлов');
GO

CREATE TABLE Заказы
(
 ID_заказа  INT PRIMARY KEY,
 ID_клиента  INT,
 Сумма  MONEY,
 [Дата заказа]  DATE	
);
GO

INSERT INTO Заказы(ID_заказа, ID_клиента, Сумма, [Дата заказа])	 
VALUES (1, 4 , 250, '20160308')
       , (2, 10, 120, '20160629')
       , (3, 4, 73, '20160812')
       , (4, 2, 340, '20161231')
       , (5, 4, 220, '20161231');

SELECT * FROM Клиенты; -- Запрос возвращает 4 строки

SELECT * FROM Заказы; -- Запрос возвращает 5 строк
;
GO

--### Перекрестное соединение (декартово произведение) CROSS JOIN

SELECT *
FROM  Клиенты, Заказы;
GO

SELECT *
FROM Клиенты -- Запрос возвращает 20 строк
     CROSS JOIN Заказы; 
GO
--### INNER JOIN
SELECT * 
FROM Клиенты AS K -- Запрос возвращает 4 строки
     INNER JOIN Заказы AS Z ON K.ID_клиента = Z.ID_клиента; 
GO

SELECT * 
FROM   Клиенты AS K
       , Заказы AS Z 
WHERE  K.ID_клиента = Z.ID_клиента; 
GO

--### Внешние соединения (LEFT JOIN, RIGHT JOIN, FULL JOIN)

SELECT K.*, Z.*
FROM Клиенты AS K -- Запрос возвращает 6 строк
     LEFT OUTER JOIN Заказы AS Z ON K.ID_клиента = Z.ID_клиента; 
GO

SELECT K.*, Z.*
FROM Заказы AS Z -- Запрос возвращает 6 строк
     RIGHT OUTER JOIN  Клиенты AS K ON K.ID_клиента = Z.ID_клиента; 

SELECT * 
FROM Клиенты AS K -- Запрос возвращает 5 строк
     RIGHT OUTER JOIN Заказы AS Z ON K.ID_клиента = Z.ID_клиента; 
GO

SELECT * 
FROM Клиенты AS K  -- Запрос возвращает 7 строк
     FULL OUTER JOIN Заказы AS Z ON K.ID_клиента=Z.ID_клиента;

USE MASTER;
GO
DROP DATABASE Test_Join;
GO

USE AdventureWorks2025;
GO

SELECT * -- 104 строки
FROM   Purchasing.Vendor;

SELECT * -- 504 строки
FROM   Production.Product;

SELECT * -- 460 строк
FROM   Purchasing.ProductVendor;
GO
/*
http://elsasoft.com/samples/ReportServer_adventureworks/SqlServer.SPRING.KATMAI.AdventureWorks2008/table_PurchasingVendor.htm
http://elsasoft.com/samples/ReportServer_adventureworks/SqlServer.SPRING.KATMAI.AdventureWorks2008/table_ProductionProduct.htm
http://elsasoft.com/samples/ReportServer_adventureworks/SqlServer.SPRING.KATMAI.AdventureWorks2008/table_PurchasingProductVendor.htm

## 1. Перекрестное соединение (декартово произведение) CROSS JOIN
*/
SELECT * -- 104*460=47840 строк
FROM   Purchasing.Vendor CROSS JOIN Purchasing.ProductVendor
GO

-- Добавим к предыдущему запросу CROSS JOIN предложение WHERE, получим внутреннее соединение (INNER JOIN):
SELECT * -- 460 строк
FROM   Purchasing.Vendor, Purchasing.ProductVendor
WHERE  Purchasing.Vendor.BusinessEntityID = Purchasing.ProductVendor.BusinessEntityID;
GO

-- Предыдущий запрос c использованием INNER JOIN (сравнить планы запросов).
SELECT * -- 460 строк
FROM   Purchasing.Vendor 
       INNER JOIN Purchasing.ProductVendor
               ON Purchasing.Vendor.BusinessEntityID = Purchasing.ProductVendor.BusinessEntityID;
GO

-- Использование псевдонимов таблиц
SELECT * -- 460 строк
FROM   Purchasing.Vendor AS V 
       CROSS JOIN Purchasing.ProductVendor AS PV
WHERE  V.BusinessEntityID = PV.BusinessEntityID;
GO

-- Предыдущий запрос c использованием INNER JOIN.
SELECT * -- 460 строк
FROM   Purchasing.Vendor AS V 
       INNER JOIN Purchasing.ProductVendor AS PV 
               ON V.BusinessEntityID = PV.BusinessEntityID;
GO

/*
## 2. Внутреннее соединение INNER JOIN
Указывает, что возвращаются все совпадающие пары строк. При кратком написании внутреннего соединения можно опускапть ключевое слово INNER.

Для каждого поставщика вывести его кредитный рейтинг и общее количество видов товаров, которые он поставлял или поставляет 
*/
SELECT    V.Name
          , V.CreditRating
          , COUNT(DISTINCT PV.ProductID) AS Количество --86 строк
FROM      Purchasing.Vendor as V 
          INNER JOIN Purchasing.ProductVendor AS PV 
                  ON V.BusinessEntityID = PV.BusinessEntityID
GROUP BY  V.Name, V.CreditRating
GO

-- Конец лекции 05.11.2025 2 курс 2, 6, 9  группы
/*
## 3. Внешние соединения LEFT OUTER JOIN и RIGHT OUTER JOIN

С помощью внешнего соединения можно запросить сохранение всех строк из одной или обеих сторон соединения без учета того, имеются ли соответствующие строки в другой стороне. Это осуществляется c помощью предиката ON.

Ключевые слова LEFT OUTER JOIN (или кратко LEFT JOIN) используются, чтобы сохранить левую таблицу. Такое соединение возвращает то же самое, что обычно возвращает внутреннее соединение, т. е. совпадения (назовем их внутренними строками). Кроме этого, соединение также возвращает строки из левой части, которые не имеют совпадений в правой таблице (назовем их внешними строками) со значениями NULL в качестве заполнителей в правой таблице.

 */

SELECT   V.Name
         , V.CreditRating
         , COUNT(DISTINCT PV.ProductID) AS Количество -- 104 строки 
FROM     Purchasing.Vendor  as V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
                      ON V.BusinessEntityID = PV.BusinessEntityID
GROUP BY V.Name, V.CreditRating;
GO

-- Конец лекции 14.11.2025 3 курс 1, 3, 10 группы

/*
Так же как левое внешнее соединение можно использовать для сохранения левой стороны, правое внешнее соединение можно использовать для сохранения правой стороны. Для этого надо указать ключевые слова RIGHT OUTER JOIN (или кратко RIGHT JOIN). 
 */

SELECT    V.Name
          , V.CreditRating
          , COUNT(PV.ProductID) AS Количество  -- 104 строки 
FROM      Purchasing.ProductVendor AS PV 
          RIGHT OUTER JOIN Purchasing.Vendor as V 
                        ON V.BusinessEntityID = PV.BusinessEntityID
GROUP BY  V.Name, V.CreditRating;
GO

/*
## 4. Самообъединение таблиц

Взять базу [Northwind] (таблицу [Employees]) и вывести код сотрудника, ФИО сотрудника, должность сотрудника, код руководителя, ФИО руководителя и должность руководителя.
*/
SELECT *
FROM   Northwind.dbo.Employees
GO

-- Расмотрим запрос c внутренним самообъединением двух экземпляров таблицы Northwind.dbo.Employees
SELECT Сотрудник.EmployeeID AS [Код сотрудника] 
       , Сотрудник.FirstName + ' '+ Сотрудник.LastName AS [ФИО сотрудника]
       , Сотрудник.Title AS [Должность сотрудника]
       , Сотрудник.ReportsTo AS [Код руководителя] 
       , Руководитель.FirstName + ' '+ Руководитель.LastName AS [ФИО руководителя]
       , Руководитель.Title AS [Должность руководителя]
FROM   Northwind.dbo.Employees AS Сотрудник 
       INNER JOIN Northwind.dbo.Employees AS Руководитель 
              ON Сотрудник.ReportsTo = Руководитель.EmployeeID;
GO
/*       
Предыдущий запрос возвращает 8 строк, но в таблице Northwind.dbo.Employees 9 сотрудников. Не выводится информация по вице-президенту по продажам Andrew Fuller, потому что у него нет руководителя.
Чтобы увидеть все 9 строк заменим INNER JOIN на LEFT JOIN:
*/

SELECT Сотрудник.EmployeeID [Код сотрудника] 
       , Сотрудник.FirstName + ' '+ Сотрудник.LastName AS [ФИО сотрудника]
       , Сотрудник.Title AS [Должность сотрудника]
       , Сотрудник.ReportsTo AS [Код руководителя] 
       , Руководитель.FirstName + ' '+ Руководитель.LastName AS [ФИО руководителя]
       , Руководитель.Title AS [Должность руководителя]
FROM   Northwind.dbo.Employees AS Сотрудник 
       LEFT JOIN Northwind.dbo.Employees AS Руководитель 
              ON Сотрудник.ReportsTo = Руководитель.EmployeeID;   
GO
  
/*
## 5. Отличия в использовании предложений ON и WHERE

**Случай 1**
Для всех поставщиков вывести: кредитный рейтинг и общее количество видов товаров с последней поставленной ценой более 50.
 Условие LastReceiptCost > 50 проверяется в предложении WHERE. 
*/

SELECT   V.Name, V.CreditRating, COUNT(DISTINCT PV.ProductID) AS [Количество видов товаров c последней поставленной ценой более 50] 
FROM     Purchasing.Vendor  AS V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
                      ON V.BusinessEntityID = PV.BusinessEntityID 
WHERE    PV.LastReceiptCost > 50
GROUP BY V.Name, V.CreditRating;
GO

-- Условие LastReceiptCost > 50 проверяется при соединении таблиц в конструкции ON.
SELECT   V.Name, V.CreditRating, COUNT(DISTINCT PV.ProductID) AS [Количество видов товаров c последней поставленной ценой более 50] 
FROM     Purchasing.Vendor  AS V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
                      ON V.BusinessEntityID=PV.BusinessEntityID 
                         AND PV.LastReceiptCost > 50 
GROUP BY V.Name, V.CreditRating;
GO

/*
**Случай 2**
Для действующих поставщиков (в таблице Purchasing.Vendor значение ActiveFlag = 1) вывести его кредитный рейтинг и общее количество видов товаров, которые он поставляет.


*/
--  Условие ActiveFlag=1 проверяется в соединении таблиц в ON. 
SELECT   V.Name
         , V.CreditRating
		 , V.ActiveFlag
		 , COUNT(PV.ProductID) AS [Количество]  
FROM     Purchasing.Vendor  as V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
		              ON V.BusinessEntityID = PV.BusinessEntityID 
                         AND V.ActiveFlag = 1
GROUP BY V.Name, V.CreditRating, V.ActiveFlag;
GO

-- Отбор действующих поставщиков проверяется в предложении WHERE:
SELECT   V.Name
        , V.CreditRating
		, V.ActiveFlag
		, COUNT(PV.ProductID) AS [Количество] 
FROM     Purchasing.Vendor  as V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
		              ON V.BusinessEntityID=PV.BusinessEntityID 
WHERE    V.ActiveFlag = 1 
GROUP BY V.Name, V.CreditRating, V.ActiveFlag;
GO

/*
Важно понимать, что в случае внешнего соединения предложения ON и WHERE играют разные роли и поэтому не являются взаимозаменяемыми. Предложение WHERE играет роль фильтра — а именно, оно сохраняет строки, дающие значение "истина", и отбрасывает строки, дающие значение "ложь" или "неизвестно".  Однако предложение ON не является просто фильтром, напротив, его основная задача — сопоставление данных. Иными словами, строка из сохраненной стороны будет возвращена независимо от того, найдет предикат ON совпадение или нет. Таким образом, предикат ON только определяет, какие строки из несохраненной стороны совпадают со строками в сохраненной таблице, но не определяет, возвращать эти строки или нет.
По отношению к сохраненной стороне соединения, предложение ON не является конечным; конечным будет предложение WHERE. Поэтому если вы сомневаетесь, указывать предикат в предложении ON или WHERE, задайте себе вопрос: для чего будет использоваться предикат — для фильтрации или сопоставления? Будет ли он конечным или нет?

## 6. Полное внешнее соединение (FULL OUTER JOIN).

 Язык T-SQL также поддерживает полное внешнее соединение (FULL OUTER JOIN или кратко FULL JOIN), которое сохраняет обе стороны.
 Полное внешнее соединение возвращает внутренние строки, которые обычно возвращаются внутренним соединением, плюс строки слева, которые не имеют совпадений в правой стороне, со значениями NULL в качестве заполнителей c правой стороны, плюс строки справа, которые не имеют совпадений в левой стороне, со значениями NULL в качестве заполнителей c левой стороны.

## 7. Соединение трёх и более таблиц

Важно помнить, что в языке T-SQL соединение в принципе имеет место между двумя таблицами в каждый момент времени. Запрос c несколькими соединениями оценивает соединения слева направо. Таким образом, результат одного запроса используется в качестве левого входа для следующего соединения. Если вы не разберетесь в этом, то можете столкнуться c логическими ошибками, особенно если присутствуют внешние соединения (в случае внутренних и перекрестных соединений порядок не может влиять на результат).

Для каждого поставщика выбрать его код (BusinessEntityID), название поставщика (Name) (оба поля из таблицы Purchasing.Vendor) и коды и названия поставляемых им товаров (поля ProductID и Name из таблицы Production.Product).
Попробуем использовать внутренне соединение трёх таблиц.   
 */
 
 SELECT   V.BusinessEntityID AS [Код поставщика]
         , V.Name AS [Название поставщика]
         , P.ProductID AS [Код товара]
         , P.Name AS [Название товара]
FROM     Purchasing.Vendor AS V 
         INNER JOIN Purchasing.ProductVendor AS PV 
                 ON V.BusinessEntityID = PV.BusinessEntityID 
         INNER JOIN Production.Product AS P 
                 ON PV.ProductID = P.ProductID -- Запрос возвращает 460 строк
ORDER BY V.BusinessEntityID;
GO
/*
Очевидно, что запрос не возвращает тех поставщиков, для которых пока ещё нет записей в таблице Purchasing.ProductVendor
Казалось бы, надо просто заменить INNER JOIN в первом соединении на LEFT OUTER JOIN.
*/

SELECT   V.BusinessEntityID AS [Код поставщика]
        , V.Name AS [Название поставщика]
        , P.ProductID AS [Код товара]
        , P.Name AS [Название товара]
FROM     Purchasing.Vendor AS V 
         LEFT OUTER JOIN Purchasing.ProductVendor AS PV 
                      ON V.BusinessEntityID = PV.BusinessEntityID 
         INNER JOIN Production.Product AS P 
                 ON PV.ProductID = P.ProductID -- Запрос возвращает 460 строк
ORDER BY [Код поставщика];
GO

/*
В итоговом результате опять нет тех поставщиков, для которых пока ещё нет записей в таблице Purchasing.ProductVendor.
__Объяснить почему потерялись эти поставщики.__

Расставим скобки. Получим правильный результат.
*/

SELECT   V.BusinessEntityID AS [Код поставщика]
         , V.Name AS [Название поставщика]
         , P.ProductID AS [Код товара]
         , P.Name AS [Название товара]
FROM     Purchasing.Vendor AS V 
         LEFT JOIN (Purchasing.ProductVendor AS VP 
         INNER JOIN Production.Product AS P 
                 ON VP.ProductID = P.ProductID) 
                 ON V.BusinessEntityID = VP.BusinessEntityID  -- Запрос возвращает 478 строк
ORDER BY [Код поставщика];
GO 

-- Можно вместо скобок соединить таблицы в другом порядке: сначала INNER JOIN (для таблиц Purchasing.ProductVendor и Production.Product), затем RIGHT OUTER JOIN для полученной таблицы и Purchasing.Vendor.
SELECT   V.BusinessEntityID AS [Код поставщика]
         , V.Name AS [Название поставщика]
         , P.ProductID AS [Код товара]
         , P.Name AS [Название товара]
FROM     Production.Product AS P 
         INNER JOIN Purchasing.ProductVendor AS PV 
                 ON P.ProductID = PV.ProductID 
         RIGHT JOIN Purchasing.Vendor AS V 
                 ON PV.BusinessEntityID = V.BusinessEntityID -- Запрос возвращает 478 строк
ORDER BY [Код поставщика];
GO 

-- Обратите внимание, что если использовать только внутренние соединения, то не будет ни каких проблем.

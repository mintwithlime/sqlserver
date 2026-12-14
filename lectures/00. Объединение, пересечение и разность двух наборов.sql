--# Объединение, пересечение и разность двух наборов (UNION, EXCEPT, INTERSECT)

USE master;
GO

DROP DATABASE IF EXISTS Test;
GO

CREATE DATABASE Test;
GO
USE Test;
GO

CREATE TABLE A (X INT);
CREATE TABLE B (X INT);
GO

INSERT A VALUES (1), (2), (2), (3), (4); 
INSERT B VALUES (3), (4), (4), (5), (7); 

SELECT X AS A FROM A;
SELECT X AS B FROM B;
GO
/*
## UNION ALL и UNION

UNION ALL  — объединяет в результирующий набор все строки. Это относится и к дублирующимся строкам.
Если ключевое слово ALL не указано, т.е. если выполняется оператор UNION, то дубликаты строк удаляются.
Основные правила объединения результирующих наборов двух запросов c помощью операции UNION (UNION ALL): 
  - Количество и порядок столбцов должны быть одинаковыми во всех запросах.
  - Типы данных должны быть совестимыми.
*/
  
-- Объединение двух наборов c дублями.  A = {1, 2, 2, 3, 4}, B = {3, 4, 4, 5, 7}. 
SELECT X --AS [A union all B] 
FROM A
 UNION ALL
SELECT X
FROM B;
GO

-- Объединение двух наборов  (множеств) без дублей. A = {1, 2, 2, 3, 4}, B = {3, 4, 4, 5, 7}. 
SELECT X --AS [A union B] 
FROM A
 UNION
SELECT X
FROM B;
GO

/*
## EXCEPT

Оператор EXCEPT возвращает все различные значения, из запроса, указанного слева от оператора EXCEPT, и отсутствующие в результатах выполнения правого запроса.

Разность наборов (множеств) А и В. A = {1, 2, 2, 3, 4}, B = {3, 4, 4, 5, 7}. 
*/
SELECT X AS [A except B] 
FROM A
 EXCEPT
SELECT X 
FROM B;
GO

-- Разность наборов  (множеств) В и А. Обратите внимание что А/В <> B/A. A = {1, 2, 2, 3, 4}, B = {3, 4, 4, 5, 7}. 
SELECT X AS [B except A] 
FROM B
 EXCEPT
SELECT X 
FROM A;
GO

/*
## INTERSECT

INTERSECT — возвращает все различные значения, входящие в результаты выполнения запросов, указанных как слева, так и справа от оператора INTERSECT.

Пересечение двух наборов (множеств). A = {1, 2, 2, 3, 4}, B = {3, 4, 4, 5, 7}. 
*/
SELECT X AS [A intersect B]
FROM A
	INTERSECT
SELECT X AS B 
FROM B;
GO

 
USE [master]
GO
DROP DATABASE Test; 
GO


USE [AdventureWorks2025];
GO

/*
Разность наборов.
Какие поставщики из таблицы Purchasing.Vendor не имеют ни одного поставленного товара в таблице Purchasing.ProductVendor? 
*/
SELECT BusinessEntityID -- 104 уникальных строки
FROM   Purchasing.Vendor   
EXCEPT -- разность 104-86=18 (строк)
SELECT BusinessEntityID -- 86 уникальных строк (если добавить DISTINCT)
FROM   Purchasing.ProductVendor;
GO   

--Можно найти разность множеств и без оператора EXCEPT. Например, предыдущую задачу можно решить так: 
SELECT Id_V AS BusinessEntityID
FROM (
		SELECT V.BusinessEntityID AS Id_V, PV.BusinessEntityID AS	Id_PV
		FROM   Purchasing.Vendor AS V LEFT OUTER JOIN 
			   Purchasing.ProductVendor AS PV ON V.BusinessEntityID = PV.BusinessEntityID
     ) AS T
WHERE    Id_PV IS NULL


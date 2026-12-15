/*
# 1. Самодокументированность баз данных в СУБД MS SQL Server
Определяем имя локального сервера, на котором работает SQL Server, все зарегистрированные сервера и доступные базы данных н
а локальном сервере
*/
SELECT @@SERVERNAME AS [Имя локального сервера, на котором работает SQL Server];

--Все зарегистрированные связанные сервера, удаленные сервера, локальные сервера
SELECT * 
FROM sys.servers;
/*
Создание связанного сервера PostgreSQL
1. Скачайте установщик Windows для последней версии драйвера ODBC PostgreSQL и установите драйвер.
https://www.postgresql.org/ftp/odbc/releases/
пример https://www.sqlshack.com/configure-odbc-drivers-for-postgresql/
2. Настройте драйвер с использованием системного DSN
Чтобы настроить источник данных ODBC для базы данных PostgreSQL, откройте Источник данных ODBC (64–бит) 🡪 Нажмите вкладку Системный DSN 🡪 Нажмите Добавить.
Далее смотри файл: 
Настройка связанного сервера PostgreSQL в SQL Server Management Studio.docx 
*/
--Все базы данных на SQL Server
SELECT * 
FROM sys.databases; 

--Узнать имя текущей базы данных
SELECT DB_NAME() AS [Текущая база];
GO 

/* 
# 2. Предложение SELECT инструкции SELECT
*/

-- Сменим контекст базы данных
USE AdventureWorks2025;

--Проверим имя текущей базы данных
SELECT DB_NAME() AS [Текущая база];

GO

--Список всех таблиц в базе данных AdventureWorks2025
SELECT * 
FROM sys.tables;
GO
/*
## 2.1. Выбор всех столбцов таблицы
Выбрать все поля из таблицы Production.Product 

Следующий запрос возвращает ошибку, т.к. не указана схема.
*/
SELECT * 
FROM Product;
GO 

--Узнаём имя схемы (см. строку 17 результата)
SELECT schema_id
       , SCHEMA_NAME(schema_id) AS Схема
       , [name] AS Таблица 
FROM sys.tables; 
GO

-- Или можно узнать имя схемы из другого представления

SELECT    *
FROM      INFORMATION_SCHEMA.TABLES
WHERE     TABLE_TYPE = 'BASE TABLE'
ORDER BY  TABLE_NAME -- TABLE_SCHEMA -- 
GO

-- Запрос c использованием двухкомпонентного имени ([Имя схемы].[Имя таблицы]) работает корректно и возвращает 504 строки.
SELECT * 
FROM Production.Product; 
GO     
/*
Сменим контекст базы данных на базу master и попробуем выполнить предыдущий запрос c использованием двухкомпонентного имени ([Имя схемы].[Имя таблицы])
Запрос не работает, т.к. в базе данных master нет ни схемы Production, ни таблицы Product.
*/
USE [master];
SELECT DB_NAME() AS [Текущая база];
SELECT * 
FROM   Production.Product;
GO     

-- Из базы данных master можно запросить данные из таблицы из другой базы данных, используя трёхкомпонентное имя

SELECT * 
FROM AdventureWorks2025.Production.Product;
GO
 
SELECT * 
FROM [sql-ex].dbo.Product;

SELECT @@SERVERNAME;
GO

/*
В моём случае запрос SELECT @@SERVERNAME вернул имя HP\HP, которое и будет использоваться в двух последующих запросах
Если в имени SQL Server есть, например, пробелы, слеш и др., то нужно имя сервера заключать в ограничители (квадратные скобки или двойные кавычки)
*/

SELECT * 
FROM   [HP\HP].[AdventureWorks2025].[Production].[Product];
GO
/*
SELECT *  
FROM   "HP\HP".AdventureWorks2025.Production.Product;
GO 
*/

-- Не забыть запустить службу SQLSERVER(SQLDEV), которая обычно остановлена и посмотреть какие базы есть на этом сервере

/*
SELECT * 
FROM   [HP\SQLDEV].master.sys.databases; -- Удалил сервер HP\SQLDEV
GO
*/
SELECT * 
FROM   [HP\HP].master.sys.databases;


SELECT * 
FROM   [PostgreSQL].[sql-ex].[public].[product]; -- Удалил сервер PostgreSQL


----SELECT * 
----FROM   [PostgreSQL].[fooball].[public].[Players];

----SELECT * 
----FROM   [PostgreSQL].[pg_database];

----SELECT * 
----FROM   [PostgreSQL].[global].[public].[pg_database];

GO
 -- Посмотрим, какие таблицы есть в базе данных [sql-ex] на связанном сервере [HP\SQLDEV]
SELECT * 
FROM   [HP\SQLDEV].[sql-ex].sys.tables;
GO
 -- Выберем все столбцы из таблицы PC в базе данных [sql-ex] на связанном сервере [HP\SQLDEV]
/*SELECT * 
FROM   [HP\SQLDEV].[sql-ex].dbo.PC; --удалил сервер
GO
*/
--Изменим контекст базы данных на AdventureWorks2025
USE AdventureWorks2025;
GO
SELECT 1+2*3, GETDATE()

-- Выберем все столбцы из таблицы Sales.SalesOrderDetail. Запрос возвращает 121 317 строк.
SELECT  *   
FROM   Sales.SalesOrderDetail;
GO     
/*
Так как мы хотели только ознакомится c данными в таблице Sales.SalesOrderDetail, то разумно использовать TOP(n).
Например, следующий запрос возвращает 5 строк:
*/
SELECT TOP (100)  *   
FROM   Sales.SalesOrderDetail

GO     

-- Выберем все столбцы из таблицы Production.Product:
SELECT * 
FROM   Production.Product;
GO 

/*
## 2. Выбор некоторых столбцов 
Из таблицы Production.Product выбрать столбцы: название товара (Name), себестоимость (StandardCost), отпускная цена (ListPrice)
Чтобы не видеть промежуточные товары, которые не продаются отдельно и на которые отпускная цена равна 0, добавим предложение WHERE.
*/

SELECT Name, StandardCost, ListPrice
FROM   Production.Product
WHERE  ListPrice > 0;
GO

-- Удобнее указывать столбы в виде:
SELECT Name
       , StandardCost
       , ListPrice
FROM   Production.Product
WHERE  ListPrice > 0;
GO

-- Выбор специальных столбцов, без указания имени
SELECT $Identity  -- $IDENTITY  - возвращает столбец идентификатора.
FROM   Production.Product

SELECT $Rowguid  -- $Rowguid  - возвращает столбец c идентификаторами GUID.
FROM   Production.Product
GO

SELECT *
FROM Production.Product
WHERE SellStartDate= '20080430' -- 'yyyy-mm-dd'


/*
## 3. Использование констант в списке возвращаемых значений
Выбрать поля название товара (Name), себестоимость (StandardCost), отпускная цена (ListPrice) и поле со строкой 'Товар AdventureWorks'
Чтобы не видеть промежуточные товары, которые не продаются отдельно и на которые отпускная цена равна 0, добавим предложение WHERE.
*/
SELECT  [Name] AS Название
       , 'Товар Adventure Works' AS Статус
       , StandardCost AS [Себестоимость]
       , 0.2 AS НДС
       , ListPrice AS [Отпускная цена] 
FROM   Production.Product
WHERE  ListPrice > 0; 
GO

/* 
#### Небольшое отступление
Collation
*/
USE master;
SELECT 'Строка 線 String' AS [Запрос в базе master]; 

USE AdventureWorks2025;
SELECT 'Строка 線 String' AS [Запрос в базе AdventureWorks2025]; 
GO

USE master;
SELECT N'Строка 線 String' AS [Запрос в базе master]; 

USE AdventureWorks2025;
SELECT N'Строка 線 String' AS [Запрос в базе AdventureWorks2025]; 
GO

-- Определение collation текущего сервера
SELECT SERVERPROPERTY('collation') AS [Collation текущего сервера];
GO
-- Определение collation для базы данных AdventureWorks2025 и master
SELECT name, collation_name 
FROM sys.databases 
WHERE name IN ('AdventureWorks2025','master');
GO
-- Определение collation для столбцов таблицы Product базы данных AdventureWorks2025
SELECT COLUMN_NAME, COLLATION_NAME 
FROM   INFORMATION_SCHEMA.COLUMNS 
WHERE  TABLE_NAME = 'Product'
GO
-- При присваивании псевдонимов столбцам можно опускать ключевое слово AS
SELECT Name Название
       , N'Товар Adventure Works' Статус
       , StandardCost Себестоимость
       , 0.2 НДС
       , ListPrice [Отпускная цена] 
FROM   Production.Product
WHERE  ListPrice > 0; 
GO

-- Ещё один способ присвоить псевдонимы столбцам:
SELECT Название = Name 
       , Статус=N'Товар Adventure Works'
       , Себестоимость=StandardCost
       , НДС=0.2
       , [Отпускная цена]=ListPrice   
FROM   Production.Product
WHERE  ListPrice > 0; 
GO

/*
## 4. Использование вычисляемых выражений
Выбрать поля название товара (Name), себестоимость (StandardCost), отпускная цена (ListPrice) и процент наценки (ListPrice-StandardCost)/StandardCost
*/

SELECT Name
       , StandardCost
       , ListPrice
       , (ListPrice - StandardCost) / StandardCost AS Наценка
FROM [Production].[Product]
WHERE StandardCost > 0;
GO

/*
        Арифметические операторы:
          + (сложение)
          - (вычитание)
          * (умножение)
          / (деление)
          % (целочисленный остаток при делении)
        Строковые операторы:
          + (конкатенация, сцепление строк)
 */

-- Пример конкатенации строк
SELECT  FirstName  + ' ' + MiddleName + ' ' + LastName AS ФИО 
FROM Person.Person;
GO

SELECT FirstName
       , MiddleName
       , LastName
       , FirstName  + ' ' + MiddleName + ' ' + LastName AS ФИО 
FROM Person.Person;
GO

 -- Функция IsNull позволит не возвращать значение NULL для тех записей, у которых значение MiddleName равно NULL.
SELECT FirstName  +  IsNull(' ' + MiddleName,'') + ' ' + LastName AS ФИО 
FROM Person.Person;
GO

 -- Другой способ — использование функции CONCAT, которая, в отличие от оператора +, заменяет входное значение NULL пустой строкой.
SELECT CONCAT(FirstName, ' ' + MiddleName,' ' + LastName) AS ФИО 
FROM  Person.Person;
GO

-- В данном случае удобнее вместо CONCAT использовать функцию CONCAT_WS:
SELECT CONCAT_WS (' ', FirstName,  MiddleName, LastName) AS ФИО 
FROM  Person.Person;
GO

/*
### 4.1. Выражение CASE. Оценка списка условий и возвращение одного из нескольких возможных выражений результатов.

Выражение CASE имеет два формата:
1) простое выражение CASE для определения результата сравнивает выражение c набором простых выражений:
       CASE input_expression   
              WHEN when_expression THEN result_expression [ ...n ]   
              [ ELSE else_result_expression ]   
       END  
2) поисковое выражение CASE для определения результата вычисляет набор логических выражений:
       CASE  
              WHEN Boolean_expression THEN result_expression [ ...n ]   
              [ ELSE else_result_expression ]   
       END 
Оба формата поддерживают дополнительный аргумент ELSE.

Выражение CASE может использоваться в любой инструкции или предложении,
которые допускают допустимые выражения. Например, выражение CASE можно использовать в таких инструкциях,
как SELECT, UPDATE, DELETE и SET, а также в таких предложениях, как select_list, IN, WHERE, ORDER BY и HAVING.
*/
--#### Простой CASE:

SELECT ProductNumber
       , Name  
	   , ProductLine
       , CASE ProductLine  
            WHEN 'R' THEN 'Road'  
            WHEN 'M' THEN 'Mountain'  
            WHEN 'T' THEN 'Touring'  
            WHEN 'S' THEN 'Other sale items'  
            ELSE 'Not for sale'  
         END AS Category 
FROM AdventureWorks2025.Production.Product
ORDER BY Name
GO

--#### Поисковый CASE:


SELECT ProductNumber
       , Name   
	   , ListPrice
       , CASE   
             WHEN ListPrice =  0 THEN N'Не для продажи'  
             WHEN ListPrice < 50 THEN N'Меньше $50'  
             WHEN ListPrice >= 50 and ListPrice < 250 THEN N'Меньше $250'  
             WHEN ListPrice >= 250 and ListPrice < 1000 THEN N'Меньше $1000'  
             ELSE N'Больше $1000'  
        END  AS [Range]
FROM AdventureWorks2025.Production.Product  
ORDER BY Name 
GO

/*
Язык Transact-SQL поддерживает несколько выражений и функций, которые можно рассматривать как сокращенные варианты выражения CASE.
Это стандартное выражение COALESCE и функция NULLIF, а также нестандартные функции ISNULL, IIF и CHOOSE.

#### Выражение COALESCE

Выражение COALESCE принимает список выражений на вход и возвращает первое выражение, не равное NULL.
Если все входные выражения равны NULL, выражение COALESCE возвращает NULL.

Выражение COALESCE – синтаксический ярлык для выражения CASE. Это означает, что код COALESCE(expression_1, ..., expression_N)
переписывается оптимизатором запросов как следующее выражение CASE:

       CASE
              WHEN (expression_1 IS NOT NULL) THEN expression_1
              WHEN (expression_2 IS NOT NULL) THEN expression_2
              ...
              ELSE expression_N
       END

Это означает, что входные значения (expression_1, expression_2, …, expression_N) будут вычисляться многократно.
Кроме того, в соответствии со стандартом SQL выражение значения, содержащее вложенный запрос, считается недетерминированным
и вложенный запрос вычисляется дважды. В любом случае могут быть возвращены различные результаты для первого и последующих вычислений.

Например, если выполняется код COALESCE((subquery), 1), вложенный запрос вычисляется дважды.
В результате можно получить различные результаты в зависимости от уровня изоляции запроса.
Например, код может вернуть NULL при уровне изоляции READ COMMITTED в многопользовательской среде.
Чтобы обеспечить устойчивые результаты, используйте уровень изоляции SNAPSHOT ISOLATION или замените COALESE функцией ISNULL.

#### Функция ISNULL

Функция ISNULL возвращает первое входное значение, не равное NULL.

Синтаксис:

       ISNULL(check_expression, replacement_value)

Функция возвращает значение аргумента check_expression в случае, если оно не равно NULL.
В противном случае возвращается значение аргумента replacement_value, после того как это значение будет
неявно преобразовано к типу значения аргумента check_expression, если типы различаются.
replacement_value может быть усечено, если длина replacement_value превышает check_expression.

#### Функция NULLIF

Transact-SQL поддерживает стандартную функцию NULLIF. Эта функция принимает два входных выражения и возвращает NULL,
если они равны, или первое входное выражение, если они не равны.


#### Функции IIF  и  CHOOSE

IIF и CHOOSE – это нестандартные функции Transact –SQL, которые были добавлены, чтобы упростить миграцию из Microsoft Access.
Поскольку эти функции не являются стандартными и имеются простые стандартные альтернативы, такие как выражения CASE,
использовать их не рекомендуется.

c помощью функции IIF можно возвращать одно значение, если входной предикат принимает значение TRUE, и другое – если FALSE или UNKNOW.
Функция IIF имеет следующий синтаксис:

       IIF(predicate, true_result, false_or_unknown_result)

Функция IIF может быть заменена следующим выражением:

       CASE
              WHEN predicate THEN true_result
              ELSE false_or_unknown_result
       END

#### Функция CHOOSE

Функция CHOOSE возвращает элемент по указанному индексу из списка значений в SQL Server:

       CHOOSE(index, val_1, val_2 [, val_n])

Функцию CHOOSE можно заменить её логическим эквивалентом – выражением CASE:

       CASE index
              WHEN 1 THEN val_1
              WHEN 2 THEN val_2
              ...
              WHEN n THEN val_n
       END

## 5. Использование функций в вычисляемых выражениях 
Выбрать поля название товара (Name), себестоимость (StandardCost), отпускная цена (ListPrice), наценка (ListPrice-StandardCost)/StandardCost в процентном формате (использовать функцию Format) и год выпуска (YEAR(SellStartDate)).
*/

SELECT Name
       , StandardCost
       , ListPrice
       , FORMAT((ListPrice-StandardCost)/StandardCost,'0.00%') AS Наценка
       , YEAR(SellStartDate) AS "Год выпуска" -- можно [Год выпуска]
FROM   Production.Product
WHERE  ListPrice > 0;
GO

/*
## 6. Ключевые слова DISTINCT и ALL в предложении Select
Выбрать название цветов товаров из таблицы Production.Product
Запрос возвращает 504 строки. Много дублей.
*/

SELECT Color
FROM   Production.Product; 
GO

SELECT Color
FROM   Production.Product
GROUP BY Color
/*
Выбрать уникальные название цветов товаров из таблицы Production.Product.
Запрос возвращает 10 строк.
*/
SELECT DISTINCT Color
FROM   Production.Product; 
GO

/*
Ключевое слово ALL используется по умолчанию
Запрос возвращает 504 строки.
*/
SELECT ALL Color 
FROM   Production.Product;
GO

/*
## 7. Ключевое слово TOP (expression) [ PERCENT ] [ WITH TIES ]  в предложении Select
Выбрать три самых дорогих товара.
Запрос возвращает 3 строки.
*/

SELECT   TOP(3)  Name, ListPrice
FROM     Production.Product 
ORDER BY ListPrice DESC;
GO

--Если выполнить запрос: 
SELECT NAME, ListPrice
FROM [Production].[Product] 
ORDER BY ListPrice DESC;
GO
/*	
то можно увидеть, что цену 3578,27 имеют не три, а пять товаров.
Поэтому можно использовать уточнение WITH TIES:
*/

SELECT   TOP(3) WITH TIES Name, ListPrice 
FROM     Production.Product -- Запрос возвращает 5 строк.
ORDER BY ListPrice DESC;
GO

-- Выбрать три процента самых дорогих товара.
SELECT   TOP(3) PERCENT Name, ListPrice
FROM     Production.Product -- Запрос возвращает 16 строк (504*0,03=15,12 округляется в большую сторону до 16).
ORDER BY ListPrice DESC;
GO
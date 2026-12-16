--# Предложение ORDER BY 

USE [AdventureWorks2025];
GO
/*
Предложение ORDER BY (Transact-SQL) - сортирует данные, возвращаемые запросом в SQL Server. Используйте это предложение для выполнения следующих задач:
1) Упорядочение результирующего набора запроса по заданному списку столбцов и (дополнительно при использовании конструкции OFFSET...FETCH)
ограничение числа возвращаемых строк указанным диапазоном. Порядок, в котором строки возвращаются в результирующем наборе, не гарантируется, если не указано предложение ORDER BY.
2) Определение порядка, в котором значения ранжирующей функции применяются к результирующему набору. 

    Синтаксис:
        ORDER BY order_by_expression
            [ COLLATE collation_name ] 
            [ ASC | DESC ] 
            [ ,...n ] 
        [ <offset_fetch> ]

        <offset_fetch> :: =
        { 
            OFFSET { integer_constant | offset_row_count_expression } { ROW | ROWS }
            [
            FETCH { FIRST | NEXT } {integer_constant | fetch_row_count_expression } { ROW | ROWS } ONLY
            ]
        }
Transact-SQL при сортировке в возрастающем порядке помещает значения NULL в начале списка, и в конце списка — при убывающем.
 */

-- Вывести все товары из таблицы Production.Product в порядке убывания отпускной цены. Если цена одинакова, то сортировать по названию.

SELECT  *
FROM Production.Product
ORDER BY ListPrice DESC, Name ASC;

-- Пример запроса с предложениями WHERE,  GROUP BY, HAVING и ORDER BY.

SELECT   Color
         , Class
         , Style
         , Avg(ListPrice) AS [Средняя цена]
FROM     Production.Product
WHERE    ListPrice > 0
GROUP BY Color, Class, Style
HAVING   Avg(ListPrice) > 1000
ORDER BY [Средняя цена], Color DESC;
GO

-- Можно указать в ORDER BY не псевдонимы столбцов, а номера столбцов в списке вывода предложения SELECT.
SELECT   Color
         , Class
         , Style
         , Avg(ListPrice) AS [Средняя цена]
FROM     Production.Product
WHERE    ListPrice > 0
GROUP BY Color, Class, Style
HAVING   Avg(ListPrice) > 1000
ORDER BY 4, 1 DESC;
GO

-- Пусть из таблицы Production.Product нужно возвратить товары, в следующей последовательности:
-- сначала вывести товары класса H - High, затем M - Medium, затем L - Low и затем все остальные товары.
-- В пределах каждого класса вывести товары по убыванию цены

SELECT   *
FROM     Production.Product
ORDER BY CASE Class
              WHEN 'L' THEN 1   
              WHEN 'M' THEN 2
              WHEN 'H' THEN 3
              ELSE 4
         END, ListPrice DESC;
GO
/*

***************************************
    SELECT   *
    FROM     SomeTable
    ORDER BY CASE Country
                WHEN 'Belarus' THEN 1
                ELSE 2
            END, Country DESC;
***************************************
-- !!!!!!! Конец лекции 22.10.2025 2 курс 2, 6, 9 группы 

# Использование OFFSET...FETCH для фильтрации данных

        <offset_fetch> ::=
        { 
            OFFSET { integer_constant | offset_row_count_expression } { ROW | ROWS }
            [
            FETCH { FIRST | NEXT } {integer_constant | fetch_row_count_expression } { ROW | ROWS } ONLY
            ]
        }

1) Конструкция OFFSET...FETCH — это конструкция фильтрации, которую, наподобие предложения TOP,
можно использовать для фильтрации данных на основе указанного количества строк и сортировки.
Но в отличие от TOP, это стандартная конструкция, которая также имеет возможность пропуска данных.
Предложения OFFSET и FETCH располагаются сразу после предложения ORDER BY. Сначала указывается предложение OFFSET,
определяя, сколько строк нужно пропустить (0, если ни одной); затем при необходимости указывается предложение FETCH,
указывающее сколько строк надо отобрать.
2) Чтобы сделать синтаксис более понятным, можно использовать ключевые слова NEXT или FIRST. При пропуске некоторого
количества строк принято использовать ключевые слова FETCH NEXT для того, чтобы указать, сколько строк надо отобрать.
Но если не надо пропускать строки, обычно используют ключевого слова FETCH FIRST.
3) Можно использовать форму в единственном числе ROW или во множественном числе ROWS попеременно для указания числа строк,
которые надо пропустить или отобрать. Не будет ошибкой, если вы напишете FETCH NEXT 1 ROWS или FETCH NEXT 10 ROW.
Использование подходящей формы остается на ваше усмотрение.
 */

SELECT  Name, Color, Class, Style, ListPrice
FROM Production.Product
WHERE ListPrice>0
ORDER BY Name 
OFFSET 100 ROWS 
FETCH NEXT 10 ROWS ONLY;
GO

-- Без сортировки конструкция OFFSET..FETCH не работает: 
SELECT  Name, Color, Class, Style, ListPrice
FROM Production.Product -- Запрос возвращает ошибку "Неправильный синтаксис около конструкции "OFFSET"" и "Недопустимое использование параметра NEXT в инструкции FETCH".
WHERE ListPrice>0
OFFSET 100 ROWS FETCH NEXT 10 ROWS ONLY;
GO

--  Используем ORDER BY (SELECT null), если хотим использовать конструкцию OFFSET..FETCH без фактической сортировки (сортировка - трудоёмкая операция)
SELECT  Name, Color, Class, Style, ListPrice
FROM Production.Product
WHERE ListPrice>0
ORDER BY (SELECT null)
OFFSET 100 ROWS FETCH NEXT 10 ROWS ONLY;
GO

-- Сравнить планы следующих трёх запросов
SELECT *
FROM Production.Product
ORDER BY ProductID
OFFSET 0 ROWS FETCH next 50 rows ONLY;
GO

SELECT *
FROM Production.Product
ORDER BY (SELECT NULL)
OFFSET 0 ROWS FETCH next 50 rows ONLY;
GO

SELECT *
FROM Production.Product
ORDER BY Name
OFFSET 0 ROWS FETCH next 50 rows ONLY;
GO

-- Использование переменных для задания границ в конструкции OFFSET...FETCH
DECLARE @RowsOffset AS INT = 100, @RowsFetch AS INT = 20;
SELECT *
FROM Production.Product
ORDER BY ProductID
OFFSET @RowsOffset ROWS FETCH NEXT @RowsFetch ROWS ONLY;
GO

/*
Логический порядок выполнения запроса SELECT к одной таблице

            FROM
            WHERE
            GROUP BY
            HAVING
            SELECT
            DISTINCT
            ORDER BY
            TOP


*/
USE [AdventureWorks2025];
GO
/*
# 1. Конструкция ROLLUP ( )

ROLLUP ( ) - формирует статистические строки простого предложения GROUP BY и строки подытогов или строки со статистическими вычислениями высокого уровня, а также строки общего итога.
Количество возвращаемых группирований равно количеству выражений в <составном списке элементов> плюс один. 

Например, в следующем запросе для каждого уникального сочетания значений (a, b, c), (a, b) и (a) формируется одна строка с подытогом и вычисляется также строка общего итога.
  SELECT a, b, c, SUM ( <expression> )
  FROM T
  GROUP BY ROLLUP (a,b,c);

Столбцы свертываются справа налево.
Последовательность расположения столбцов влияет на выходное группирование ROLLUP и может отразиться на количестве строк в результирующем наборе.

В таблице Production.Product товары 10 цветов, включая значение NULL: Black, Blue, Grey, Multi, Red, Silver, Silver/Black, White, Yellow, NULL.
В таблице Production.Product товары 4 классов, включая значение NULL: H, L, M, NULL.

Исходный запрос, возвращающий количество товаров в разрезе цветов и классов:
*/

SELECT   Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
FROM     Production.Product       -- Запрос возвращает 31 строку.
GROUP BY Color, Class;
GO

-- Запрос с ROLLUP, возвращающий количество товаров в разрезе цветов и классов с итогами по цвету и общим итогом:
SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена] 
FROM Production.Product       -- Запрос возвращает 42 строки. К 31 строке добавляется 10 итогов по цвету и 1 общий итог.
GROUP BY ROLLUP (Color, Class);
GO

-- Запрос с ROLLUP, возвращающий количество товаров в разрезе цветов и классов с итогами по классу и общим итогом:
SELECT   Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена] 
FROM     Production.Product       -- Запрос возвращает 36 строк. К 31 строке добавляется 4 итога по классу и 1 общий итог.
GROUP BY ROLLUP (Class, Color);
GO

/*
Обратите внимание, что в двух предыдущих запросах непонятно, где значение NULL в первых двух столбцах означает, что это строка с итоговым значением, а где означает отсутствие значения (NULL) в таблице Production.Product. Помочь может или 1) агрегатная функция GROUPING; или 2) отсутствие значений NULL в полях Color и Class. 
  
Если в предложении WHERE отобрать только товары с известным цветом и классом (NOT NULL), то тогда всё станет понятно. Значения NULL, возвращаемые запросом с ROLLUP, будут означать итоговые значения:
*/

SELECT   Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена] 
FROM     Production.Product       -- Запрос возвращает 25 строк
WHERE	 Color IS NOT NULL AND Class IS NOT NULL
GROUP BY ROLLUP (Color, Class);
GO
/*
## 2. Агрегатная функция GROUPING

Агрегатная функция GROUPING (Transact-SQL) указывает, является ли указанное выражение столбца в списке GROUP BY статистическим или нет.
В результирующем наборе функция GROUPING возвращает 1 (статистическое выражение) или ноль (нестатистическое выражение).
Функция GROUPING может использоваться только в предложениях SELECT <список выбора>, HAVING и ORDER BY, если указано предложение GROUP BY.

        Синтаксис:
        GROUPING ( <column_expression> )
        Аргументы:
        <column_expression> - столбец или выражение, которое содержит столбец в предложении GROUP BY. 
        Типы возвращаемых данных: tinyint

GROUPING используется, чтобы различать значения NULL, возвращаемые операторами ROLLUP, CUBE или GROUPING SETS, и стандартные значения NULL.
Возвращение NULL в качестве результата операции ROLLUP, CUBE или GROUPING SETS является особым случаем использования NULL.
Значение служит заполнителем столбца в результирующем наборе и означает «все».
 */
 
SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
        , GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс]
FROM Production.Product       -- Запрос возвращает 42 строки. К 31 строке добавляется 10 итогов по цвету и 1 общий итог.
GROUP BY ROLLUP (Color, Class);
GO

-- ROLLUP в другом порядке:
SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
        , GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс]
FROM Production.Product       -- Запрос возвращает 36 строк. К 31 строке добавляется 4 итога по классу и 1 общий итог.
GROUP BY ROLLUP (Class, Color); 
GO

-- Читабельное использование GROUPING 
SELECT  (CASE 
          WHEN GROUPING(Color) = 1 THEN N'Итого' + Class
          ELSE Color
         END ) AS Color
         , (CASE 
             WHEN GROUPING(Class) = 1 THEN N'Итого' 
             ELSE Class
            END ) AS Class
         , COUNT(*) AS [Количество товаров]
         , AVG(nullif(ListPrice, 0)) AS [Средняя цена] 
FROM Production.Product       -- Запрос возвращает 42 строки. К 31 строке добавляется 10 итогов по цвету и 1 общий итог.
GROUP BY ROLLUP (Color, Class);
GO

-- ROLLUP в другом порядке. Было ROLLUP (Color, Class), меняем на ROLLUP (Class, Color);
SELECT   IIF(GROUPING(Color) = 1, N'Итого', Color) AS Color
         , IIF(GROUPING(Class) = 1, N'Итого', Class) AS Class
         , COUNT(*) AS [Количество товаров]
         , AVG(nullif(ListPrice,0)) AS [Средняя цена] 
FROM Production.Product       -- Запрос возвращает 36 строк. К 31 строке добавляется 4 итога по классу и 1 общий итог.
GROUP BY ROLLUP (Class, Color);
GO
/*
## 3. Конструкция CUBE ( )

 CUBE ( ) - формирует статистические строки простого предложения GROUP BY, строки со статистическими вычислениями высокого уровня конструкции ROLLUP и строки с результатами перекрестных вычислений.
Выходные данные CUBE являются группированием для всех перестановок выражений в <составном списке элементов>. 
Количество формируемых группирований равно (2^n), где n — количество выражений в <составном списке элементов>. 

Например, рассмотрим следующую инструкцию.
	SELECT a, b, c, SUM (<expression>)
	FROM T
	GROUP BY CUBE (a,b,c);

В указанном выше запросе формируется одна строка для каждого уникального сочетания значений (a, b, c), (a, b), (a, c), (b, c), (a), (b) и (c) с подытогом для каждой строки и строкой общего итога. 
Выходные данные CUBE не зависят от порядка столбцов.
 

В таблице Production.Product товары 10 цветов, включая значение NULL: Black, Blue, Grey, Multi, Red, Silver, Silver/Black, White, Yellow, NULL.
В таблице Production.Product товары 4 классов, включая значение NULL: H, L, M, NULL.

-- Следующие три запроса были приведены ранее и повторяются только для сравнения с запросом с CUBE
*/
SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
FROM Production.Product       -- Запрос возвращает 31 строку.
GROUP BY Color, Class;
GO

SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
        , GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс]
FROM Production.Product       -- Запрос возвращает 42 строки. К 31 строке добавляется 10 итогов по цвету и 1 общий итог.
GROUP BY ROLLUP (Color, Class);
GO

SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена]
        , GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс]
FROM Production.Product       -- Запрос возвращает 36 строк. К 31 строке добавляется 4 итога по классу и 1 общий итог.
GROUP BY ROLLUP (Class, Color);
GO

-- Запрос с CUBE
SELECT  Color, Class, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс]
FROM Production.Product        -- Запрос возвращает 46 строк. К 31 строке добавляется 10 итогов по цвету, 4 итога по классу и 1 общий итог.
GROUP BY CUBE (Color, Class);
GO

-- Читабельное использование GROUPING вместе c CUBE.
SELECT  IIF(GROUPING(Color)=1, N'Итого', Color) AS Color
         , IIF(GROUPING(Class)=1, N'Итого', Class) AS Class
         , COUNT(*) AS [Количество товаров]
         , AVG(nullif(ListPrice, 0)) AS [Средняя цена]
FROM Production.Product --Запрос возвращает 46 строк. К 31 строке добавляется 10 итогов по цвету, 4 итога по классу и 1 общий.
GROUP BY CUBE (Class, Color);
GO

/*
Ещё один пример. 
В таблице Production.Product товары 10 цветов, включая значение NULL: Black, Blue, Grey, Multi, Red, Silver, Silver/Black, White, Yellow, NULL.
В таблице Production.Product товары 4 классов, включая значение NULL: H, L, M, NULL.
В таблице Production.Product товары 4 стиля, включая значение NULL: M, U, W, NULL.

Группировка по трём полям. 
*/
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 39 строк. 
GROUP BY Color, Class, Style;
GO

-- Тот же запрос с группировкой по трём полям и с использованием ROLLUP
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 81 строка. 
GROUP BY ROLLUP (Color, Class, Style);
GO

-- Тот же запрос с группировкой по трём полям и с использованием CUBE
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 119 строк. 
GROUP BY cube (Color, Class, Style);
GO
/*
## 4. Агрегатная функция GROUPING_ID
Другая функция, которую можно использовать для определения наборов группирования — GROUPING_ID. Она принимает на вход список сгруппированных столбцов и возвращает целое число, представляющее битовую карту. Самый правый бит представляет самое правое входное значение. Этот бит равен 0, когда соответствующий элемент является частью набора группирования, и 1 — в противном случае. Каждый бит представляет значение 2^(n – 1), где n — позиция бита; таким образом, самый правый бит представляет 1, следующий слева от него 2, следующий 4, затем 8 и т. д. Результирующее целое число является суммой значений, представляющих элементы, не входящие в набор группирования, потому что их биты установлены.
*/

SELECT  CASE 
            WHEN GROUPING_ID(Color, Class) = 0 THEN Color --00 - старший бит, отвечающий за цвет равен 0, значит это поле группировки, т.е. цвет есть
            WHEN GROUPING_ID(Color, Class) = 1 THEN Color --01 - старший бит, отвечающий за цвет равен 0, значит это поле группировки, т.е. цвет есть
            WHEN GROUPING_ID(Color, Class) = 2 THEN N'Итого класс: ' +  Coalesce(Class,N'NULL')  --10 - старший бит, отвечающий за цвет равен 1, значит это итоговое значение, т.е. цвета нет
            WHEN GROUPING_ID(Color, Class) = 3 THEN N'Общий итог:'--11 - старший бит, отвечающий за цвет равен 1, значит это итоговое значение, т.е. цвета нет
            ELSE N'Неизвестно'
          END AS N'Color'
         , CASE 
            WHEN GROUPING_ID(Color, Class) = 0 THEN Class --00 - младший бит, отвечающий за класс равен 0, значит это поле группировки, т.е. класс есть
            WHEN GROUPING_ID(Color, Class) = 1 THEN N'Итого цвет: ' +  Coalesce(Color,N'NULL') --01 - младший бит, отвечающий за класс равен 1, значит это итоговое значение, т.е. класса нет  
            WHEN GROUPING_ID(Color, Class) = 2 THEN Class  --10 - младший бит, отвечающий за класс равен 0, значит это поле группировки, т.е. класс есть
            WHEN GROUPING_ID(Color, Class) = 3 THEN N'Общий итог:'  --11 - младший бит, отвечающий за класс равен 1, значит это итоговое значение, т.е. класса нет  
            ELSE N'Неизвестно'
          END AS N'Class'
        --,  Color, Class
        , COUNT(*) AS [Количество товаров]
        , AVG(nullif(ListPrice,0)) AS [Средняя цена] 
        , GROUPING_ID(Color, Class) AS [GROUPING_ID]
FROM Production.Product       -- Запрос возвращает 42 строки для ROLLUP, 46 строк - для CUBE
GROUP BY CUBE (Color, Class)
ORDER BY Color, GROUPING_ID(Color, Class);
GO

-- Аналогичный запрос с IIF вместо CASE
SELECT  IIF((GROUPING_ID(Color, Class) & 2) = 2, N'Итого', Color) AS Color
    	--если старший бит, отвечающий за цвет включён, равен 1, то это итоговое значение, иначе - поле группировки
        , IIF((GROUPING_ID(Color, Class) & 1) = 1, N'Итого', Class) AS Class	
        --если младший бит, отвечающий за класс включён, равен 1, то это итоговое значение, иначе - поле группировки
        , COUNT(*) AS [Количество товаров]
        , AVG(nullif(ListPrice,0)) AS [Средняя цена] 
        --, GROUPING_ID(Color, Class) AS [GROUPING_ID]
FROM Production.Product       -- Запрос возвращает 42 строки для ROLLUP, 46 строк - для CUBE
GROUP BY CUBE (Color, Class)
ORDER BY Color, GROUPING_ID(Color, Class);
GO 


--В следующем примере показано, как определить итоговое значение количества сотрудников по столбцам Name и Title, Name, а также как вычислить общее количество сотрудников во всей компании. В этом примере функция GROUPING_ID() используется для создания значения, обозначающего уровень группирования, в каждой строке столбца Title. 

USE AdventureWorks2025;
  GO
SELECT D.Name
       , CASE 
             WHEN GROUPING_ID(D.Name, E.JobTitle) = 0 THEN E.JobTitle
             WHEN GROUPING_ID(D.Name, E.JobTitle) = 1 THEN N'Total: ' + D.Name
             WHEN GROUPING_ID(D.Name, E.JobTitle) = 3 THEN N'Company Total:'
             ELSE N'Unknown'
        END AS N'Job Title'
       , COUNT(E.BusinessEntityID) AS N'Employee Count'
FROM  HumanResources.Employee E INNER JOIN 
       HumanResources.EmployeeDepartmentHistory DH ON E.BusinessEntityID = DH.BusinessEntityID INNER JOIN 
       HumanResources.Department D ON D.DepartmentID = DH.DepartmentID     
WHERE  DH.EndDate IS NULL -- AND D.DepartmentID IN (12,14)
GROUP BY ROLLUP(D.Name, E.JobTitle);
GO 

-- Использование функции grouping_id для сортировки
SELECT  (CASE 
             WHEN GROUPING(Color) = 1 THEN N'Итого'
             ELSE Color
        END ) AS Color
        , (CASE 
               WHEN GROUPING(Class) = 1 THEN N'Итого'
               ELSE Class
            END ) AS Class
         , COUNT(*) AS [Количество товаров] 
FROM Production.Product       -- Запрос возвращает 42 строки. К 31 строке добавляется 10 итогов по цвету и 1 общий.
GROUP BY GROUPING SETS ((Color, Class),(Color), (Class), ())
ORDER BY GROUPING_ID(Color, Class), Color, Class
GO

/*
## 5. Конструкция GROUPING SETS ( )

GROUPING SETS ( ) указывает несколько группирований данных в одном запросе.
Выполняется статистическая обработка только указанных групп, а не полного набора статистических данных, формируемых с помощью конструкций CUBE или ROLLUP.
Результаты эквивалентны тем, что формируются с применением конструкции UNION ALL к указанным группам.
Конструкция GROUPING SETS может содержать единственный элемент или список элементов.
В конструкции GROUPING SETS могут быть указаны группирования, эквивалентные тем, которые возвращает конструкция ROLLUP или CUBE.
<Список элементов группирующего набора> может содержать конструкцию ROLLUP или CUBE.
Конструкция GROUPING SETS появилась в SQL Server 2008

-- Запрос возвращает только итоги для каждого цвета, класса, стиля:
 */
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 18 строк. 
GROUP BY GROUPING SETS ((Color), (Class), (Style));
GO

 /*
Следующие предложения возвращают одни и те же одиночные наборы:
GROUP BY GROUPING SETS ( (C1, C2, ..., Cn) )    и    GROUP BY C1, C2, ..., Cn

Следующий запрос эквивалентен запросу с GROUP BY Color, Class, Style:
*/
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 39 строк. 
GROUP BY GROUPING SETS ((Color, Class, Style));
GO

-- Группировка данных по трём полям и один общий итог
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 40 строк. 
GROUP BY GROUPING SETS ((Color, Class, Style),());
GO

-- Итоги по каждому цвету и по паре класс и цвет:
SELECT  Color, Class, Style, COUNT(*) AS [Количество товаров], AVG(nullif(ListPrice,0)) AS [Средняя цена], GROUPING(Color) AS [Итого в поле цвет], GROUPING(Class)AS [Итого в поле класс], GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 21 строку. 
GROUP BY GROUPING SETS ((Color), (Class, Style));
GO

-- Предыдущий запрос в более понятном виде (имеет смысл закомментировать вывод последних трёх столбцов).
SELECT  IIF(GROUPING(Color) = 0, Color, N'Итого') AS Color
        , IIF(GROUPING(Class) = 0, Class, N'Итого') AS Class
        , IIF(GROUPING(Style) = 0, Style, N'Итого') AS Style
        , COUNT(*) AS [Количество товаров]
        , AVG(nullif(ListPrice,0)) AS [Средняя цена]
        --, GROUPING(Color) AS [Итого в поле цвет]
        --, GROUPING(Class)AS [Итого в поле класс]
        --, GROUPING(Style)AS [Итого в поле стиль]
FROM Production.Product        -- Запрос возвращает 21 строку. 
GROUP BY GROUPING SETS ((Color), (Class, Style),());
GO


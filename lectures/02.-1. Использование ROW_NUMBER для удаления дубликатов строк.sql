USE [master]
GO
/*

	ALTER DATABASE [Test]
	SET SINGLE_USER
	WITH ROLLBACK IMMEDIATE

*/
DROP DATABASE IF EXISTS [Test];
GO 
CREATE DATABASE [Test];
GO 
USE [Test];
GO
CREATE TABLE Металлы( [Название (RU)] NVARCHAR(20)
                     , [Название (LAT)] NVARCHAR(20)
                     , [Химическое обозначение] NVARCHAR(2)
                     , [Атомный вес] DECIMAL(8, 4)
                     , [Температура плавления, °C] DECIMAL(6, 1)
                     , [Удельный вес, г/куб.см] DECIMAL(8, 5) );
GO

INSERT INTO Металлы( [Название (RU)], [Название (LAT)], [Химическое обозначение], [Атомный вес], [Температура плавления, °C], [Удельный вес, г/куб.см] )
VALUES ('Цинк', 'Zinc', 'Zn',  65.37 ,  419.5 ,  7.13 )
        , ('Алюминий', 'Aluminium', 'Al',  26.9815,  659,  2.69808 )
        , ('Свинец', 'Lead', 'Pb',  207.19 ,  327.4 ,  11.337 )
        , ('Олово', 'Tin', 'Sn',  118.69 ,  231.9 ,  7.29 )
        , ('Медь', 'Copper', 'Cu',  63.54,  1083,  8.96)
        , ('Титан', 'Titanium', 'Ti',  47.90,  1668 ,  4.505 )
        , ('Никель', 'Nickel', 'Ni',  58.71,  1455 ,  8.91 )
        , ('Магний', 'Magnesium', 'Mg',  24,  650 ,  1.74 )
        , ('Ванадий', 'Vanadium', 'V',  6,  1900,  6.11 )
        , ('Вольфрам', 'Wolframium', 'W',  184,  3422,  19.3)
        , ('Хром', 'Chromium', 'Cr',  51.996,  1765 ,  7.19)
        , ('Молибден', 'Molybdaenum', 'Mo',  92 ,  2622 ,  10.22 )
        , ('Серебро', 'Argentum', 'Ag',  107.9,  1000,  10.5 )
        , ('Тантал', 'Tantal', 'Ta',  180 ,  3269 ,  16.65)
        , ('Золото', 'Aurum', 'Au',  197,  1095,  19.32)
        , ('Платина', 'Platina', 'Pt',  194.8,  1760,  21.45);

-- http://www.metallopt.ru/info/folder1/

SELECT * FROM Металлы;
GO

-- Создатим дубликаты металлов C атомным весом между 100 и 200 (выполним запрос 2 раза):
INSERT INTO Металлы ( [Название (RU)], [Название (LAT)], [Химическое обозначение], [Атомный вес], [Температура плавления, °C], [Удельный вес, г/куб.см] )
SELECT *
FROM Металлы 
WHERE [Атомный вес] BETWEEN 100 AND 200;
GO 

SELECT * 
FROM Металлы
ORDER BY [Название (RU)];
GO

--Найдём повторяющиеся строки
SELECT [Название (RU)]
       , [Название (LAT)]
       , [Химическое обозначение]
       , [Атомный вес]
       , COUNT(*) [Количество повторов]
FROM   Металлы
GROUP BY [Название (RU)], [Название (LAT)], [Химическое обозначение], [Атомный вес]
HAVING COUNT(*) > 1 ;
GO

-- Надо посмотреть какие именно строки являются повторяющимися
SELECT ROW_NUMBER() OVER (PARTITION BY [Название (RU)] ORDER BY [Название (RU)]) AS No
       , [Название (RU)]
       , [Название (LAT)]
       , [Химическое обозначение]
       , [Атомный вес]
FROM   Металлы
WHERE ROW_NUMBER() OVER (PARTITION BY [Название (RU)] ORDER BY [Название (RU)]) > 1 --Оконные функции могут использоваться только в предложениях SELECT или ORDER BY
GO

-- Выберем повторяющиеся строки при помощи производной таблицы (Derived Table):
SELECT *
FROM (SELECT ROW_NUMBER() OVER (PARTITION BY [Название (RU)] ORDER BY [Название (RU)]) AS No
             , [Название (RU)]
             , [Название (LAT)]
             , [Химическое обозначение]
             , [Атомный вес]
FROM   Металлы) AS DT
WHERE No > 1
GO

-- Выберем повторяющиеся строки при CTE (Common Table Expression):
;WITH T1 AS
(
 SELECT ROW_NUMBER() OVER (PARTITION BY [Название (RU)] ORDER BY [Название (RU)]) AS No
        , [Название (RU)]
        , [Название (LAT)]
        , [Химическое обозначение]
        , [Атомный вес]
FROM   Металлы
)
SELECT * 
FROM T1 
WHERE No > 1;
GO

-- Удалим повторяющиеся строки
;WITH T1 AS
(
 SELECT ROW_NUMBER() OVER (PARTITION BY [Название (RU)] ORDER BY [Название (RU)]) AS No
        , [Название (RU)]
        , [Название (LAT)]
        , [Химическое обозначение]
        , [Атомный вес]
 FROM   Металлы
)
DELETE 
FROM T1
WHERE No > 1;
GO

-- Проверим, что повторяющиеся строки удалены.
SELECT * 
FROM Металлы
ORDER BY [Название (RU)];
GO

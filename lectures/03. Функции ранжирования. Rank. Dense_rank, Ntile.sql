/*
# Функция RANK

RANK возвращает ранг каждой строки в секции результирующего набора. Ранг строки вычисляется как единица плюс количество рангов, находящихся до этой строки.

      Синтаксис: RANK ( ) OVER ( [ partition_by_clause ] order_by_clause )

Если две и более строки претендуют на один ранг, то все они получат одинаковый ранг.
Например, если пяти самым дорогим товаров соответствует одинаковое значение ListPrice, им всем присваивается ранг 1. Товар со следующим по величине значением ListPrice получит ранг номер шесть, так как перед ним находятся пять строк с более высоким рангом. Поэтому функция RANK не всегда возвращает последовательные целые числа.
Порядок сортировки, используемый для всего запроса, определяет порядок, в котором строки будут появляться в результирующем наборе. 

Создать рейтинг самых дорогих товаров
*/
SELECT ROW_NUMBER() OVER(ORDER BY ListPrice DESC) AS [Номер строки]
       , RANK() OVER(ORDER BY ListPrice DESC) AS Ранг
       , Name
       , ListPrice
FROM AdventureWorks2025.Production.Product 
WHERE ListPrice > 0
GO

/*
# Функция DENSE_RANK

DENSE_RANK возвращает ранг строк в секции результирующего набора без промежутков в ранжировании. Ранг строки равен количеству различных значений рангов, предшествующих строке, увеличенному на единицу.

      Синтаксис: DENSE_RANK ( ) OVER ( [ partition_by_clause ] order_by_clause )

*/
SELECT ROW_NUMBER() OVER(ORDER BY ListPrice DESC) AS [Номер строки]
       , RANK() OVER(ORDER BY ListPrice DESC) AS Ранг
       , DENSE_RANK() OVER(ORDER BY ListPrice DESC) AS [Плотный ранг]
       , Name
       , ListPrice
FROM AdventureWorks2025.Production.Product 
WHERE ListPrice > 0
GO

/*
# Функция NTILE

NTILE - распределяет строки упорядоченной секции в заданное количество групп. Группы нумеруются, начиная C единицы. Для каждой строки функция NTILE возвращает номер группы, которой принадлежит строка.

      Синтаксис:
      NTILE (integer_expression) OVER ( [ <partition_by_clause> ] < order_by_clause > )

Если количество строк в секции не делится на integer_expression, формируются группы двух размеров, отличающихся на единицу. В порядке, заданном предложением OVER, группы большего размера следуют перед группами меньшего размера.
Например, если общее число строк равно 304, а число групп равно десяти, первые четыре группы будут состоять из 31 строки, а оставшиеся шесть — из 30.
*/

SELECT NTILE(10) OVER(ORDER BY ListPrice DESC) AS [NTILE]-- количество частей равно 10
       , Name
       , ListPrice
FROM AdventureWorks2025.Production.Product 
WHERE ListPrice > 0
GO

-- Использование секционирования
SELECT ROW_NUMBER() OVER(PARTITION BY ProductSubcategoryID ORDER BY ListPrice DESC) AS [Номер строки]
       , RANK() OVER(PARTITION BY ProductSubcategoryID ORDER BY ListPrice DESC) AS Ранг
       , DENSE_RANK()OVER(PARTITION BY ProductSubcategoryID ORDER BY ListPrice DESC) AS [Плотный ранг]
       , NTILE(10) OVER(PARTITION BY ProductSubcategoryID ORDER BY ListPrice DESC) AS [NTILE]-- количество частей равно 10
       , Name
       , ListPrice
       , ProductSubcategoryID
FROM AdventureWorks2025.Production.Product  
WHERE ListPrice > 0
GO


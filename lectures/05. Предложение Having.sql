/*
# Предложение HAVING 

Предложение HAVING (Transact-SQL) - определяет условие отбора для группы или статистического (итогового) выражения.
Предложение HAVING можно использовать только в инструкции SELECT.
Предложение HAVING обычно используется вместе c предложением GROUP BY и следует после него.
Когда GROUP BY не используется, предложение HAVING работает так же, как и предложение WHERE.

    Синтаксис:
    [ HAVING <search condition> ]
    Аргументы:
    <search_condition> - определяет условие отбора, которому должна соответствовать группа или статистическое (итоговое) выражение. 

Типы данных text, image и ntext нельзя использовать в предложении HAVING.
*/


USE [AdventureWorks2025];
GO

-- Для товаров с ListPrice > 0 выведем из таблицы Production.Product сколько товаров каждого класса начали продавать по годам (дату брать из поля SellStartDate)/

SELECT   YEAR(SellStartDate) AS [Год первой продажи]
         , Class
         , COUNT(*) [К-во товаров]
FROM     Production.Product      -- Запрос возвращает 12 строк
WHERE    ListPrice > 0 
GROUP BY YEAR(SellStartDate), Class 
ORDER BY [Год первой продажи], [К-во товаров] DESC;
GO
 
 -- Чтобы отобрать в предыдущем запросе только те группы, когда для данного года и класса, начали выпускать больше 25 товаров, потребуется использовать предложение HAVING.  
 
SELECT   YEAR(SellStartDate) AS [Год первой продажи]
         , Class
         , COUNT(*) [К-во товаров]
FROM     Production.Product      -- Запрос возвращает 6 строк
WHERE    ListPrice > 0 
GROUP BY YEAR(SellStartDate), Class 
HAVING   COUNT(*) > 25
ORDER BY [Год первой продажи], [К-во товаров] DESC;
GO

-- Конец лекции 31.10.2025 3 курс 1, 3, 10 группы 

/*
Обратите внимание, что нельзя использовать псевдонимы [Год выпуска] и [К-во товаров] ни в предложении GROUP BY, ни в предложении HAVING.
Например следующий запрос содержит ошибку
*/

SELECT   YEAR(SellStartDate) AS [Год первой продажи]
         , Class
         , COUNT(*) AS [К-во товаров]
FROM     Production.Product      -- Запрос возвращает 6 строк
WHERE    ListPrice > 0 
GROUP BY [Год первой продажи], Class 
HAVING   [К-во товаров] > 25
ORDER BY [Год первой продажи], [К-во товаров] DESC;
GO

/*
В справке по MS SQL Server представлена следующая информация:
Когда GROUP BY не используется, предложение HAVING работает так же, как и предложение WHERE.
Следующий запрос не работает
*/

SELECT   *
FROM     Production.Product      -- Запрос не работает
HAVING   ListPrice > 0 
GO

-- Предложение HAVING можно использовать в MS SQL Server без GROUP BY только для неявных группировок. Например:
SELECT   COUNT(*) AS [Количество записей], AVG(NULLIF(ListPrice,0)) AS [Средняя цена]
FROM     Production.Product      -- Запрос возвращает 1 строку
HAVING   AVG(NULLIF(ListPrice,0)) > 500 
GO

SELECT   COUNT(*) AS [Количество записей], AVG(NULLIF(ListPrice,0)) AS [Средняя цена]
FROM     Production.Product      -- Запрос возвращает 0 строк
HAVING   AVG(NULLIF(ListPrice,0)) < 500 
GO
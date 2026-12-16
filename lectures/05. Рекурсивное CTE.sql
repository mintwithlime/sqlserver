/*
# Рекурсивное обобщённое табличное выражение
 https://docs.microsoft.com/ru-ru/sql/t-sql/queries/with-common-table-expression-transact-sql?view=sql-server-ver15#guidelines-for-defining-and-using-recursive-common-table-expressions

CTE может иметь рекурсивную форму. Тело рекурсивного запроса содержит два или более запросов, обычно разделенных оператором UNION ALL.
По крайней мере, один запрос в теле CTE, известный как закрепленный элемент, — это запрос, который возвращает реляционный результат.
Закрепленный запрос вызывается только один раз. Кроме того, хотя бы один запрос в теле CTE, называемый рекурсивным элементом,
имеет ссылку на имя CTE. Этот запрос вызывается неоднократно, до тех пор, пока он не возвратит пустой результирующий набор.
В каждой итерации ссылка на имя CTE из рекурсивного элемента представляет предыдущий результирующий набор. Ссылка на имя CTE
из внешнего запроса представляет объединенные результаты вызова закрепленного элемента и всех вызовов рекурсивного элемента.
Предложение FROM рекурсивного члена должно ссылаться на имя CTE только один раз.
Определение рекурсивного члена не может содержать следующие параметры: SELECT DISTINCT, GROUP BY, HAVING, агрегатные функции,
TOP и подзапросы. Кроме этого, единственным типом операции соединения, разрешенной в определениии запроса, является внутреннее соединение.
*/

USE Northwind;
GO

SELECT *
FROM Employees
GO

/*
	Например, следующий код использует рекурсивный CTE для возвращения цепочек управления для определенного сотрудника, вплоть до вице-президента.
 */ 
 
DECLARE @EmployeeID AS INT = 9;
WITH T1 AS
( 
 SELECT EmployeeID, FirstName, LastName, ReportsTo, 1 AS [Уровень подчинения]
 FROM   Employees  
 WHERE  EmployeeID = @EmployeeID
   UNION ALL
 SELECT M.EmployeeID, M.FirstName, M.LastName, M.ReportsTo, S.[Уровень подчинения] + 1 
 FROM   T1 AS S 
        INNER JOIN [Employees]  AS M ON S.ReportsTo = M.EmployeeID 
)
SELECT * --EmployeeID, FirstName, LastName, ReportsTo, [Уровень подчинения]
FROM   T1;
GO

/*
Как видите, закрепленный элемент возвращает строку для сотрудника с номером 9. Затем рекурсивный элемент вызывается многократно,
и каждый раз объединяет предыдущий результирующий набор с таблицей [Northwind].[dbo].[Employees] для возвращения непосредственного руководителя сотрудника из предыдущего захода.
Рекурсивный запрос останавливается, как только он возвратит пустой набор — в нашем случае, не найдя руководителя (значение NULL в поле ReportsTo).
Затем внешний запрос возвращает объединенные результаты вызова закрепленного элемента (строка для сотрудника с идентификатором 9) и все вызовы рекурсивного элемента (все руководители выше по позиции сотрудника с EmployeeID = 9)
-- Немного исправленный предыдущий рекурсивный запрос (для каждого сотрудника возвращает не только код руководителя, но и ФИО руководителя): 
 */

DROP FUNCTION IF EXISTS FIO;
GO

CREATE FUNCTION FIO(@EmployeeID AS INT) 
RETURNS NVARCHAR(50) AS
BEGIN
	 RETURN (SELECT FirstName + N' ' + LastName
		 	 FROM   Employees 
			 WHERE  EmployeeID = @EmployeeID);
END;  
GO

/*
Пример использования встроенной табличной функции: 
вывести ФИО всех сотрудников и ФИО их руководителей.
*/
SELECT EmployeeID
       , Title
       , dbo.FIO(EmployeeID) AS [ФИО сотрудника]
       , ReportsTo
       , dbo.FIO(ReportsTo) AS [ФИО руководителя]
FROM   Employees 
GO

-- Использование функции ФИО в CTE

DECLARE @EmployeeID AS INT = 9;
WITH T1 AS
( 
 SELECT EmployeeID, dbo.FIO(EmployeeID) AS [ФИО сотрудника]
        , ReportsTo, dbo.FIO(ReportsTo) AS [ФИО руководителя], 1 AS [Уровень подчинения]
 FROM   Employees 
 WHERE  EmployeeID = @EmployeeID
   UNION ALL
 SELECT M.EmployeeID, dbo.FIO(M.EmployeeID)
        , M.ReportsTo, dbo.FIO(M.ReportsTo), S.[Уровень подчинения] + 1 AS [Уровень подчинения]
 FROM   T1 AS S 
        INNER JOIN Employees AS M ON S.ReportsTo = M.EmployeeID 
)
SELECT * --EmployeeID, [ФИО сотрудника], ReportsTo, [ФИО руководителя], [Уровень подчинения]
FROM   T1;
GO

 --  Формируем даты с начала года по текущую дату. Первый столбец C номером можно не генерировать
;WITH T1 AS
(
	SELECT 1 AS [Номер по порядку]
	       , DATEFROMPARTS(YEAR(GETDATE()), 1, 1) AS Дата
	UNION  ALL
	SELECT [Номер по порядку]+1
	       , DATEADD(day,1,Дата)
	FROM   T1
	WHERE  Дата < GETDATE()-1
)
SELECT *
FROM   T1
OPTION (maxrecursion 0);
GO


-- Генерирование дат в диапазоне
DECLARE @FirstDate AS DATE = '20100101';
DECLARE @LastDate AS DATE = '20251231';
WITH T1 AS
(
	SELECT 1 AS [Номер по порядку]
	       , @FirstDate as Дата
	UNION  ALL
	SELECT [Номер по порядку]+1
	       , DATEADD(day,1,Дата)
	FROM   T1
	WHERE  Дата < @LastDate
)
SELECT *
FROM   T1
OPTION (maxrecursion 0);

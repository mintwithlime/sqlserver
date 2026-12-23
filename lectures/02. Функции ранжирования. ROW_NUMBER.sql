
/*	
# Функция ROW_NUMBER

Функция ROW_NUMBER возвращает последовательный номер строки в секции результирующего набора.
Номер 1 соответствует первой строке в каждой из секций. 

	Синтаксис: ROW_NUMBER () OVER ([ PARTITION BY value_expression , ... [ n ] ] order_by_clause )

Предложение ORDER BY определяет последовательность, в которой строкам назначаются
уникальные номера C помощью функции ROW_NUMBER в пределах указанной секции.
Оно должно указываться обязательно.

Пронумеруем все строки в таблице SalesOrderDetail
*/

USE AdventureWorks2025;
GO

SELECT ROW_NUMBER() OVER(ORDER BY SalesOrderDetailID) AS No
       ,*
FROM   AdventureWorks2025.Sales.SalesOrderDetail; 
GO


-- Пронумеруем все строки в таблице SalesOrderDetail по убыванию LineTotal
SELECT ROW_NUMBER() OVER(ORDER BY LineTotal DESC, SalesOrderDetailID) AS No
       ,*
FROM   AdventureWorks2025.Sales.SalesOrderDetail;
GO

--Пронумеруемнумеруем строки внутри заказа, используем секционирование
SELECT ROW_NUMBER() OVER(PARTITION BY SalesOrderID  ORDER BY LineTotal DESC, SalesOrderDetailID) AS No
       ,*
FROM   AdventureWorks2025.Sales.SalesOrderDetail; 

/*
Нет гарантии того, что строки, возвращенные запросом, использующим ROW_NUMBER(),
будут расставлены точно в одинаковом порядке после каждого выполнения,
если не соблюдены следующие условия:
	
	1. Все значения в секционированном столбце являются уникальными.
	2. Все значения в столбцах ORDER BY являются уникальными.
	3. Сочетания значений из столбца секционирования и столбцов ORDER BY являются уникальными.
*/
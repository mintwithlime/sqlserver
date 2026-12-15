/*
# Типы данных в T-SQL:

1. Целые числа
2. Вещественные числа
    2.1 С фиксированной точностью
    2.2 С плавающей точкой
3. Дата и время
4. Символьные строки
5. Двоичные данные
6. Прочие типы

## 1. Целые числа

https://docs.microsoft.com/ru-ru/sql/t-sql/data-types/int-bigint-smallint-and-tinyint-transact-sql?view=sql-server-ver16

       bigint     (8 байт)  от -2^63 (-9 223 372 036 854 775 808) до 2^63-1 (9 223 372 036 854 775 807)
       int        (4 байта) от -2^31 (-2 147 483 648) до 2^31-1 (2 147 483 647)
       smallint   (2 байта) от -2^15 (-32 768) до 2^15-1 (32 767)
       tinyint    (1 байт)  от 0 до 255
       bit — целочисленный тип данных, который может принимать значения 1, 0 или NULL.
https://docs.microsoft.com/ru-ru/sql/t-sql/data-types/bit-transact-sql 


Ядро СУБД SQL Server оптимизирует хранение битовых столбцов. Если в таблице имеется 8 или менее столбцов типа bit, они хранятся как 1 байт.
Если имеется от 9 до 16 столбцов типа bit, они хранятся как 2 байта и т. д.

**Вопрос.** Как в типе данных bit можно хранить три значения: 1, 0 или NULL?

https://stackoverflow.com/questions/3731172/how-much-size-null-value-takes-in-sql-server
https://weblogs.sqlteam.com/mladenp/2007/09/06/how_does_sql_server_really_store_null-s/

*/
-- Посмотреть вкладку Результаты
DECLARE @X AS tinyint = 255;
DECLARE @Y AS tinyint = @X + 1;
SELECT  @X AS X, @Y AS Y, @X + 1 AS [X + 1]
GO

--Мы можем проверить тип с помощью sys.dm_exec_describe_first_result_set функции:
-- https://database.guide/how-sys-dm_exec_describe_first_result_set-works-in-sql-server/
-- https://learn.microsoft.com/ru-ru/sql/relational-databases/system-dynamic-management-views/sys-dm-exec-describe-first-result-set-transact-sql\

SELECT name, system_type_name, max_length
FROM sys.dm_exec_describe_first_result_set(
    'DECLARE @X AS tinyint = 255;
     DECLARE @Y AS tinyint = @X + 1;
     SELECT @X AS X, @Y AS Y, @X + 1 AS [X + 1]', 
    null, 
    0);
GO

DECLARE @X AS smallint = 32767;
DECLARE @Y AS smallint = @X + 1;
SELECT  @X AS X, @Y AS Y, @X + 1 AS [X + 1]
GO

SELECT name, system_type_name, max_length
FROM sys.dm_exec_describe_first_result_set(
    'DECLARE @X AS smallint = 255;
     DECLARE @Y AS smallint = @X + 1;
     SELECT @X AS X, @Y AS Y, @X + 1 AS [X + 1]', 
    null, 
    0);
GO

DECLARE @X AS int = 2147483647;
DECLARE @Y AS int = @X + 1;
SELECT  @X AS X, @Y AS Y, @X + 1 AS [X + 1]
SELECT  @X AS X, @Y AS Y--, @X + 1 AS [X + 1]
GO

SELECT name, system_type_name, max_length
FROM sys.dm_exec_describe_first_result_set(
    'DECLARE @X AS int = 2147483647;
     DECLARE @Y AS int = @X + 1;
     SELECT @X AS X, @Y AS Y, @X + 1 AS [X + 1]', 
    null, 
    0);
GO

SELECT 2147483647 / 2 AS Res1
      , 2147483649 / 2 AS Res2 
GO
 /*     
Почему дробная часть у Res1 равна 0, а у Res2 дробная часть отлична от нуля (пять десятых)?

Целочисленные константы, превышающие 2 147 483 647, преобразуются в тип данных decimal, а не в bigint. 
В приведенном выше примере демонстрируется изменение типа данных результата c int на decimal при превышении порогового значения.

## 2. Вещественные числа 

### 2.1. Вещественные числа c фиксированной точностью

- decimal
- numeric
- smallmoney
- money

       decimal[ (p[ ,s] ) ] и numeric[ (p[ ,s] ) ]
       Числа c фиксированной точностью и масштабом. При использовании максимальной точности числа могут принимать значения в диапазоне
       от -10^38+1 до 10^38-1. Тип numeric функционально эквивалентен типу decimal.

       p (точность) — максимальное общее число хранимых десятичных разрядов. Это число включает символы слева и справа от десятичной запятой.
       Точность должна быть значением в диапазоне от 1 до максимум 38. Точность по умолчанию составляет 18.
       s (масштаб) — максимальное число хранимых десятичных разрядов справа от десятичной запятой. Это число отнимается от p
       для определения максимального количества цифр слева от десятичной запятой. Масштаб должен иметь значение от 0 до p
       и может быть указан только при заданной точности. По умолчанию масштаб принимает значение 0, поэтому 0 <= s<= p.
       Максимальный размер хранилища зависит от точности.
       Точность p   Байты хранилища
       1–9           5
       10–19         9
       20–28         13
       29–38         17

*/
DECLARE @num1 DECIMAL(38,8) = 0.0000003;
DECLARE @num2 DECIMAL(38,8) = 0.0000006;
DECLARE @one DECIMAL(38,8) = 1;
SELECT @num1 AS [@num1]
       , @num2 AS [@num2]
	   , @one AS [@one]
       , @num1 + @num2 AS [Sum]
       , @num1 * @one AS [@num1 * 1] -- Почему: @num1 * 1 <> @num1 ?
       , @num2 * @one AS [@num2 * 1]  -- Почему: @num2 * 1 <> @num2 ?
GO
/*
**Вопрос.** Почему  Res2 не равно @num1, а Res3 не равно @num2? (см. пункт 3 ниже)

**Вопрос.** Следующий запрос возвращает ожидаемые значения. Почему? (см. пункт 1 ниже)
*/
DECLARE @num1 DECIMAL(30,16) = 0.0000003;
DECLARE @num2 DECIMAL(30,16) = 0.0000006;
DECLARE @one DECIMAL(30,16) = 1;
SELECT @num1 AS [@num1]
       , @num2 AS [@num2]
	   , @one AS [@one]
       , @num1 + @num2 AS [Sum]
       , @num1 * @one AS [@num1 * 1] -- Почему: @num1 * 1 = @num1 ?
       , @num2 * @one AS [@num2 * 1]  -- Почему: @num2 * 1 = @num2 ?
GO

/*
https://learn.microsoft.com/ru-ru/sql/t-sql/data-types/precision-scale-and-length-transact-sql

При выполнении операций умножения и деления требуется точность - масштаб разрядов для хранения целой части результата.
Масштаб может уменьшаться согласно приведенным ниже правилам.
    1. Итоговый масштаб уменьшается до **min(масштаб, 38 - (точность-масштаб))**, если целая часть короче 32 разрядов,
    так как он не может быть больше **38 - (точность-масштаб)**. В этом случае результат может округляться.
    2. Масштаб не изменяется, если он меньше 6 и если целая часть длиннее 32 разрядов. В этом случае может возникнуть
    ошибка переполнения, если число не помещается в decimal(38, масштаб).
    3. Масштаб будет задан равным 6, если он больше 6 и если целая часть длиннее 32 разрядов. В этом случае уменьшаются
    как целая часть, так и масштаб, и итоговым типом будет decimal(38,6). Результат может округляться до 6 десятичных знаков,
    либо может возникнуть ошибка переполнения, когда целая часть не помещается в 32 разряда.
    

       money       (8 байт) от –922,337,203,685,477.5808 до 922,337,203,685,477.5807
       smallmoney  (4 байта) от -214 748,3648 до 214 748,3647	

#### DECIMAL vs MONEY:

https://stackoverflow.com/questions/582797/should-you-choose-the-money-or-decimalx-y-datatypes-in-sql-server
*/

DECLARE @mon1 MONEY = 100;
DECLARE @mon2 MONEY = 339;
DECLARE @mon3 MONEY = 10000;
DECLARE @mon4 MONEY;
DECLARE @mon5 MONEY;
DECLARE @num1 DECIMAL(19,4) = 100;
DECLARE @num2 DECIMAL(19,4) = 339;
DECLARE @num3 DECIMAL(19,4) = 10000;
DECLARE @num4 DECIMAL(19,4);
SET @mon4 = @mon1 / @mon2 * @mon3;
SET @num4 = @num1 / @num2 * @num3;
SET @mon5 = @mon1 * @mon3 / @mon2; -- Поменяв порядок операций, получим правильный результат
SELECT @mon4 AS MoneyResult
       , @num4 AS NumericResult
       , @mon5 AS MoneyResult2;
GO

/*
#### 2.2. Вещественные числа c плавающей точкой

- float [ (n) ], где n — это количество битов, используемых для хранения мантиссы числа в формате float
при экспоненциальном представлении. Определяет точность данных и размер для хранения. Если указан параметр n,
это должно быть значение в диапазоне от 1 до 53. Значение n по умолчанию — 53.
       Значение n    Точность    Объем памяти
       1-24          7 цифр      4 байта
       25-53         15 знаков   8 байт

- real. Синонимом по стандарту ISO для типа real является float(24).

       float (размер зависит от значения n)  -1,79E+308 — -2,23E-308, 0 и 2,23E-308 — 1,79E+308;
       real  (4 байта) -3,40E+38 — -1,18E-38, 0 и 1,18E-38 — 3,40E+38.

https://0.30000000000000004.com/
*/

-- Сравнение операций над вещественными числами c плавающей и фиксированной запятой
-- Первый пример (выполнить 6 пакетов сразу)

-- Тип real
DECLARE @X AS real = 100.02;
DECLARE @Y AS real = 100.01;
DECLARE @Z AS real = @X - @Y;
SELECT @X AS [X real], @Y AS [Y real], @Z AS [Z real];
GO
-- Тип real. Вторая попытка
DECLARE @X AS real = 100.2;
DECLARE @Y AS real = 100.1;
DECLARE @Z AS real = @X - @Y;
SELECT @X AS [X real], @Y AS [Y real], @Z AS [Z real];
GO
-- Тип float 
DECLARE @X AS float = 100.02;
DECLARE @Y AS float = 100.01;
DECLARE @Z AS float = @X - @Y;
SELECT @X AS [X float], @Y AS [Y float], @Z AS [Z float];
GO
-- Тип float. Вторая попытка
DECLARE @X AS float = 100.2;
DECLARE @Y AS float = 100.1;
DECLARE @Z AS float = @X - @Y;
SELECT @X AS [X float], @Y AS [Y float], @Z AS [Z float];
GO
-- Тип decimal 
DECLARE @X AS decimal(8,2) = 100.02;
DECLARE @Y AS decimal(8,2) = 100.01;
DECLARE @Z AS decimal(8,2) = @X - @Y;
SELECT @X AS [X decimal(8,2)], @Y AS [Y decimal(8,2)], @Z AS [Z decimal(8,2)];
GO
-- Тип decimal. Вторая попытка 
DECLARE @X AS decimal(8,1) = 100.2;
DECLARE @Y AS decimal(8,1) = 100.1;
DECLARE @Z AS decimal(8,1) = @X - @Y;
SELECT @X AS [X decimal(8,1)], @Y AS [Y decimal(8,1)], @Z AS [Z decimal(8,1)];
GO



-- Второй пример
DECLARE @fl1 FLOAT = 100;
DECLARE @fl2 FLOAT = 339;
DECLARE @fl3 FLOAT = 10000;
DECLARE @fl4 FLOAT;
DECLARE @re1 REAL = 100;
DECLARE @re2 REAL = 339;
DECLARE @re3 REAL = 10000;
DECLARE @re4 REAL;
SET @fl4 = @fl1 / @fl2 * @fl3;
SET @re4 = @re1 / @re2 * @re3;
SELECT @fl4 AS FloatResult
       , @re4 AS RealResult
       , 100.0 / 339.0 * 10000.0 -- результат имеет тип numeric(17, 7) (см. запрос ниже)
GO
-- https://www.red-gate.com/simple-talk/blogs/technique-and-simple-utility-to-determine-the-datatype-of-a-scalar-t-sql-expression/

DECLARE @value SQL_VARIANT = 100.0 / 339.0 * 10000.0
SELECT  @value AS [Value]
        , SQL_VARIANT_PROPERTY(@value, 'BaseType') AS DataType
        , SQL_VARIANT_PROPERTY(@value, 'Precision') AS NumericPrecision
        , SQL_VARIANT_PROPERTY(@value, 'Scale') AS NumericScale;
GO
/*
### 3. Дата и время

- datetime (8 байт). Диапазон даты: от 01.01.1753 года до 31.12.9999. Диапазон времени: от 00:00:00 до 23:59:590,997.
- smalldatetime (4 байта). Диапазон даты: от 01.01.1900 до 06.06.2079. Диапазон времени: от 00:00:00 до 23:59:59.
- datetime2 (6 байт для представления точности меньше 3 цифр. 7 байт — для точности в 3 или 4 цифры.
Для представления любых других значений точности требуется 8 байт). Диапазон даты: от 01.01.0001 до 31.12.9999.
Диапазон времени: от 00:00:00 до 23:59:59.9999999.
- date (3 байта). Диапазон даты: от 01.01.0001 до 31.12.9999. 
- time (5 байт). Диапазон времени: от 00:00:00.0000000 до 23:59:59.9999999.
- datetimeoffset (10 байт). Диапазон даты: от 01.01.0001 до 31.12.9999. Диапазон времени: от 00:00:00 до 23:59:59.9999999.
Диапазон смещения часового пояса: от -14:00 до +14:00.

### 4. Символьные строки

- char [ ( n ) ] — строковые данные фиксированного размера. n определяет размер строки в байтах и должно иметь значение от 1 до 8000.
Для однобайтовых кодировок, таких как Latin, размер при хранении равен n байт, а количество хранимых символов — тоже n.
Для многобайтовых кодировок размер при хранения тоже равен n байт, но количество хранимых символов может быть меньше n.
Синонимом по стандарту ISO для типа char является character.

- varchar [ ( n | max ) ] — строковые данные переменного размера. Используйте значение n для определения размера строки
в байтах (допускаются значения от 1 до 8000) или используйте max для указания предельного размера столбца вплоть до
максимального размера хранилища, что составляет 2^31-1 байт (2 ГБ). Для однобайтовых кодировок, таких как Latin,
размер при хранении равен n байт + 2 байта, а количество хранимых символов — n. Для многобайтовых кодировок размер
при хранении тоже равен n байт + 2 байта, но количество хранимых символов может быть меньше n.
Синонимами по стандарту ISO для типа varchar являются типы charvarying или charactervarying.

- nchar [ ( n ) ] — строковые данные фиксированного размера. n определяет размер строки в парах байтов и должно иметь значение
от 1 до 4000. Размер хранилища — дважды n байт. В случае c кодировкой UCS-2 размер при хранении определяется как дважды n байт,
а количество хранимых символов равно n. Для кодировки UTF-16 размер при хранении также равен дважды n байт, но количество хранимых
символов может быть меньше n, так как дополнительные символы используют две пары байтов (также называются суррогатными парами).
Синонимами типа nchar по стандарту ISO являются типы national char и national character.

- nvarchar [ ( n | max ) ] — строковые данные переменного размера. n определяет размер строки в парах байтов и может иметь значение
от 1 до 4000. Значение max указывает, что максимальный размер при хранении составляет 2^30-1 символов (2 ГБ). Размер при хранении
определяется как дважды n байт + 2 байта. В случае c кодировкой UCS-2 размер при хранении определяется как дважды n байт + 2 байта,
а количество хранимых символов равно n. Для кодировки UTF-16 размер при хранении также равен дважды n байт + 2 байта, но количество
хранимых символов может быть меньше n, так как дополнительные символы используют две пары байтов (также называются суррогатными парами).
Синонимами типа nvarchar по стандарту ISO являются типы national char varying и national character varying.

- text — данные переменной длины не в Юникоде в кодовой странице сервера и c максимальной длиной строки 2^31-1 (2 147 483 647).
Если в кодовой странице сервера используются двухбайтовые символы, объем занимаемого типом пространства все равно не превышает
2 147 483 647 байт. Он может быть менее 2 147 483 647 байт — в зависимости от строки символов.

- ntext — данные переменной длины в кодировке Юникод c максимальной длиной строки 2^30 - 1 (1 073 741 823) байт.
Размер памяти в байтах вдвое превышает длину введенной строки. Синонимом ntext по стандарту ISO является national text.

## 5. Двоичные данные

- binary [ ( n ) ] — двоичные данные фиксированной длины размером в n байт, где n — значение от 1 до 8000.
Размер при хранении составляет n байт.

- varbinary [ ( n | max) ] — двоичные данные c переменной длиной. n может иметь значение от 1 до 8000.
Значение max указывает, что максимальный размер при хранении составляет 2^31-1 байт.
Размер хранения — это фактическая длина введенных данных плюс 2 байта. Введенные данные могут иметь размер 0 символов.
В ANSI SQL синонимом для varbinary является binary varying.

- image  — этот тип представляет двоичные данные переменной длины, включающие от 0 до 2^31 – 1 (2 147 483 647) байт.

## 6. Прочие типы

- курсор
- rowversion
- hierarchyid
- uniqueidentifier
- sql_variant
- xml
- типы пространственной геометрии
- типы пространственной географии
- table
*/
/*
USE AdventureWorks2025;  
GO  
DECLARE @DemographicData XML (Person.IndividualSurveySchemaCollection);  
SET @DemographicData = (SELECT TOP 1 Demographics FROM Person.Person);  
SELECT @DemographicData; 

SELECT *
FROM AdventureWorks2025.Person.Person


SELECT LastName
FROM AdventureWorks2025.Person.Person
FOR XML AUTO;

USE AdventureWorks2025;
GO
SELECT   ProductID, Name
FROM Production.Product
FOR XML AUTO

SELECT CatalogDescription.value('             
   declare namespace PD="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/ProductModelDescription";             
      (/PD:ProductDescription/@ProductModelID)[1]', 'int') AS Result             
FROM Production.ProductModel             
WHERE CatalogDescription IS NOT NULL             
ORDER BY Result DESC   
*/
/*
# Функции  Transact-SQL
## Встроенные  функции

https://docs.microsoft.com/ru-ru/sql/t-sql/functions/functions?view=sql-server-ver16


SQL Server содержит множество встроенных функций, а также поддерживает создание определяемых пользователем функций. Встроенную функцию разрешается использовать в любом месте инструкции SQL, в котором можно использовать константу того же типа данных.

Различаются детерминированные и недетерминированные встроенные функции SQL Server. Функция является детерминированной, если для определенных входных значений она каждый раз возвращает один и тот же результат. Функция является недетерминированной, если она возвращает различные результаты даже для одних и тех же исходных значений.
 
 
## Скалярные функции
https://docs.microsoft.com/ru-ru/sql/t-sql/functions/functions?view=sql-server-ver16#categories-of-scalar-functions

Обрабатывают и возвращают одиночное значение. Скалярные функции можно применять везде, где допустимо выражение.

Категории скалярных функций:
1. Функции конфигурации.	Возвращают сведения о текущей конфигурации.
2. Функции преобразования.	Поддержка приведения и преобразования типов данных.
3. Функции работы C курсорами.	Возвращают сведения о курсорах.
4. Функции и типы данных даты и времени.	Выполняют операции над исходными значениями даты и времени, возвращают строковые и числовые значения, а также значения даты и времени.
5. Функции JSON.	Проверяют, запрашивают или изменяют данные JSON.
6. Логические функции.	Выполнение логических операций.
7. Математические функции	Выполняют вычисления, основанные на числовых значениях, переданных функции в виде аргументов, и возвращают числовые значения.
8. Функции метаданных.	Возвращают сведения о базах данных и объектах баз данных.
9. Функции безопасности.	Возвращают данные о пользователях и ролях.
10. Строковые функции.	Выполняют операции со строковым (char или varchar) входным значением и возвращают строковое или числовое значение.
11. Системные функции.	Выполняют операции над значениями, объектами и параметрами экземпляра SQL Server и возвращают сведения о них.
12. Системные статистические функции.	Возвращают статистические сведения о системе.
13. Функции обработки текста и изображений.	Выполняют операции над текстовыми или графическими исходными значениями или столбцами и возвращают сведения о значении.
*/
/* 
## 1. Функции даты и времени
### 1.1. Функции, возвращающие значения системной даты и времени высокой точности

Transact-SQL наследует все значения системной даты и времени от операционной системы компьютера, на котором работает экземпляр SQL Server.

SQL Server 2019 (15.x) получает значения даты и времени C помощью функции GetSystemTimeAsFileTime() Windows API. Точность зависит от физического оборудования и версии Windows, в которой запущен экземпляр SQL Server.
Точность возвращаемых значений этого API-интерфейса задана равной 100 нс. Точность может быть определена C помощью метода GetSystemTimeAdjustment() API-интерфейса Windows.

#### 1.1.1. Функция SYSDATETIME() возвращает значение типа datetime2 (7), которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Смещение часового пояса не включается.

#### 1.1.2. SYSDATETIMEOFFSET() возвращает значение типа datetimeoffset (7), которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Смещение часового пояса включается.

#### 1.1.2. SYSUTCDATETIME() возвращает значение типа datetime2 (7), которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Возвращаемые дата и время отображаются в формате UTC.
*/
SELECT SYSDATETIME() AS [SYSDATETIME]
       , SYSDATETIMEOFFSET() AS [SYSDATETIMEOFFSET]
       , SYSUTCDATETIME() AS [SYSUTCDATETIME];
GO
/*
### 1.2. Функции, возвращающие значения системной даты и времени меньшей точности

#### 1.2.1. Функция CURRENT_TIMESTAMP возвращает значение типа datetime, которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Смещение часового пояса не включается. Эта функция ANSI SQL эквивалентна функции GETDATE.

#### 1.2.2. Функция GETDATE() возвращает значение типа datetime, которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Смещение часового пояса не включается.

#### 1.2.3. Функция GETUTCDATE() возвращает значение типа datetime, которое содержит дату и время компьютера, на котором запущен экземпляр SQL Server. Возвращаемые дата и время отображаются в формате UTC.
*/

SELECT CURRENT_TIMESTAMP AS [CURRENT_TIMESTAMP]
       , GETDATE() AS [GETDATE]
       , GETUTCDATE() AS GETUTCDATE;

GO
/*
### 1.3. Функции, возвращающие компоненты даты и времени

#### 1.3.1. Функция DATENAME (datepart, date) возвращает строку символов, представляющую указанную часть datepart заданной даты.

       datepart       Сокращения
       year            yy, yyyy
       quarter         qq, q
       month           mm, m
       dayofyear       dy, y
       day             dd, d
       week            wk, ww
       weekday         dw, w
       hour            hh
       minute          mi, n
       second          ss, s
       millisecond     ms
       microsecond     mcs
       nanosecond      ns
       TZoffset        tz
       ISO_WEEK        ISOWK, ISOWW	
*/

SELECT GETDATE() AS [Текущая дата]
       , DATENAME(year,  GETDATE()) AS [Год]
       , DATENAME(quarter,  GETDATE()) AS [Квартал]
       , DATENAME(month,  GETDATE()) AS [Месяц]
       , DATENAME(dayofyear,  GETDATE()) AS [День года]
       , DATENAME(day,  GETDATE()) AS [День]
       , DATENAME(weekday,  GETDATE()) AS [День недели]
       , DATENAME(week,  GETDATE()) AS [Неделя]
       , DATENAME(ISO_WEEK,  GETDATE()) AS [ISO неделя]
       , DATENAME(hour,  GETDATE()) AS [Часы]
       , DATENAME(minute,  GETDATE()) AS [Минуты]
       , DATENAME(second,  GETDATE()) AS [Секунды]
GO
/*
Возвращаемое значение зависит от языка среды, задаваемого инструкцией SET LANGUAGE, и от параметра конфигурации сервера "язык по умолчанию" для имени входа.
Если значение date является строковым литералом некоторого формата, то возвращаемое значение зависит от функции SET DATEFORMAT. Инструкция SET DATEFORMAT не
изменяет возвращаемое значение, если дата представляется выражением столбца типа данных даты или времени.
Если параметр date имеет аргумент типа date, то возвращаемое значение зависит от настроек, заданных C помощью функции SET DATEFIRST.

#### 1.3.2. Функция DATEPART (datepart, date) возвращает целое число, представляющее указанный компонент datepart указанной даты date.
*/

SELECT GETDATE() AS [Текущая дата]
       , DATEPART(year,  GETDATE()) AS [Год]
       , DATEPART(quarter,  GETDATE()) AS [Квартал]
       , DATEPART(month,  GETDATE()) AS [Месяц]
       , DATEPART(dayofyear,  GETDATE()) AS [День года]
       , DATEPART(day,  GETDATE()) AS [День]
       , DATEPART(weekday,  GETDATE()) AS [День недели]
       , DATEPART(week,  GETDATE()) AS [Неделя]
       , DATEPART(ISO_WEEK,  GETDATE()) AS [ISO неделя]
       , DATEPART(hour,  GETDATE()) AS [Часы]
       , DATEPART(minute,  GETDATE()) AS [Минуты]
       , DATEPART(second,  GETDATE()) AS [Секунды]
GO
/*
#### 1.3.3. Функции DAY (date),  MONTH (date), YEAR (date)
DAY (date) возвращает целое число, представляющее день указанной даты date;
MONTH (date) возвращает целое число, представляющее месяц указанной даты date;
YEAR (date) возвращает целое число, представляющее год указанной даты date.
*/

SELECT GETDATE() AS Сегодня
       , YEAR(GETDATE()) as Год
       , MONTH(GETDATE()) as Месяц
       , DAY(GETDATE()) as День;
GO
/*
### 1.4. Функции, формирующие значения даты и времени из входных параметров компонентов

#### 1.4.1. DATEFROMPARTS (year, month, day)
#### 1.4.2. DATETIME2FROMPARTS (year, month, day, hour, minute, seconds, fractions, precision )
#### 1.4.3. DATETIMEFROMPARTS (year, month,day, hour, minute, seconds, milliseconds)
#### 1.4.4. DATETIMEOFFSETFROMPARTS (year, month, day, hour, minute, seconds, fractions, hour_offset, minute_offset, precision)
#### 1.4.5. SMALLDATETIMEFROMPARTS (year, month, day, hour, minute)
#### 1.4.6. TIMEFROMPARTS (hour, minute, seconds, fractions, precision)
*/	

SELECT DATEFROMPARTS(2022,3,8) AS [Восьмое марта];
GO
/*
### 1.4. Функции, возвращающие значения разности даты и времени
#### 1.4.1. DATEDIFF (datepart, startdate, enddate )
#### 1.4.2. DATEDIFF_BIG ( datepart, startdate, enddate )

 Возвращает количество границ datepart даты или времени, пересекающихся между двумя указанными датами.

Рассмотрим запрос, вычисляющий количество лет, месяцев и дней между Католическим Рождеством и Православным Рождеством:
*/

SELECT   DATEDIFF(YEAR,   '20211225', '20220107') AS [Количество лет]
       , DATEDIFF(MONTH, '20211225', '20220107') AS [Количество месяцев]
       , DATEDIFF(DAY,   '20211225', '20220107') AS [Количество дней];
GO

SELECT    DATEDIFF(year,        '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [year]
       ,  DATEDIFF(quarter,     '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [quarter]
       ,  DATEDIFF(month,       '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [month]
       ,  DATEDIFF(dayofyear,   '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [dayofyear]
       ,  DATEDIFF(day,         '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [day]
       ,  DATEDIFF(week,        '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [week]
       ,  DATEDIFF(hour,        '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [hour]
       ,  DATEDIFF(minute,      '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [minute]
       ,  DATEDIFF(second,      '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [second]
       ,  DATEDIFF(millisecond, '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [millisecond]
       ,  DATEDIFF(microsecond, '2021-12-31 23:59:59.9999999', '2022-01-01 00:00:00.0000000') AS [microsecond];
GO
/*
1.5. Функции, изменяющие значения даты и времени

#### 1.5.1. DATEADD (datepart, number , date) возвращает новое значение datetime, добавляя интервал к указанной части datepart заданной даты date.
#### 1.5.2. EOMONTH (start_date [, month_to_add]) возвращает последний день месяца, содержащийся в указанной дате, C возможностью сдвига.
#### 1.5.3. SWITCHOFFSET(datetimeoffset, time_zone) изменяет смещение часового пояса для значения datetimeoffset и сохраняет значение UTC.
#### 1.5.4. TODATETIMEOFFSET (expression, time_zone) преобразует значение типа datetime2 в значение типа datetimeoffset. Значение datetime2 преобразуется в местное время для указанного time_zone.

Рассмотрим запрос, возвращающий, дату, отстоящую от текущей даты на один год, на один месяц, на один день.
*/
SELECT CAST(GETDATE() AS date) AS Сегодня
       , CAST(DATEADD(YEAR, 1, GETDATE()) AS date) AS [Через год]
       , CAST(DATEADD(MONTH, 1, GETDATE()) AS date) AS [Через месяц]
       , CAST(DATEADD(DAY, 1, GETDATE()) AS date) AS [Через день];

SELECT CAST(GETDATE() AS date) AS Сегодня
       , CAST(EOMONTH (GETDATE()) AS date) AS [Последний день текущего месяца]
       , CAST(EOMONTH (GETDATE(), 1) AS date) AS [Последний день следующего месяца]
       , CAST(EOMONTH (GETDATE(), -1) AS date) AS [Последний день предыдущего месяца];
GO
/*
### 1.6. Функции, устанавливающие или возвращающие функции формата сеанса

#### 1.6.1. @@DATEFIRST возвращает текущее значение параметра SET DATEFIRST для сеанса.

#### 1.6.2. SET DATEFIRST {number | @number_var } устанавливает первый день недели в виде числа от 1 до 7.

#### 1.6.3. SET DATEFORMAT { format | @format_var } задает порядок составляющих даты (месяц/день/год) для ввода данных типа datetime или smalldatetime. format | @ format_var —
порядок следования составляющих частей даты; допустимые параметры: mdy, dmy, ymd, ydm, myd и dym.

#### 1.6.4. @@LANGUAGE возвращает название используемого в данный момент языка. @@LANGUAGE не является функцией даты или времени. Однако на данные, выводимые функциями даты, могут повлиять настройки языка.

#### 1.6.5. SET LANGUAGE { [ N ] 'language'| @language_var } устанавливает языковую среду сеанса и системных сообщений. SET LANGUAGE не является функцией даты или времени.
Однако на данные, выводимые функциями даты, влияет параметр языка. SET LANGUAGE неявно задает параметр SET DATEFORMAT.

#### 1.6.6. sp_helplanguage [ [ @language =] 'language' ] хранимая процедура возвращает сведения о формате даты всех поддерживаемых языков. sp_helplanguage не является хранимой процедурой даты или времени. Однако на данные, выводимые функциями даты, влияет параметр языка.

-- Побробуем выбрать из базы AdventureWorks2025 заказы за 31 декабря 2011 года, указав дату в американском формате '12/31/2011':
*/
SELECT *
FROM AdventureWorks2025.Sales.SalesOrderHeader
WHERE OrderDate = '12/31/2011'
GO
-- Проверяем параметр SET DATEFORMAT (по умолчанию dmy):
DBCC USEROPTIONS
GO
-- Меняем параметр SET DATEFORMAT на mdy
SET DATEFORMAT mdy
DBCC USEROPTIONS
GO
-- После смены параметра SET DATEFORMAT на mdy запрос на выборку из базы AdventureWorks2025 заказов за 31 декабря 2011 года, C указанием даты в американском формате '12/31/2011' работает:
SELECT *
FROM AdventureWorks2025.Sales.SalesOrderHeader
WHERE OrderDate = '12/31/2011'
GO
-- Вернём для данного сеанса параметр SET DATEFORMAT на привычный формат dmy
SET DATEFORMAT dmy
DBCC USEROPTIONS
GO
-- Нижеприведенный запрос демонстрирует смену первого дня недели в соответствии со стандартами Беларуси и США:

SET DATEFIRST 1;
SELECT @@DATEFIRST AS [Первый день недели];
SELECT '2022-01-01' AS Дата
       , DATEPART(WEEKDAY,'2022-01-01') AS [День недели, BY];

SET DATEFIRST 7;
SELECT @@DATEFIRST AS [Первый день недели];
SELECT '2022-01-01' AS Дата
       , DATEPART(WEEKDAY,'2022-01-01') AS [День недели, US];

SET DATEFIRST 1;

-- Проверяем текущий язык

SELECT @@LANGUAGE;
GO
-- Выдает отчет о конкретном альтернативном языке или обо всех языках из SQL Server 2019 (15.x).

EXEC sp_helplanguage;
GO
/*
https://learn.microsoft.com/en-us/sql/relational-databases/system-compatibility-views/sys-syslanguages-transact-sql

       Name                 Windows LCID	Database Engine message group ID
       English              1033           1033
       German               1031           1031
       French               1036           1036
       Japanese             1041           1041
       Danish               1030           1030
       Spanish              3082           3082
       Italian              1040           1040
       Dutch                1043           1043
       Norwegian            2068           2068
       Portuguese           2070           2070
       Finnish              1035           1035
       Swedish              1053           1053
       Czech                1029           1029
       Hungarian            1038           1038
       Polish               1045           1045
       Romanian             1048           1048
       Croatian             1050           1050
       Slovak               1051           1051
       Slovene              1060           1060
       Greek                1032           1032
       Bulgarian            1026           1026
       Russian              1049           1049
       Turkish              1055           1055
       British English      2057           1033
       Estonian             1061           1061
       Latvian              1062           1062
       Lithuanian           1063           1063
       Portuguese (Brazil)  1046           1046
       Traditional Chinese  1028           1028
       Korean               1042           1042
       Simplified Chinese   2052           2052
       Arabic               1025           1025
       Thai                 1054           1054
*/

-- Изменяем язык сеанса и выводим название текущего месяца на испанском, немецком, английском и русском языке

SET LANGUAGE Spanish;  
SELECT DATENAME(month, GETDATE()) AS 'Nombre del mes';  

SET LANGUAGE German;  
SELECT DATENAME(month, GETDATE()) AS 'Name des Monats';  

SET LANGUAGE English;  
SELECT DATENAME(month, GETDATE()) AS 'Month Name';

SET LANGUAGE Russian;  
SELECT DATENAME(month, GETDATE()) AS 'Название месяца';
GO

/*
### 1.7. Функции, проверяющие значения даты и времени ISDATE ( expression )

Определяет, является ли входное выражение типа datetime или smalldatetime допустимым значением даты или времени.
*/
SELECT ISDATE('20190229'), ISDATE('20200229');
GO
/*
Как видно из результатов выполнения запроса, год 2019 не является високосным, а 2020 – является високосным 

## 2. Строковые функции
#### 2.1. LEN(string_expression). Возвращает длину строкового выражения, без учета конечных пробелов

Функция LEN возвращает количество символов, закодированных в определенное строковое выражение.
Функция LEN исключает конечные пробелы. Если это может создать проблемы, рекомендуется использовать функцию DATALENGTH (Transact-SQL),
которая не усекает строку. Функция DATALENGTH возвращает размер данных в байтах для определенного строкового выражения.
Эти выходные данные могут быть разными в зависимости от типа данных и типа кодировки, используемой в столбце.
При обработке строки Юникода DATALENGTH возвращает число, которое, возможно, не будет равно количеству символов.
*/

DECLARE @St AS varchar(50) = '  Кто виноват?   ';
SELECT  @St AS [Исходная строка @St]
        , LEN(@St) AS [Len(@St)]
        , DATALENGTH(@St) AS [DataLength(@St)];
GO

DECLARE @St AS nvarchar(50) = N'  Кто виноват?   ';
SELECT  @St AS [Исходная строка @St]
        , LEN(@St) AS [Len(@St)]
        , DATALENGTH(@St) AS [DataLength(@St)];
GO

/*
### 2.2. Код символа по символу и символ по коду
#### 2.2.1. ASCII(character_expression). Возвращает код ASCII первого символа указанного символьного выражения
#### 2.2.2. CHAR(integer_expression). Преобразует ASCII код в символ
#### 2.2.3. NCHAR(integer_expression). Возвращает символ Юникода C указанным целочисленным кодом
#### 2.3.4. UNICODE('ncharacter_expression'). Возвращает целочисленное значение, соответствующее стандарту Юникод, для первого символа входного выражения
*/
SELECT ASCII('Z') AS [ASCII('Z')]
       , CHAR(90) AS [Char(90)]
       , UNICODE(N'∯') AS [UniCode(N'∯')]
       , NCHAR(8751) AS [NChar(8751)]
GO

/*
### 2.3. Объединение строк в одну строку
#### 2.3.1. CONCAT(string_value1, string_value2 [, string_valueN]). Возвращает строку, являющуюся результатом объединения двух или более строковых значений
#### 2.3.2. CONCAT_WS ( separator, argument1, argument2 [, argumentN]... ). Возвращает строку, являющуюся результатом объединения двух или более строковых значений.
Функция разделяет значения в такой объединенной строке C помощью разделителя, указанного в первом аргументе функции. Название функции CONCAT_WS означает сцепить C разделителем.

Для демонстрации различий при конкатенации строк при помощи оператора + и при помощи функции CONCAT создадим временную таблицу и добавим в неё две строки:
*/

DROP TABLE IF EXISTS  #temp; 

CREATE TABLE #temp
(
 Фамилия nvarchar(30) NOT NULL,
 Имя nvarchar(30) NOT NULL,
 Отчество nvarchar(30) NULL
);

INSERT INTO #temp
VALUES(N'Иванов', N'Иван', N'Иванович'), (N'Петров', N'Пётр', NULL);

--Запрос

SELECT Фамилия + ' ' + Имя + ' ' + Отчество AS ФИО
FROM #temp;
GO

/*
возвращает следующий результат:

       ФИО
       Иванов Иван Иванович
       NULL

Обратите внимание на вторую строку в результате. 
При конкатенации строки и Null оператор + возвращает Null. 
Функция  CONCAT неявно преобразует значения NULL в пустые строки. 
Функция CONCAT_WS пропускает значения NULL во время объединения, и разделитель между ними не добавляется.
*/

SELECT CONCAT(Фамилия + ' ', Имя + ' ', Отчество) AS ФИО
FROM #temp;

SELECT CONCAT_WS(' ', Фамилия, Имя, Отчество) AS ФИО
FROM #temp;

DROP TABLE IF EXISTS  #temp; 
GO

/*
### 2.4. Преобразование регистра
#### 2.4.1. LOWER(character_expression). Возвращает строку, преобразованную к нижнему регистру
#### 2.4.2. UPPER(character_expression). Возвращает строку, преобразованную к верхнему регистру
*/

DECLARE @St AS nvarchar(50) = N'Пример Текста'
SELECT @St AS [Исходная строка]
       , LOWER(@St) AS [Строка в нижнем регистре]
       , UPPER(@St) AS [Строка в верхнем регистре];
GO

/*
### 2.5. Извлечение символов
#### 2.5.1. LEFT(character_expression, integer_expression). Возвращает указанное количество символов C начала строки (слева)
#### 2.5.2. RIGHT(character_expression, integer_expression). Возвращает указанное число символов символьной строки справа
#### 2.5.3. SUBSTRING(expression, start, length). Возвращает часть символьного, двоичного, текстового или графического выражения в SQL Server
*/
DECLARE @St AS nvarchar(50) = N'Пример Текста'
SELECT @St AS [Исходная строка]
       , LEFT(@St, 3) AS [Первые три символа]
       , RIGHT(@St, 3) AS [Последние три символа]
       , SUBSTRING(@St, 8, 3) AS [Три символа, начиная C восьмого];
GO

/*
### 2.6. Поиск позиции подстроки в строке
#### 2.6.1. CHARINDEX(expressionToFind, expressionToSearch [,start_location]). Возвращает  позицию первого вхождения одной строки внутри другой строки, начиная C определенной позиции
#### 2.6.2. PATINDEX('%pattern%' , expression). Возвращает позицию первого вхождения шаблона в указанном текстовом выражении, или ноль если шаблон не найден. 

 Рассмотрим поиск вхождения подстроки при помощи функции CHARINDEX. Запрос
*/

SELECT CHARINDEX('is', 'This is a string');

/*
возвращает значение 3.
Если требуется найти второе вхождение подстроки, то можно использовать запрос вида:
*/

SELECT CHARINDEX('is', 'This is a string', 4);
GO
/*
который вернёт значение 6.

Для организации поиска вхождения подстроки C учётом регистра можно использовать запрос вида:
*/

SELECT CHARINDEX('IS', 'This is a 1' COLLATE Latin1_General_CS_AS);

/*
который возвращает значение 0.
Поиск вхождения подстроки без учета регистра можно осуществить, например, при помощи запроса:
*/
SELECT CHARINDEX('IS', 'This is a 1' COLLATE Latin1_General_CI_AS);
GO
/* 
который возвращает значение 3.

Использование функции PATINDEX покажем на примере поиска позиции первой цифры в строке:
*/

SELECT PATINDEX('%[0-9]%', 'Буратино купил 4 яблока.')
       , PATINDEX('%[0-9]%', '3 яблока он съел.')
       , PATINDEX('%[0-9]%', 'Осталось — 2.')
       , PATINDEX('%[0-9]%', 'Сколько яблок было у Буратино первоначально?');
GO
/*
### 2.7. Удалить пробелы и другие символы
#### 2.7.1. LTRIM(character_expression). Возвращает символьное выражение после удаления начальных пробелов
#### 2.7.2. RTRIM(character_expression). Возвращает строковое выражение, удаляя все завершающие пробелы
#### 2.7.3. TRIM ( [ characters FROM ] string ). Удаляет символ пробела char(32) или другие заданные символы в начале и конце строки. https://docs.microsoft.com/ru-ru/sql/t-sql/functions/trim-transact-sql?view=sql-server-ver16
*/

DECLARE @St AS varchar(50) = '  Кто виноват?   ';
SELECT @St AS [Исходная строка @St], LEN(@St) AS [Len(@St)], DATALENGTH(@St) AS [DataLength(@St)]
       , LTRIM(@St) AS [LTrim(@St)], DATALENGTH(LTRIM(@St)) AS [DataLength(LTrim(@St))]
       , RTRIM(@St) AS [RTrim(@St)], DATALENGTH(RTRIM(@St)) AS [DataLength(RTrim(@St))]
       , TRIM(@St) AS [Trim(@St)], DATALENGTH(TRIM(@St)) AS [DataLength(Trim(@St))]
       , TRIM(' .!?' FROM @St) AS [Trim(' .!?' from @St)], DATALENGTH(TRIM(' .!?' FROM @St)) AS [DataLength(Trim(' .!?' from @St))]
GO

/*
### 2.7. Повторение строки
#### 2.7.1. REPLICATE(string_expression, integer_expression). Повторяет значение строки указанное число раз
#### 2.7.2. SPACE(integer_expression). Возвращает строку из указанного числа пробелов

В приведенном ниже примере производится четырехкратная репликация символа 0 в начале значения ProductNumber.
*/

SELECT Name   
       , ProductNumber   
       , REPLICATE('0', 4) + ProductNumber AS FullProductNumber  
FROM [AdventureWorks2025].Production.Product  
ORDER BY Name; 
GO
-- Следующий пример на основе столбцов LastName и FirstName из таблицы Person.Person базы данных AdventureWorks2025 формирует новую строку вида: фамилия, запятая, три пробела, имя.

SELECT LastName + ',' + SPACE(3) +  FirstName AS [Фамилия,  Имя] 
FROM [AdventureWorks2025].Person.Person  
ORDER BY LastName, FirstName; 
GO
/*
### 2.8. Замена символов, удаление и вставка подстроки
#### 2.8.1. REPLACE(string_expression, string_pattern, string_replacement). Заменяет в строке, указанной первым аргументом, вхождение подстроки, указанной вторым аргументом, подстрокой, заданной третьим аргументом

Использование функции REPLACE покажем на примере замены во всех почтовых адресах имя сервера C bsu.by на gmail.com:
*/

SELECT REPLACE('ivanov@bsu.by, petrov@bsu.by','bsu.by','gmail.com') AS [Новый e-mail];
GO
/*
#### 2.8.2. TRANSLATE ( inputString, characters, translations). Возвращает строку, предоставленную в качестве первого аргумента, после преобразования символов, указанных во втором аргументе, в конечный набор символов, указанный в третьем аргументе.
TRANSLATE возвращает ошибку, если выражения characters и translations имеют разную длину. TRANSLATE возвращает значение NULL, если любой из аргументов имеет значение NULL.
Поведение функции TRANSLATE аналогично использованию нескольких функций REPLACE. TRANSLATE, однако, не заменяет отдельные символы в inputString более одного раза. Одно значение в параметре characters может заменять несколько символов в inputString.
Это не похоже на поведение нескольких функций REPLACE, так как каждый вызов функции будет заменять все соответствующие символы, даже если они были заменены предыдущим вызовом вложенной функции REPLACE.
 TRANSLATE всегда учитывает параметры сортировки, заданные C помощью предложения COLLATE

Заменить в строке цифры на @
*/

SELECT TRANSLATE(
                  '1qaz2wsx3edc4rfv5tgb6yhn7ujm8ik,9ol..0p;/-[=]\'
                  , '1234567890'
                  ,  REPLICATE('@', 10)
                 ) AS [Translate];
GO
-- Удалить из строки все цифры
SELECT REPLACE(
                TRANSLATE(
                           '1qaz2wsx3edc4rfv5tgb6yhn7ujm8ik,9ol..0p;/-[=]\'
                            , '1234567890'
                            ,  REPLICATE('@', 10)
                          ) 
                 , '@'
                 , ''
               ) AS [Строка без цифр];
GO
/*
#### 2.8.3. STUFF(character_expression, start, length, replaceWith_expression). Функция STUFF вставляет одну строку в другую. Она удаляет указанное количество символов первой строки, начиная C указанной начальной позиции и вставляет на их место вторую строку

Использование функции STUFF продемонстрируем на запросе.
*/

SELECT STUFF(N'Собрание в 9:00 в ауд. 409.', 10, 6, N'переносится на 1 сентября') AS [Stuff];
GO
/*
который вернёт следующий результат:

       Stuff
       Собрание переносится на 1 сентября в ауд. 409.

Тот же запрос C использованием переменных и функций вместо констант:
*/

DECLARE @Где_меняем AS nvarchar(200) = N'Собрание в 9:00 в ауд. 409.';
DECLARE @Что_меняем AS nvarchar(200) = N'в 9:00';
DECLARE @На_что_меняем AS nvarchar(200) = N'переносится на 1 сентября';
SELECT STUFF( @Где_меняем -- строка, в которой производится удаление символов и вставка подстроки
              , CHARINDEX(@Что_меняем, @Где_меняем) -- начиная C какой позиции
              , LEN(@Что_меняем) -- количество удаляемых символов
              , @На_что_меняем   -- вставляемая подстрока
            );
GO
/*
### 2.9. Другие частоиспользуемые полезные строковые функции
#### 2.9.1. REVERSE(string_expression). Возвращает строковое значение, где символы переставлены в обратном порядке справа налево
*/

DECLARE @St AS varchar(50) = '0123456789';
SELECT @St AS [Исходная строка]
       , REVERSE(@St) AS [Строка в обратном порядке]
GO

/*
#### 2.9.2. FORMAT(value, format [, culture ]). Возвращает значение, в указанном формате, C учетом языка и региональных параметров.
Для выполнения форматирования значения даты, времени и чисел C учетом локали в виде строк используется функция FORMAT.
Для общих преобразований типов данных продолжайте использовать CAST и CONVERT.

Использование функции FORMAT покажем на примере форматирования дат:
*/

SELECT FORMAT(GETDATE(), 'd', 'en-US' ) AS [Дата в стандарте en-US]
       , FORMAT(GETDATE(), 'd', 'ru-RU' ) AS [Дата в стандарте ru-RU]
       , FORMAT(GETDATE(), 'd', 'ja-JP' ) AS [Дата в стандарте ja-JP];
GO
/*
в результате выводится текущая дата в соответствии со стандартами США, России, Японии:

              Дата в стандарте en-US      Дата в стандарте ru-RU      Дата в стандарте ja-JP
              6/3/2022                    03.06.2022                  2022/06/03

Подробнее о шаблонах даты см. https://docs.microsoft.com/ru-ru/dotnet/standard/base-types/standard-date-and-time-format-strings.

Можно использовать пользовательские форматы во втором аргументе функции FORMAT:
*/
SELECT FORMAT(1234567.89, '#,##0.0##', 'en-US' ) AS [Число в стандарте en-US]
      , FORMAT(1234567.89, '#,##0.0##', 'ru-RU' ) AS [Число в стандарте ru-RU]
      , FORMAT(0.5, '#,###.##', 'ru-RU' ) AS [Необязательно цифры в целой части]
      , FORMAT(0.5, '#,##0.##', 'ru-RU' ) AS [Обязательно цифры в целой части];
GO
/*
Первый столбец результата содержит число, отформатированное в соответствии со стандартами США (в качестве разделите целой и дробной частей используется точка, а в качестве разделителя групп разрядов – запятая), второй столбец содержит тоже число, отформатированное в соответствии со стандартами России (в качестве разделите целой и дробной частей используется запятая, а в качестве разделителя групп разрядов – пробел), третий и четвертый столбцы показывают различие в использовании символов шаблона «0» и «#»:

Подробнее про числовые настраиваемые форматы см. https://docs.microsoft.com/ru-ru/dotnet/standard/base-types/custom-numeric-format-strings.

#### 2.9.3. STRING_SPLIT(string, separator). Разделяет символьное выражение, используя заданный разделитель

Функцию STRING_SPLIT продемонстрируем на следующем запросе:
*/
SELECT value
FROM STRING_SPLIT('USD,EUR,,,,RUB,BYN', ',')
WHERE RTRIM(value) <> '';
GO


/*
В результате выполнения запроса получим столбец value:

       value
       USD
       EUR
       RUB
       BYN


#### 2.9.4. STRING_AGG(expression, separator) [<order_clause>], <order_clause> ::= WITHIN GROUP (ORDER BY <order_by_expression_list> [ASC|DESC]).
Объединяет значения строковых выражений и помещает значения разделителя между ними. Разделитель не добавляется в конце строки

Использование функции STRING_AGG покажем на решении задачи о выборе в одном столбце всех кодов валют из таблицы AdventureWorks2025.Sales.Currency:
*/
SELECT STRING_AGG (CurrencyCode, ', ') AS [All currencies]
FROM AdventureWorks2025.Sales.Currency;
GO
/*
Запрос возвратит следующий набор данных:

       All currencies
       AFA, DZD, ARS, AMD, AWG, AUD, AZM, BSD, BHD, THB, PAB, BBD, BEF, VEB, BOB, BRL, BND, BGN, CAD, GHC, XOF, CLP, COP, CRC, HRK, CYP, CZK, DKK, DEM, DOP, VND, GRD, EGP, SVC, AED, EUR, FJD, HUF, FRF, PYG, HKD, ISK, INR, IEP, ITL, JMD, JOD, KES, EEK, KWD, AOA, LVL, LBP, ALL, ROL, LTL, MYR, MTL, FIM, MUR, MXN, MAD, NGN, NAD, NPR, ANG, NLG, ILS, TWD, NZD, BTN, NOK, PEN, OMR, PKR, PHP, PLZ, PTE, GTQ, ZAR, MVR, IDR, RUB, RUR, SAR, ATS, SGD, SKK, ESP, LKR, SEK, CHF, BDT, SIT, TTD, TND, TRL, GBP, UYU, USD, KRW, JPY, CNY, ZWD, PLN

Если требуется, чтобы коды валют были отсортированы по алфавиту, то потребуется использовать предложение WITHIN GROUP:
*/
SELECT STRING_AGG (CurrencyCode, ', ')  WITHIN GROUP (ORDER BY CurrencyCode) AS [All currencies]
FROM AdventureWorks2025.Sales.Currency;
GO
/*
В этом случае результат будет иметь вид:

       All currencies
       AED, AFA, ALL, AMD, ANG, AOA, ARS, ATS, AUD, AWG, AZM, BBD, BDT, BEF, BGN, BHD, BND, BOB, BRL, BSD, BTN, CAD, CHF, CLP, CNY, COP, CRC, CYP, CZK, DEM, DKK, DOP, DZD, EEK, EGP, ESP, EUR, FIM, FJD, FRF, GBP, GHC, GRD, GTQ, HKD, HRK, HUF, IDR, IEP, ILS, INR, ISK, ITL, JMD, JOD, JPY, KES, KRW, KWD, LBP, LKR, LTL, LVL, MAD, MTL, MUR, MVR, MXN, MYR, NAD, NGN, NLG, NOK, NPR, NZD, OMR, PAB, PEN, PHP, PKR, PLN, PLZ, PTE, PYG, ROL, RUB, RUR, SAR, SEK, SGD, SIT, SKK, SVC, THB, TND, TRL, TTD, TWD, USD, UYU, VEB, VND, XOF, ZAR, ZWD


### 2.10. Другие строковые функции
#### 2.10.1. STR(float_expression [, length[, decimal]]). Возвращает символьные данные, преобразованные из числовых данных
#### 2.10.2. QUOTENAME('character_string' [,'quote_character']). Возвращает Юникод-строку C разделителями, образуя из строки ввода правильный идентификатор C разделителем SQL Server
#### 2.10.3. STRING_ESCAPE( text , type ). Экранирует специальные символы в тексте и возвращает текст C экранированными символами.
#### 2.10.4. SOUNDEX(character_expression). Возвращает четырехсимвольный код (SOUNDEX) для оценки степени сходства двух строк.  
Функция SOUNDEX преобразует алфавитно-цифровую строку в 4-символьный код, чье значение зависит от способа звучания строки при произношении на английском языке. Первый символ кода является первым символом character_expression, преобразованным в верхний регистр. Второй, третий и четвертый символы кода являются числами, которые обозначают буквы в выражении. Буквы A, E, I, O, U, H, W и Y игнорируются, если только не являются первой буквой строки. Нули добавляются в конце при необходимости производить четырехсимвольный код. Дополнительные сведения о коде SOUNDEX см. в статье Система индексирования Soundex.
#### 2.10.5. DIFFERENCE (character_expression, character_expression). Функция DIFFERENCE сравнивает два разных значения SOUNDEX и возвращает целочисленный результат. Это значение указывает на степень сходства значений SOUNDEX по шкале от 0 до 4. Значение 0 указывает на слабое сходство значений SOUNDEX или его отсутствие; значение 4 указывает на сильное сходство или одинаковые значения SOUNDEX. 

## 3. Функции приведения и преобразования типов данных 
https://docs.microsoft.com/ru-ru/sql/t-sql/functions/conversion-functions-transact-sql?view=sql-server-ver16

Следующие функции поддерживают приведение и преобразование типов данных: CAST, CONVERT, PARSE, TRY_CAST, TRY_CONVERT, TRY_PARSE.

#### 3.1. Функции CAST ( expression AS data_type [ ( length ) ] ) и CONVERT ( data_type [ ( length ) ] , expression [ , style ] ). Преобразуют выражение одного типа данных в другой 


Например, нижеследующий запрос преобразует значение datetime (8 байтов), в date (3 байта), int (4 байта), float (8 байт).
*/
SELECT GETDATE(), CAST(GETDATE() AS date), CAST(GETDATE() AS int), CAST(GETDATE() AS float);
GO

-- Функция CONVERT(data_type [(length)], expression [, style]) похожа на функцию CAST, но имеет аргумент стиля,
-- не поддерживаемый функцией CAST. Например, приведенный ниже запрос может трактовать строку '01/02/2022' как
-- второе января 2022 года при выборе стиля 101 (стандарты США) или как первое января 2022 года при выборе стиля 104 (немецкий стандарт) см. рис. 49.

SELECT CONVERT(date, '01/02/2022', 101) AS [Стандарт США]
      , CONVERT(date, '01/02/2022', 104) AS [Стандарт немецкий]
      , CONVERT(float, '1.234', 101);
GO
/*
Подробнее https://docs.microsoft.com/ru-ru/sql/t-sql/functions/cast-and-convert-transact-sql?view=sql-server-ver16

#### 3.2. PARSE ( string_value AS data_type [ USING culture ] ). Возвращает результат выражения, преобразованный в требуемый тип данных в SQL Server.

culture – дополнительная строка, идентифицирующая культуру, поддерживаемую .NET Framewok, в которой форматируется string_value.
Если аргумент culture не указан, то используется язык текущего сеанса. Язык может быть задан неявно или явно C использованием инструкции SET LANGUAGE.

Например, запрос, аналогичный запросу, рассмотренному для функции CONVERT, C использованием функции преобразования PARSE будет иметь вид:
*/

SELECT PARSE('01/02/2019' AS date USING 'en-US') AS [Стандарт США]
      , PARSE('01/02/2019' AS date USING 'de-DE') AS [Стандарт немецкий];
GO
/*
Используйте инструкцию PARSE только для преобразования данных из строкового типа в типы даты или времени и числовой тип.
Для общих преобразований типов данных продолжайте использовать CAST и CONVERT. Следует учитывать, что разбор строкового значения приводит к некоторой потере производительности.

### 3.3. Функции безопасного преобразования типов
#### 3.3.1. TRY_CAST ( expression AS data_type [ ( length ) ] )
#### 3.3.2. TRY_CONVERT ( data_type [ ( length ) ], expression [, style ] )
#### 3.3.3. TRY_PARSE ( string_value AS data_type [ USING culture ] )

Функции TRY_CAST, TRY_CONVERT, TRY_PARSE подобны функциям CAST, CONVERT, PARSE в случае успешной конвертации, но при возникновении ошибки возвращают NULL.

Так запрос
*/
SELECT CAST('2019-02-29' AS date);
GO
/*
приводит к ошибке «Сообщение 241, уровень 16, состояние 1, строка 1. Ошибка преобразования даты или времени из символьной строки».

В то время как запрос
*/

SELECT TRY_CAST('2019-02-29' AS date);
GO
/*
возвращает NULL.

## 4. Математические функции

#### 4.1. ABS. Возвращает модуль числа
#### 4.2. COS, SIN, TAN, COT, ACOS, ASIN, ATAN. Возвращают соответственно cos x, sin x, tg x, ctg x, arccos x, arcsin x, arctg x
#### 4.3. EXP. Возвращает e^x
#### 4.4. SQRT. Возвращает корень квадратный из аргумента
#### 4.5. SQUARE. Возвращает квадрат указанного числа
#### 4.6. POWER. Возвращает значение указанного выражения, возведенное в заданную степень
#### 4.7. LOG, LOG10. Возвращает ln x и log10 x
#### 4.8. RAND. Возвращает случайное число от 0 до 1
#### 4.9. SIGN. Возвращает знак числа
#### 4.10. FLOOR. Возвращают целую часть числа
#### 4.11. CEILING. Отбрасывает дробную часть числа
#### 4.12. ROUND. Возвращают число, округленное до указанного количества десятичных разрядов
#### 4.13. RADIANS. Преобразует значение в градусах в радианы
#### 4.14. DEGREES. Преобразует значение в радианах в градусы

## 5. Логические функции
#### 5.1. CHOOSE ( index, val_1, val_2 [, val_n ] ). Возвращает элемент по указанному индексу из списка значений в SQL Server.
*/

SELECT CHOOSE (DATEPART(weekday, GETDATE()), 'пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс') AS [День недели];
GO
/*
#### 5.2.  IIF( boolean_expression, true_value, false_value ). В SQL Server возвращает одно из двух значений в зависимости от того, принимает логическое выражение значение true или false.

Сегментация товаров в зависимости от цены:
*/

SELECT ProductID AS [Код товара]
       , Name AS Название
       , ListPrice AS Цена
       , IIF( ListPrice > 1000, 'Премиум сегмент', IIF(ListPrice > 200, 'Средне-ценовой сегмент', IIF(ListPrice > 0, 'Сегмент эконом предложений','Нет в наличии') ) ) AS Сегмент
FROM AdventureWorks2025.Production.Product
ORDER BY Название;
GO

-- Предыдущий запрос через выражение CASE:

SELECT ProductID AS [Код товара]
       , Name AS Название
       , ListPrice AS Цена
       , CASE 
             WHEN ListPrice > 1000 THEN 'Премиум сегмент'
             WHEN ListPrice > 200  THEN 'Средне-ценовой сегмент'
             WHEN ListPrice > 0    THEN 'Сегмент эконом предложений'
             ELSE 'Нет в наличии'
         END AS Сегмент
FROM AdventureWorks2025.Production.Product
ORDER BY Название;
GO
/*
## 6. Другие функции

Кроме вышеперечисленных функций в Transact-SQL доступны функции следующих категорий: 
- функции наборов строк, 
- агрегатные функции, 
- ранжирующие функции, 
- функции конфигурации, 
- функции работы C курсорами, 
- функции метаданных, 
- функции безопасности, 
- системные функции, 
- системные статистические функции, 
- функции для работы C типами данных text и image.
*/
SELECT *
FROM [sql-ex]..Product AS P
      INNER JOIN [sql-ex]..Laptop AS L ON P.model = L.model

SELECT *
FROM [sql-ex]..Product AS P
      LEFT OUTER JOIN [sql-ex]..Laptop AS L ON P.model = L.model

SELECT *
FROM [sql-ex]..Product AS P
      RIGHT OUTER JOIN [sql-ex]..Laptop AS L ON P.model = L.model

SELECT *
FROM [sql-ex]..Product AS P
      FULL OUTER JOIN [sql-ex]..Laptop AS L ON P.model = L.model

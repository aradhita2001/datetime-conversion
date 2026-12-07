        
        WITH DateTimeTables AS
        (
            SELECT
                t.object_id,
                t.name AS TableName,
                COUNT(*) AS DateTimeColumns
            FROM sys.tables t
            JOIN sys.columns c
                ON c.object_id = t.object_id
            JOIN sys.types ty
                ON ty.user_type_id = c.user_type_id
            WHERE ty.name = 'datetime'
            GROUP BY
                t.object_id,
                t.name
        ),
        TableWeight AS
        (
            SELECT
                d.object_id,
                d.TableName,
                p.TotalRows,
                d.DateTimeColumns,
                (p.TotalRows * d.DateTimeColumns) AS ConversionWeight
            FROM DateTimeTables d
            CROSS APPLY
            (
                SELECT SUM(sp.rows) AS TotalRows
                FROM sys.partitions sp
                WHERE sp.object_id = d.object_id
                  AND sp.index_id IN (0,1)
            ) p
        )
         
        SELECT
            t.name AS TableName,
            c.name AS ColumnName,
         
            CASE
                WHEN c.is_nullable = 1
                    THEN 'NULL'
                ELSE 'NOT NULL'
            END AS Nullability,
         
            'ALTER TABLE [dbo].[' +
            t.name +
            '] ALTER COLUMN [' +
            c.name +
            '] DATETIME2 ' +
            CASE
                WHEN c.is_nullable = 1
                    THEN 'NULL;'
                ELSE 'NOT NULL;'
            END AS AlterStatement
         
        FROM sys.tables t
        JOIN sys.columns c
            ON t.object_id = c.object_id
        JOIN sys.types ty
            ON c.user_type_id = ty.user_type_id
        JOIN dbo.maxtable mt
            ON LOWER(mt.tablename) = t.name
        JOIN TableWeight tw
            ON tw.object_id = t.object_id
        WHERE ty.name = 'datetime'
        ORDER BY
            tw.ConversionWeight DESC,
            t.name,
            c.column_id;


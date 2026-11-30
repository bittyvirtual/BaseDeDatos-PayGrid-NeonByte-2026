USE PayGrid;


GO
SET STATISTICS IO ON;

USE PayGrid;


GO
IF EXISTS (SELECT name
           FROM   sys.indexes
           WHERE  name = 'IX_Gasto_Actividad_Estado'
                  AND object_id = OBJECT_ID('dbo.Gasto'))
    DROP INDEX IX_Gasto_Actividad_Estado
        ON dbo.Gasto;

USE PayGrid;


GO
/* 2. Consulta crítica (HU10/HU12): total vigente de una actividad.
      Antes del índice: revisar plan de ejecución. */
SET STATISTICS IO OFF;


GO
SELECT SUM(g.monto_total) AS total
FROM   Gasto AS g
WHERE  g.id_actividad = 3
       AND g.id_estado_gasto IN (SELECT id_estado_gasto
                                 FROM   Estado_Gasto
                                 WHERE  afecta_saldo = 1);

SET STATISTICS IO OFF;


GO
/* 3. Índices no agrupados. El primero es compuesto: su prefijo izquierdo (id_actividad)
      coincide con el filtro más usado. */
USE PayGrid;


GO
CREATE NONCLUSTERED INDEX IX_Gasto_Actividad_Estado
    ON Gasto(id_actividad, id_estado_gasto);

CREATE NONCLUSTERED INDEX IX_Distribucion_Participante
    ON Distribucion_Gasto(id_participante_actividad);

CREATE NONCLUSTERED INDEX IX_Pago_Actividad_Estado
    ON Pago(id_actividad, id_estado_pago);


GO
/* 4. Misma consulta después del índice: verificar operador elegido */
SELECT SUM(g.monto_total) AS total
FROM   Gasto AS g
WHERE  g.id_actividad = 3
       AND g.id_estado_gasto IN (SELECT id_estado_gasto
                                 FROM   Estado_Gasto
                                 WHERE  afecta_saldo = 1);


GO
SET STATISTICS IO OFF;

USE PayGrid;


GO
SELECT (SELECT COUNT(*)
        FROM   PayGrid.sys.tables) AS tablas,
       (SELECT COUNT(*)
        FROM   PayGrid.sys.objects
        WHERE  type IN ('FN', 'IF', 'TF')) AS funciones,
       (SELECT COUNT(*)
        FROM   PayGrid.sys.procedures) AS procedimientos,
       (SELECT COUNT(*)
        FROM   PayGrid.sys.triggers
        WHERE  parent_class = 1) AS triggers;
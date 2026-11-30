USE PayGrid;


GO
-- FN01–FN06, SP01–SP07, TR01–TR04. Solo definiciones.
/* FN01 - HU10: saldo neto de un usuario dentro de una actividad (función escalar).
   Positivo = le deben dinero; negativo = debe dinero. */
CREATE OR ALTER FUNCTION dbo.fn_saldo_neto
(@id_actividad INT, @id_usuario INT)
RETURNS DECIMAL (10, 2)
AS
BEGIN
       DECLARE @pagado AS DECIMAL (10, 2), @asignado AS DECIMAL (10, 2), @enviado AS DECIMAL (10, 2), @recibido AS DECIMAL (10, 2);
       -- lo que el usuario pagó en gastos vigentes
       SELECT @pagado = SUM(g.monto_total)
       FROM   Gasto AS g
              INNER JOIN
              Estado_Gasto AS eg
              ON g.id_estado_gasto = eg.id_estado_gasto
       WHERE  g.id_actividad = @id_actividad
              AND g.id_usuario_pagador = @id_usuario
              AND eg.afecta_saldo = 1;
       -- la parte de los gastos que le corresponde asumir
       SELECT @asignado = SUM(d.monto_asignado)
       FROM   Distribucion_Gasto AS d
              INNER JOIN
              Gasto AS g
              ON d.id_gasto = g.id_gasto
              INNER JOIN
              Estado_Gasto AS eg
              ON g.id_estado_gasto = eg.id_estado_gasto
              INNER JOIN
              Participante_Actividad AS pa
              ON d.id_participante_actividad = pa.id_participante_actividad
       WHERE  g.id_actividad = @id_actividad
              AND pa.id_usuario = @id_usuario
              AND pa.id_actividad = @id_actividad
              AND eg.afecta_saldo = 1;
       -- pagos confirmados que envió y que recibió
       SELECT @enviado = SUM(p.monto)
       FROM   Pago AS p
              INNER JOIN
              Estado_Pago AS ep
              ON p.id_estado_pago = ep.id_estado_pago
       WHERE  p.id_actividad = @id_actividad
              AND p.id_usuario_origen = @id_usuario
              AND ep.nombre = 'CONFIRMADO';
       SELECT @recibido = SUM(p.monto)
       FROM   Pago AS p
              INNER JOIN
              Estado_Pago AS ep
              ON p.id_estado_pago = ep.id_estado_pago
       WHERE  p.id_actividad = @id_actividad
              AND p.id_usuario_destino = @id_usuario
              AND ep.nombre = 'CONFIRMADO';
       IF @pagado IS NULL
              SET @pagado = 0;
       IF @asignado IS NULL
              SET @asignado = 0;
       IF @enviado IS NULL
              SET @enviado = 0;
       IF @recibido IS NULL
              SET @recibido = 0;
       RETURN @pagado - @asignado + @enviado - @recibido;
END


GO
/* FN02 - HU12: total gastado en una actividad, solo gastos que afectan saldo (función escalar) */
CREATE OR ALTER FUNCTION dbo.fn_total_actividad
(@id_actividad INT)
RETURNS DECIMAL (10, 2)
AS
BEGIN
       DECLARE @total AS DECIMAL (10, 2);
       SELECT @total = SUM(g.monto_total)
       FROM   Gasto AS g
              INNER JOIN
              Estado_Gasto AS eg
              ON g.id_estado_gasto = eg.id_estado_gasto
       WHERE  g.id_actividad = @id_actividad
              AND eg.afecta_saldo = 1;
       IF @total IS NULL
              SET @total = 0;
       RETURN @total;
END


GO
/* FN03 - HU10: saldo de un usuario en cada actividad en la que participa
   (función con valores de tabla en línea) */
CREATE OR ALTER FUNCTION dbo.fn_balance_usuario
(@id_usuario INT)
RETURNS TABLE 
AS
RETURN 
       (SELECT a.id_actividad,
               a.nombre AS actividad,
               ea.nombre AS estado,
               m.simbolo AS moneda,
               dbo.fn_saldo_neto(a.id_actividad, @id_usuario) AS saldo_neto
        FROM   Participante_Actividad AS pa
               INNER JOIN
               Actividad AS a
               ON pa.id_actividad = a.id_actividad
               INNER JOIN
               Estado_Actividad AS ea
               ON a.id_estado_actividad = ea.id_estado_actividad
               INNER JOIN
               Moneda AS m
               ON a.id_moneda = m.id_moneda
        WHERE  pa.id_usuario = @id_usuario)



GO
/* FN04 - HU19: número de intentos fallidos de un usuario entre dos fechas (función escalar) */
CREATE OR ALTER FUNCTION dbo.fn_intentos_fallidos
(@id_usuario INT, @desde DATETIME, @hasta DATETIME)
RETURNS INT
AS
BEGIN
       DECLARE @n AS INT;
       SELECT @n = COUNT(1)
       FROM   Intento_Acceso
       WHERE  id_usuario = @id_usuario
              AND fue_exitoso = 0
              AND fecha_intento BETWEEN @desde AND @hasta;
       RETURN @n;
END


GO
/* FN05 - HU12: resumen de gastos por categoría de una actividad
   (función de tabla multisentencias) */
CREATE OR ALTER FUNCTION dbo.fn_resumen_categorias
(@id_actividad INT)
RETURNS 
       @tabla TABLE (
              categoria VARCHAR (100)  ,
              cantidad  INT            ,
              monto     DECIMAL (10, 2))
AS
BEGIN
       INSERT INTO @tabla
       SELECT   cg.nombre,
                COUNT(*),
                SUM(g.monto_total)
       FROM     Gasto AS g
                INNER JOIN
                Categoria_Gasto AS cg
                ON g.id_categoria_gasto = cg.id_categoria_gasto
                INNER JOIN
                Estado_Gasto AS eg
                ON g.id_estado_gasto = eg.id_estado_gasto
       WHERE    g.id_actividad = @id_actividad
                AND eg.afecta_saldo = 1
       GROUP BY cg.nombre;
       RETURN;
END


GO
/* FN06 - HU12: número de actividades que todavía admiten gastos (función escalar sin parámetros) */
CREATE OR ALTER FUNCTION dbo.fn_actividades_abiertas
( )
RETURNS INT
AS
BEGIN
       DECLARE @n AS INT;
       SELECT @n = COUNT(1)
       FROM   Actividad AS a
              INNER JOIN
              Estado_Actividad AS ea
              ON a.id_estado_actividad = ea.id_estado_actividad
       WHERE  ea.permite_nuevos_gastos = 1;
       RETURN @n;
END


GO
/* SP01 - HU10: recálculo del saldo de una actividad */
CREATE OR ALTER PROCEDURE dbo.usp_recalcular_saldos
@id_actividad INT
AS
BEGIN
       IF NOT EXISTS (SELECT id_actividad
                      FROM   Actividad
                      WHERE  id_actividad = @id_actividad)
              PRINT 'La actividad indicada no existe';
       ELSE
              UPDATE Participante_Actividad
              SET    saldo_neto_calculado = dbo.fn_saldo_neto(id_actividad, id_usuario)
              WHERE  id_actividad = @id_actividad;
END


GO
/* SP02 - HU11: reporte de deudores de una actividad.
   Valor por defecto en @monto_minimo y parámetros OUTPUT con el resumen. */
CREATE OR ALTER PROCEDURE dbo.usp_reporte_deudores_actividad
@id_actividad INT, @monto_minimo DECIMAL (10, 2)=0, @cantidad INT OUTPUT, @deuda_total DECIMAL (10, 2) OUTPUT
AS
BEGIN
       BEGIN TRY
              SET @cantidad = 0;
              SET @deuda_total = 0;
              IF @monto_minimo IS NULL
                 OR @monto_minimo < 0
                     PRINT 'Monto minimo invalido';
              ELSE
                     IF NOT EXISTS (SELECT id_actividad
                                    FROM   Actividad
                                    WHERE  id_actividad = @id_actividad)
                            PRINT 'La actividad indicada no existe';
                     ELSE
                            BEGIN
                                   SELECT   u.nombres + ' ' + u.apellidos AS deudor,
                                            dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario) AS saldo
                                   FROM     Participante_Actividad AS pa
                                            INNER JOIN
                                            Usuario AS u
                                            ON pa.id_usuario = u.id_usuario
                                   WHERE    pa.id_actividad = @id_actividad
                                            AND dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario) < -@monto_minimo
                                   ORDER BY dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario);
                                   SELECT @cantidad = COUNT(*),
                                          @deuda_total = -SUM(dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario))
                                   FROM   Participante_Actividad AS pa
                                   WHERE  pa.id_actividad = @id_actividad
                                          AND dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario) < -@monto_minimo;
                                   IF @deuda_total IS NULL
                                          SET @deuda_total = 0;
                            END
       END TRY
       BEGIN CATCH
              SET @cantidad = 0;
              SET @deuda_total = 0;
              PRINT 'Error al generar el reporte de deudores';
       END CATCH
END


GO
/* SP03 - HU18: reporte de cobranza con CURSOR.
   Recorre a cada participante, clasifica su situación con IF...ELSE y
   registra un recordatorio a quienes deben más de @umbral. */
CREATE OR ALTER PROCEDURE dbo.usp_reporte_cobranza_cursor
@id_actividad INT, @umbral DECIMAL (10, 2)=10
AS
BEGIN
       DECLARE @id AS INT, @nombre AS VARCHAR (201), @saldo AS DECIMAL (10, 2);
       DECLARE @avisos AS INT, @deuda AS DECIMAL (10, 2);
       DECLARE @moneda AS VARCHAR (3), @declarado AS INT, @abierto AS INT;
       SET @declarado = 0;
       SET @abierto = 0;
       SELECT @moneda = m.codigo_iso
       FROM   Actividad AS a
              INNER JOIN
              Moneda AS m
              ON m.id_moneda = a.id_moneda
       WHERE  a.id_actividad = @id_actividad;
       SET @avisos = 0;
       SET @deuda = 0;
       IF @moneda IS NULL
          OR @umbral IS NULL
          OR @umbral < 0
              PRINT 'Actividad o umbral invalido';
       ELSE
              BEGIN
                     BEGIN TRY
                            BEGIN TRANSACTION;
                            -- [1] Declaración
                            DECLARE cparticipante CURSOR
                                   FOR SELECT u.id_usuario,
                                              u.nombres + ' ' + u.apellidos,
                                              dbo.fn_saldo_neto(pa.id_actividad, pa.id_usuario)
                                       FROM   Participante_Actividad AS pa
                                              INNER JOIN
                                              Usuario AS u
                                              ON pa.id_usuario = u.id_usuario
                                       WHERE  pa.id_actividad = @id_actividad
                                              AND pa.estado_participacion = 'ACTIVO';
                            SET @declarado = 1;
                            -- [2] Apertura
                            OPEN cparticipante;
                            SET @abierto = 1;
                            -- [3] Primera lectura
                            FETCH cparticipante INTO @id, @nombre, @saldo;
                            -- [4] Bucle de control
                            WHILE (@@FETCH_STATUS = 0)
                                   BEGIN
                                          IF @saldo < -@umbral
                                                 BEGIN
                                                        INSERT  INTO Notificacion (
                                                               id_usuario_destinatario,
                                                               id_actividad,
                                                               tipo_notificacion,
                                                               titulo,
                                                               mensaje
                                                        )
                                                        VALUES                    (@id, @id_actividad, 'RECORDATORIO_COBRO', 'Tienes un pago pendiente', 'Debes ' + @moneda + ' ' + Str(-@saldo, 10, 2) + ' en la actividad');
                                                        PRINT @nombre + ': DEUDOR, debe ' + Str(-@saldo, 10, 2) + ' (recordatorio registrado)';
                                                        SET @avisos = @avisos + 1;
                                                 END
                                          ELSE
                                                 IF @saldo < 0
                                                        PRINT @nombre + ': DEUDOR MENOR, debe ' + Str(-@saldo, 10, 2);
                                                 ELSE
                                                        IF @saldo > 0
                                                               PRINT @nombre + ': ACREEDOR, le deben ' + Str(@saldo, 10, 2);
                                                        ELSE
                                                               PRINT @nombre + ': AL DIA';
                                          IF @saldo < 0
                                                 SET @deuda = @deuda - @saldo; -- Acumulación
                                          -- [5] Siguiente lectura
                                          FETCH cparticipante INTO @id, @nombre, @saldo;
                                   END
                            -- [6] Cierre y liberación
                            CLOSE cparticipante;
                            SET @abierto = 0;
                            DEALLOCATE cparticipante;
                            SET @declarado = 0;
                            COMMIT TRANSACTION;
                            PRINT 'Recordatorios registrados: ' + Str(@avisos);
                            PRINT 'Deuda total pendiente: ' + Str(@deuda, 10, 2);
                     END TRY
                     BEGIN CATCH
                            IF @abierto = 1
                                   CLOSE cparticipante;
                            IF @declarado = 1
                                   DEALLOCATE cparticipante;
                            IF @@TRANCOUNT > 0
                                   ROLLBACK;
                            PRINT 'Error al generar la cobranza';
                     END CATCH
              END
END


GO
/* SP04 - HU05: registra un gasto y lo divide en partes iguales entre los participantes activos.
   Devuelve el código del gasto nuevo en un parámetro OUTPUT. */
CREATE OR ALTER PROCEDURE dbo.usp_registrar_gasto_partes_iguales
@id_actividad INT, @id_usuario_pagador INT, @id_categoria_gasto INT, @concepto VARCHAR (200), @monto_total DECIMAL (10, 2), @id_gasto_nuevo INT OUTPUT
AS
BEGIN
       DECLARE @n AS INT, @cuota AS DECIMAL (10, 2), @pct AS DECIMAL (5, 2);
       SET @id_gasto_nuevo = NULL;
       IF @monto_total IS NULL
          OR @monto_total <= 0
          OR @concepto IS NULL
              PRINT 'El monto del gasto debe ser mayor que cero';
       ELSE
              IF NOT EXISTS (SELECT pa.id_usuario
                             FROM   Participante_Actividad AS pa
                                    INNER JOIN
                                    Actividad AS a
                                    ON a.id_actividad = pa.id_actividad
                                    INNER JOIN
                                    Estado_Actividad AS ea
                                    ON ea.id_estado_actividad = a.id_estado_actividad
                             WHERE  pa.id_actividad = @id_actividad
                                    AND pa.id_usuario = @id_usuario_pagador
                                    AND pa.estado_participacion = 'ACTIVO'
                                    AND ea.permite_nuevos_gastos = 1)
                     PRINT 'Actividad o pagador no habilitado';
              ELSE
                     BEGIN
                            SELECT @n = COUNT(*)
                            FROM   Participante_Actividad
                            WHERE  id_actividad = @id_actividad
                                   AND estado_participacion = 'ACTIVO';
                            SET @cuota = @monto_total / @n;
                            SET @pct = 100.0 / @n;
                            IF @cuota <= 0
                               OR @monto_total - @cuota * (@n - 1) <= 0
                                   PRINT 'Importe insuficiente para cuotas positivas';
                            ELSE
                                   IF @pct <= 0
                                      OR 100 - @pct * (@n - 1) <= 0
                                          PRINT 'Porcentaje de reparto invalido';
                                   ELSE
                                          BEGIN
                                                 BEGIN TRY
                                                        BEGIN TRANSACTION;
                                                        -- TR01 vuelve a verificar las reglas
                                                        INSERT  INTO Gasto (
                                                               id_actividad,
                                                               id_usuario_pagador,
                                                               id_categoria_gasto,
                                                               id_estado_gasto,
                                                               id_tipo_division,
                                                               concepto,
                                                               monto_total
                                                        )
                                                        VALUES             (@id_actividad, @id_usuario_pagador, @id_categoria_gasto, (SELECT id_estado_gasto
                                                                                                                                      FROM   Estado_Gasto
                                                                                                                                      WHERE  nombre = 'VALIDO'), (SELECT id_tipo_division
                                                                                                                                                                  FROM   Tipo_Division
                                                                                                                                                                  WHERE  nombre = 'PARTES_IGUALES'), @concepto, @monto_total);
                                                        SET @id_gasto_nuevo = SCOPE_IDENTITY();
                                                        -- cuota de cada participante distinto del pagador
                                                        INSERT INTO Distribucion_Gasto (
                                                               id_gasto,
                                                               id_participante_actividad,
                                                               porcentaje_asignado,
                                                               monto_asignado,
                                                               esta_pagado
                                                        )
                                                        SELECT @id_gasto_nuevo,
                                                               pa.id_participante_actividad,
                                                               @pct,
                                                               @cuota,
                                                               0
                                                        FROM   Participante_Actividad AS pa
                                                        WHERE  pa.id_actividad = @id_actividad
                                                               AND pa.estado_participacion = 'ACTIVO'
                                                               AND pa.id_usuario <> @id_usuario_pagador;
                                                        -- el pagador asume la diferencia para que la suma sea exactamente el total
                                                        INSERT INTO Distribucion_Gasto (
                                                               id_gasto,
                                                               id_participante_actividad,
                                                               porcentaje_asignado,
                                                               monto_asignado,
                                                               esta_pagado
                                                        )
                                                        SELECT @id_gasto_nuevo,
                                                               pa.id_participante_actividad,
                                                               100 - @pct * (@n - 1),
                                                               @monto_total - @cuota * (@n - 1),
                                                               1
                                                        FROM   Participante_Actividad AS pa
                                                        WHERE  pa.id_actividad = @id_actividad
                                                               AND pa.id_usuario = @id_usuario_pagador;
                                                        EXECUTE dbo.usp_recalcular_saldos @id_actividad;
                                                        COMMIT TRANSACTION;
                                                        PRINT 'Gasto registrado. Cuota por participante: ' + Str(@cuota, 10, 2);
                                                 END TRY
                                                 BEGIN CATCH
                                                        SET @id_gasto_nuevo = NULL;
                                                        IF @@TRANCOUNT > 0
                                                               ROLLBACK;
                                                        PRINT 'Error al registrar el gasto';
                                                 END CATCH
                                          END
                     END
END


GO
/* SP05 - HU16: anulación de un gasto mediante borrado lógico.
   Registra el ajuste (el trigger TR02 lo copia a la auditoría) y recalcula saldos. */
CREATE OR ALTER PROCEDURE dbo.usp_anular_gasto
@id_gasto INT, @id_admin INT, @motivo VARCHAR (300), @id_reporte INT=NULL
AS
BEGIN
       DECLARE @estado AS VARCHAR (50), @monto AS DECIMAL (10, 2), @id_actividad AS INT;
       SELECT @estado = eg.nombre,
              @monto = g.monto_total,
              @id_actividad = g.id_actividad
       FROM   Gasto AS g
              INNER JOIN
              Estado_Gasto AS eg
              ON g.id_estado_gasto = eg.id_estado_gasto
       WHERE  g.id_gasto = @id_gasto;
       IF NOT EXISTS (SELECT ur.id_usuario
                      FROM   Usuario_Rol AS ur
                             INNER JOIN
                             Rol AS r
                             ON ur.id_rol = r.id_rol
                      WHERE  ur.id_usuario = @id_admin
                             AND r.nombre = 'ADMIN_GENERAL'
                             AND ur.estado_activo = 1
                             AND ur.id_usuario IN (SELECT id_usuario
                                                   FROM   Usuario
                                                   WHERE  estado_usuario = 'ACTIVO'))
              PRINT 'Solo un administrador general puede anular gastos';
       ELSE
              IF @estado IS NULL
                     PRINT 'El gasto no existe';
              ELSE
                     IF @motivo IS NULL
                            PRINT 'Debe indicar el motivo';
                     ELSE
                            IF @id_reporte IS NOT NULL
                               AND NOT EXISTS (SELECT id_reporte
                                               FROM   Reporte_Incidencia
                                               WHERE  id_reporte = @id_reporte
                                                      AND id_gasto = @id_gasto
                                                      AND id_actividad = @id_actividad)
                                   PRINT 'La incidencia no corresponde al gasto';
                            ELSE
                                   IF @estado = 'ANULADO'
                                          PRINT 'El gasto ya se encuentra anulado';
                                   ELSE
                                          BEGIN
                                                 BEGIN TRY
                                                        BEGIN TRANSACTION;
                                                        UPDATE Gasto
                                                        SET    id_estado_gasto = (SELECT id_estado_gasto
                                                                                  FROM   Estado_Gasto
                                                                                  WHERE  nombre = 'ANULADO')
                                                        WHERE  id_gasto = @id_gasto;
                                                        INSERT  INTO Ajuste_Gasto (
                                                               id_gasto,
                                                               id_reporte,
                                                               id_usuario_administrador,
                                                               monto_anterior,
                                                               monto_nuevo,
                                                               motivo
                                                        )
                                                        VALUES                    (@id_gasto, @id_reporte, @id_admin, @monto, 0, @motivo);
                                                        IF @id_reporte IS NOT NULL
                                                               UPDATE Reporte_Incidencia
                                                               SET    estado_reporte   = 'RESUELTO',
                                                                      fecha_resolucion = GETDATE()
                                                               WHERE  id_reporte = @id_reporte;
                                                        EXECUTE dbo.usp_recalcular_saldos @id_actividad;
                                                        COMMIT TRANSACTION;
                                                        PRINT 'Gasto anulado. Monto liberado: ' + Str(@monto, 10, 2);
                                                 END TRY
                                                 BEGIN CATCH
                                                        IF @@TRANCOUNT > 0
                                                               ROLLBACK;
                                                        PRINT 'Error al anular el gasto';
                                                 END CATCH
                                          END
END


GO
/* SP06 - HU08: el acreedor confirma o rechaza un pago */
CREATE OR ALTER PROCEDURE dbo.usp_responder_pago
@id_pago INT, @id_usuario_acreedor INT, @confirmar BIT
AS
BEGIN
       DECLARE @destino AS INT, @origen AS INT, @estado AS VARCHAR (50), @id_actividad AS INT, @monto AS DECIMAL (10, 2);
       SELECT @destino = p.id_usuario_destino,
              @origen = p.id_usuario_origen,
              @estado = ep.nombre,
              @id_actividad = p.id_actividad,
              @monto = p.monto
       FROM   Pago AS p
              INNER JOIN
              Estado_Pago AS ep
              ON p.id_estado_pago = ep.id_estado_pago
       WHERE  p.id_pago = @id_pago;
       IF @destino IS NULL
              PRINT 'El pago no existe';
       ELSE
              IF @confirmar IS NULL
                 OR @id_usuario_acreedor IS NULL
                     PRINT 'Parametros invalidos';
              ELSE
                     IF @destino <> @id_usuario_acreedor
                            PRINT 'Solo el acreedor puede responder este pago';
                     ELSE
                            IF NOT EXISTS (SELECT id_usuario
                                           FROM   Participante_Actividad
                                           WHERE  id_actividad = @id_actividad
                                                  AND id_usuario = @origen)
                               OR NOT EXISTS (SELECT id_usuario
                                              FROM   Participante_Actividad
                                              WHERE  id_actividad = @id_actividad
                                                     AND id_usuario = @destino)
                                   PRINT 'Los usuarios deben pertenecer a la actividad';
                            ELSE
                                   IF @estado <> 'PENDIENTE'
                                          PRINT 'El pago ya fue respondido anteriormente';
                                   ELSE
                                          BEGIN
                                                 BEGIN TRY
                                                        BEGIN TRANSACTION;
                                                        IF @confirmar = 1
                                                               BEGIN
                                                                      UPDATE Pago
                                                                      SET    id_estado_pago     = (SELECT id_estado_pago
                                                                                                   FROM   Estado_Pago
                                                                                                   WHERE  nombre = 'CONFIRMADO'),
                                                                             fecha_confirmacion = GETDATE()
                                                                      WHERE  id_pago = @id_pago;
                                                                      INSERT  INTO Notificacion (
                                                                             id_usuario_destinatario,
                                                                             id_actividad,
                                                                             tipo_notificacion,
                                                                             titulo,
                                                                             mensaje
                                                                      )
                                                                      VALUES                    (@origen, @id_actividad, 'RESPUESTA_PAGO', 'Pago confirmado', 'Tu pago de ' + Str(@monto, 10, 2) + ' en la moneda de la actividad fue confirmado');
                                                               END
                                                        ELSE
                                                               BEGIN
                                                                      UPDATE Pago
                                                                      SET    id_estado_pago = (SELECT id_estado_pago
                                                                                               FROM   Estado_Pago
                                                                                               WHERE  nombre = 'RECHAZADO')
                                                                      WHERE  id_pago = @id_pago;
                                                                      INSERT  INTO Notificacion (
                                                                             id_usuario_destinatario,
                                                                             id_actividad,
                                                                             tipo_notificacion,
                                                                             titulo,
                                                                             mensaje
                                                                      )
                                                                      VALUES                    (@origen, @id_actividad, 'RESPUESTA_PAGO', 'Pago rechazado', 'Tu pago de ' + Str(@monto, 10, 2) + ' en la moneda de la actividad fue rechazado');
                                                               END
                                                        EXECUTE dbo.usp_recalcular_saldos @id_actividad;
                                                        COMMIT TRANSACTION;
                                                        IF @confirmar = 1
                                                               PRINT 'Pago confirmado';
                                                        ELSE
                                                               PRINT 'Pago rechazado';
                                                 END TRY
                                                 BEGIN CATCH
                                                        IF @@TRANCOUNT > 0
                                                               ROLLBACK;
                                                        PRINT 'Error al responder el pago';
                                                 END CATCH
                                          END
END


GO
/* SP07 - HU19: reporte de accesos sospechosos (subconsulta NOT IN + GROUP BY + HAVING) */
CREATE OR ALTER PROCEDURE dbo.usp_reporte_accesos_sospechosos
@desde DATETIME, @hasta DATETIME, @min_fallidos INT=3
AS
BEGIN
       BEGIN TRY
              IF @desde IS NULL
                 OR @hasta IS NULL
                 OR @desde > @hasta
                     PRINT 'Rango de fechas invalido';
              ELSE
                     IF @min_fallidos IS NULL
                        OR @min_fallidos <= 0
                            PRINT 'Umbral invalido';
                     ELSE
                            BEGIN
                                   SELECT   ia.direccion_ip,
                                            COUNT(*) AS intentos_fallidos,
                                            COUNT(DISTINCT ia.id_usuario) AS cuentas_distintas,
                                            MIN(ia.fecha_intento) AS primer_intento,
                                            MAX(ia.fecha_intento) AS ultimo_intento
                                   FROM     Intento_Acceso AS ia
                                   WHERE    ia.fue_exitoso = 0
                                            AND ia.fecha_intento BETWEEN @desde AND @hasta
                                            AND ia.direccion_ip NOT IN (SELECT DISTINCT direccion_ip
                                                                        FROM   Intento_Acceso
                                                                        WHERE  fue_exitoso = 1
                                                                               AND fecha_intento BETWEEN @desde AND @hasta)
                                   GROUP BY ia.direccion_ip
                                   HAVING   COUNT(*) >= @min_fallidos
                                   ORDER BY intentos_fallidos DESC;
                            END
       END TRY
       BEGIN CATCH
              PRINT 'Error al generar el reporte de accesos';
       END CATCH
END


GO
/* TR01 - HU05: impide registrar gastos en actividades que no admiten nuevos gastos
   o cuando el pagador no es participante activo de la actividad. */
CREATE OR ALTER TRIGGER dbo.TR_Gasto_ControlRegistro
       ON dbo.Gasto
       FOR INSERT
       AS BEGIN
                 IF EXISTS (SELECT i.id_gasto
                            FROM   Inserted AS i
                                   INNER JOIN
                                   Actividad AS a
                                   ON i.id_actividad = a.id_actividad
                                   INNER JOIN
                                   Estado_Actividad AS ea
                                   ON a.id_estado_actividad = ea.id_estado_actividad
                            WHERE  ea.permite_nuevos_gastos = 0)
                        BEGIN
                               PRINT 'La actividad no admite nuevos gastos en su estado actual';
                               ROLLBACK;
                        END
                 ELSE
                        IF EXISTS (SELECT i.id_gasto
                                   FROM   Inserted AS i
                                   WHERE  i.id_usuario_pagador NOT IN (SELECT pa.id_usuario
                                                                       FROM   Participante_Actividad AS pa
                                                                       WHERE  pa.id_actividad = i.id_actividad
                                                                              AND pa.estado_participacion = 'ACTIVO'))
                               BEGIN
                                      PRINT 'El pagador debe ser participante activo de la actividad';
                                      ROLLBACK;
                               END
          END


GO
/* TR02 - HU15: cada ajuste de un gasto queda registrado en la bitácora de auditoría */
CREATE OR ALTER TRIGGER dbo.TR_Ajuste_Auditoria
       ON dbo.Ajuste_Gasto
       FOR INSERT
       AS BEGIN
                 INSERT INTO Auditoria_Cambio (
                        id_usuario_administrador,
                        tabla_afectada,
                        id_registro_afectado,
                        accion,
                        valor_anterior,
                        valor_nuevo,
                        motivo
                 )
                 SELECT i.id_usuario_administrador,
                        'Ajuste_Gasto',
                        i.id_ajuste,
                        'INSERT',
                        'impacto financiero = ' + Str(i.monto_anterior, 10, 2),
                        'impacto financiero = ' + Str(i.monto_nuevo, 10, 2),
                        i.motivo
                 FROM   Inserted AS i;
          END


GO
/* TR03 - HU04: al aceptar una invitación, el invitado se incorpora como participante */
CREATE OR ALTER TRIGGER dbo.TR_Invitacion_Aceptada
       ON dbo.Invitacion
       FOR UPDATE
       AS BEGIN
                 IF UPDATE (estado_invitacion)
                        INSERT INTO Participante_Actividad (
                               id_actividad,
                               id_usuario,
                               es_organizador
                        )
                        SELECT i.id_actividad,
                               i.id_usuario_invitado,
                               0
                        FROM   Inserted AS i
                               INNER JOIN
                               Deleted AS d
                               ON i.id_invitacion = d.id_invitacion
                        WHERE  i.estado_invitacion = 'ACEPTADA'
                               AND d.estado_invitacion = 'PENDIENTE'
                               AND NOT EXISTS (SELECT pa.id_participante_actividad
                                               FROM   Participante_Actividad AS pa
                                               WHERE  pa.id_actividad = i.id_actividad
                                                      AND pa.id_usuario = i.id_usuario_invitado);
          END


GO
/* TR04 - HU17: protege el importe original y evita el borrado físico */
CREATE OR ALTER TRIGGER dbo.TR_Gasto_ProtegerMonto
       ON dbo.Gasto
       FOR UPDATE, DELETE
       AS BEGIN
                 IF EXISTS (SELECT d.id_gasto
                            FROM   Deleted AS d
                            WHERE  NOT EXISTS (SELECT i.id_gasto
                                               FROM   Inserted AS i
                                               WHERE  i.id_gasto = d.id_gasto))
                        BEGIN
                               PRINT 'No se permite eliminar gastos. Use usp_anular_gasto.';
                               ROLLBACK;
                        END
                 ELSE
                        IF EXISTS (SELECT i.id_gasto
                                   FROM   Inserted AS i
                                          INNER JOIN
                                          Deleted AS d
                                          ON d.id_gasto = i.id_gasto
                                   WHERE  i.monto_total <> d.monto_total)
                               BEGIN
                                      PRINT 'El importe original no puede modificarse. Use usp_anular_gasto.';
                                      ROLLBACK;
                               END
          END
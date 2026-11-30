USE PayGrid;


GO
-- IMPORTANTE: 
SELECT dbo.fn_saldo_neto(3, 2) AS saldo_gonzalo_paracas,
       dbo.fn_total_actividad(3) AS total_paracas,
       dbo.fn_intentos_fallidos(8, '2026-11-20 12:00', '2026-11-21 12:00') AS fallidos_sebastian;


GO
SELECT *
FROM   dbo.fn_balance_usuario(1);


GO
SELECT *
FROM   dbo.fn_resumen_categorias(3);


GO
PRINT dbo.fn_actividades_abiertas();


GO
EXECUTE dbo.usp_recalcular_saldos 1;

EXECUTE dbo.usp_recalcular_saldos 2;

EXECUTE dbo.usp_recalcular_saldos 3;

EXECUTE dbo.usp_recalcular_saldos 4;

EXECUTE dbo.usp_recalcular_saldos 5;

EXECUTE dbo.usp_recalcular_saldos 6;

SELECT   id_actividad,
         SUM(saldo_neto_calculado) AS suma_saldos
FROM     Participante_Actividad
GROUP BY id_actividad;


GO
DECLARE @q AS INT, @m AS DECIMAL (10, 2);

EXECUTE dbo.usp_reporte_deudores_actividad @id_actividad = 3, @monto_minimo = 0, @cantidad = @q OUTPUT, @deuda_total = @m OUTPUT;

PRINT 'Cantidad de deudores: ' + Str(@q);

PRINT 'Deuda total: ' + Str(@m, 10, 2);

EXECUTE dbo.usp_reporte_deudores_actividad 3, -10, @q OUTPUT, @m OUTPUT;

-- caso de error: actividad inexistente
EXECUTE dbo.usp_reporte_deudores_actividad @id_actividad = 99, @cantidad = @q OUTPUT, @deuda_total = @m OUTPUT;


GO
EXECUTE dbo.usp_reporte_accesos_sospechosos '2026-11-01', '2026-11-30 23:59:59', 3;

EXECUTE dbo.usp_reporte_accesos_sospechosos '2026-11-30', '2026-11-01', 3;


GO
-- SP03
BEGIN TRANSACTION;

EXECUTE dbo.usp_reporte_cobranza_cursor @id_actividad = 5, @umbral = 50;

SELECT id_usuario_destinatario,
       tipo_notificacion,
       titulo,
       mensaje
FROM   Notificacion
WHERE  id_actividad = 5
       AND tipo_notificacion = 'RECORDATORIO_COBRO';

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
-- SP04
BEGIN TRANSACTION;

DECLARE @nuevo AS INT;

EXECUTE dbo.usp_registrar_gasto_partes_iguales @id_actividad = 1, @id_usuario_pagador = 4, @id_categoria_gasto = 2, @concepto = 'Taxi adicional', @monto_total = 20.00, @id_gasto_nuevo = @nuevo OUTPUT;

SELECT id_participante_actividad,
       monto_asignado,
       esta_pagado
FROM   Distribucion_Gasto
WHERE  id_gasto = @nuevo;

SELECT @nuevo AS id_gasto_nuevo,
       SUM(monto_asignado) AS suma_cuotas
FROM   Distribucion_Gasto
WHERE  id_gasto = @nuevo;

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
DECLARE @nuevo AS INT;

EXECUTE dbo.usp_registrar_gasto_partes_iguales 3, 5, 1, 'Prueba actividad cerrada a gastos', 20.00, @nuevo OUTPUT;

SELECT @nuevo AS id_gasto_nuevo;


GO
-- SP05 y TR02 juntos
BEGIN TRANSACTION;

EXECUTE dbo.usp_anular_gasto @id_gasto = 9, @id_admin = 13, @motivo = 'Prueba sin permisos'; -- soporte básico

EXECUTE dbo.usp_anular_gasto @id_gasto = 9, @id_admin = 15, @motivo = 'Monto del tour no coincide con el ticket', @id_reporte = 1;

-- Ejecutar después de SP05 en una copia de prueba.
SELECT   tabla_afectada,
         id_registro_afectado,
         accion,
         valor_anterior,
         valor_nuevo,
         motivo
FROM     Auditoria_Cambio
WHERE    tabla_afectada = 'Ajuste_Gasto'
ORDER BY id_auditoria DESC;

SELECT dbo.fn_total_actividad(3) AS total_paracas_despues;

EXECUTE dbo.usp_anular_gasto 9, 15, 'Prueba repetida', 1;

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
-- SP06
BEGIN TRANSACTION;

EXECUTE dbo.usp_responder_pago @id_pago = 3, @id_usuario_acreedor = 1, @confirmar = 1;

EXECUTE dbo.usp_responder_pago @id_pago = 8, @id_usuario_acreedor = 1, @confirmar = 1; -- no es el acreedor

EXECUTE dbo.usp_responder_pago @id_pago = 8, @id_usuario_acreedor = 6, @confirmar = 0;

SELECT p.id_pago,
       ep.nombre AS estado
FROM   Pago AS p
       INNER JOIN
       Estado_Pago AS ep
       ON p.id_estado_pago = ep.id_estado_pago
WHERE  p.id_pago IN (3, 8);

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
-- TR03
BEGIN TRANSACTION;

UPDATE Invitacion
SET    estado_invitacion = 'ACEPTADA',
       fecha_respuesta   = GETDATE()
WHERE  id_invitacion = 13;

SELECT pa.id_actividad,
       u.nombres,
       pa.es_organizador
FROM   Participante_Actividad AS pa
       INNER JOIN
       Usuario AS u
       ON u.id_usuario = pa.id_usuario
WHERE  pa.id_actividad = 6;

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
-- TR01
-- Ejecutar cada caso por separado en una base de prueba.
INSERT  INTO Gasto (
    id_actividad,
    id_usuario_pagador,
    id_categoria_gasto,
    id_estado_gasto,
    id_tipo_division,
    concepto,
    monto_total
)
VALUES             (3, 5, 1, 1, 1, 'Helados', 30.00);


GO
INSERT  INTO Gasto (
    id_actividad,
    id_usuario_pagador,
    id_categoria_gasto,
    id_estado_gasto,
    id_tipo_division,
    concepto,
    monto_total
)
VALUES             (1, 7, 1, 1, 1, 'Gaseosas', 15.00);


GO
-- TR04
UPDATE Gasto
SET    monto_total = 999
WHERE  id_gasto = 1;


GO
SELECT id_gasto,
       concepto,
       monto_total
FROM   Gasto
WHERE  id_gasto = 1;


GO
DELETE Gasto
WHERE  id_gasto = 14;


GO
SELECT id_gasto
FROM   Gasto
WHERE  id_gasto = 14;


GO
-- TR04: prueba directa sin FK dependientes. El trigger revierte también el INSERT de prueba.
BEGIN TRANSACTION;

INSERT  INTO Gasto (
    id_actividad,
    id_usuario_pagador,
    id_categoria_gasto,
    id_estado_gasto,
    id_tipo_division,
    concepto,
    monto_total
)
VALUES             (6, 7, 1, 1, 1, 'PRUEBA TR04 SIN DEPENDENCIAS', 1.00);

DELETE Gasto
WHERE  concepto = 'PRUEBA TR04 SIN DEPENDENCIAS';


GO
SELECT id_gasto
FROM   Gasto
WHERE  concepto = 'PRUEBA TR04 SIN DEPENDENCIAS';

IF @@TRANCOUNT > 0
    ROLLBACK;


GO
-- Diagnóstico final 
SELECT COUNT(*) AS tablas
FROM   sys.tables;

SELECT COUNT(*) AS funciones
FROM   sys.objects
WHERE  type IN ('FN', 'IF', 'TF');

SELECT COUNT(*) AS procedimientos
FROM   sys.procedures;

SELECT COUNT(*) AS triggers
FROM   sys.triggers
WHERE  parent_class = 1;

SELECT COUNT(*) AS gastos
FROM   Gasto;

SELECT COUNT(*) AS participantes
FROM   Participante_Actividad;

SELECT COUNT(*) AS distribuciones
FROM   Distribucion_Gasto;

SELECT COUNT(*) AS pagos
FROM   Pago;

SELECT   g.id_gasto,
         g.monto_total,
         SUM(d.monto_asignado) AS total_asignado
FROM     Gasto AS g
         LEFT OUTER JOIN
         Distribucion_Gasto AS d
         ON d.id_gasto = g.id_gasto
GROUP BY g.id_gasto, g.monto_total
HAVING   SUM(d.monto_asignado) <> g.monto_total
         OR COUNT(d.id_gasto) = 0;

SELECT   id_actividad,
         SUM(saldo_neto_calculado) AS suma_saldos
FROM     Participante_Actividad
GROUP BY id_actividad;
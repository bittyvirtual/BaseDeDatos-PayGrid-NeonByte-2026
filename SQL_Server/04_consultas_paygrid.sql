USE PayGrid;


GO
-- Inicializar saldos almacenados (SP01).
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
/* Q01 - HU12: historial de actividades con total gastado y número de participantes */
SELECT   a.id_actividad,
         a.nombre AS actividad,
         ca.nombre AS categoria,
         ea.nombre AS estado,
         COUNT(DISTINCT pa.id_participante_actividad) AS participantes,
         dbo.fn_total_actividad(a.id_actividad) AS total_gastado,
         m.codigo_iso AS moneda
FROM     Actividad AS a
         INNER JOIN
         Categoria_Actividad AS ca
         ON ca.id_categoria_actividad = a.id_categoria_actividad
         INNER JOIN
         Estado_Actividad AS ea
         ON ea.id_estado_actividad = a.id_estado_actividad
         INNER JOIN
         Moneda AS m
         ON m.id_moneda = a.id_moneda
         LEFT OUTER JOIN
         Participante_Actividad AS pa
         ON pa.id_actividad = a.id_actividad
WHERE    a.id_actividad IN (SELECT id_actividad
                            FROM   Participante_Actividad
                            WHERE  id_usuario = 1)
GROUP BY a.id_actividad, a.nombre, ca.nombre, ea.nombre, m.codigo_iso
ORDER BY m.codigo_iso, total_gastado DESC;


GO
/* Q02 - HU12: distribución del gasto por categoría dentro de una actividad (Viaje a Paracas) */
SELECT   cg.nombre AS categoria,
         COUNT(*) AS cantidad_gastos,
         SUM(g.monto_total) AS total,
         100 * SUM(g.monto_total) / (SELECT SUM(g2.monto_total)
                                     FROM   Gasto AS g2
                                            INNER JOIN
                                            Estado_Gasto AS eg2
                                            ON eg2.id_estado_gasto = g2.id_estado_gasto
                                     WHERE  g2.id_actividad = 3
                                            AND eg2.afecta_saldo = 1) AS porcentaje
FROM     Gasto AS g
         INNER JOIN
         Categoria_Gasto AS cg
         ON cg.id_categoria_gasto = g.id_categoria_gasto
         INNER JOIN
         Estado_Gasto AS eg
         ON eg.id_estado_gasto = g.id_estado_gasto
WHERE    g.id_actividad = 3
         AND eg.afecta_saldo = 1
GROUP BY cg.nombre
ORDER BY total DESC;


GO
/* Q03 - HU05: participantes de actividades abiertas que aún no han registrado ningún gasto */
SELECT   a.nombre AS actividad,
         u.nombres + ' ' + u.apellidos AS participante
FROM     Participante_Actividad AS pa
         INNER JOIN
         Actividad AS a
         ON a.id_actividad = pa.id_actividad
         INNER JOIN
         Estado_Actividad AS ea
         ON ea.id_estado_actividad = a.id_estado_actividad
         INNER JOIN
         Usuario AS u
         ON u.id_usuario = pa.id_usuario
WHERE    ea.permite_nuevos_gastos = 1
         AND pa.estado_participacion = 'ACTIVO'
         AND NOT EXISTS (SELECT 1
                         FROM   Gasto AS g
                                INNER JOIN
                                Estado_Gasto AS eg
                                ON eg.id_estado_gasto = g.id_estado_gasto
                         WHERE  g.id_actividad = pa.id_actividad
                                AND g.id_usuario_pagador = pa.id_usuario
                                AND eg.afecta_saldo = 1)
ORDER BY a.nombre, participante;


GO
/* Q04 - HU08: pagos pendientes de confirmación */
SELECT   p.id_pago,
         a.nombre AS actividad,
         o.nombres + ' ' + o.apellidos AS deudor,
         d.nombres + ' ' + d.apellidos AS acreedor,
         p.monto,
         mp.nombre AS metodo,
         p.fecha_pago
FROM     Pago AS p
         INNER JOIN
         Estado_Pago AS ep
         ON ep.id_estado_pago = p.id_estado_pago
         INNER JOIN
         Actividad AS a
         ON a.id_actividad = p.id_actividad
         INNER JOIN
         Usuario AS o
         ON o.id_usuario = p.id_usuario_origen
         INNER JOIN
         Usuario AS d
         ON d.id_usuario = p.id_usuario_destino
         INNER JOIN
         Metodo_Pago AS mp
         ON mp.id_metodo_pago = p.id_metodo_pago
WHERE    ep.nombre = 'PENDIENTE'
ORDER BY p.fecha_pago;


GO
/* Q05 - HU07: métodos de pago más utilizados en pagos confirmados */
SELECT   mp.nombre AS metodo,
         m.codigo_iso AS moneda,
         COUNT(*) AS pagos_confirmados,
         SUM(p.monto) AS monto_total,
         AVG(p.monto) AS ticket_promedio
FROM     Pago AS p
         INNER JOIN
         Actividad AS a
         ON a.id_actividad = p.id_actividad
         INNER JOIN
         Moneda AS m
         ON m.id_moneda = a.id_moneda
         INNER JOIN
         Metodo_Pago AS mp
         ON mp.id_metodo_pago = p.id_metodo_pago
WHERE    p.id_estado_pago = (SELECT id_estado_pago
                             FROM   Estado_Pago
                             WHERE  nombre = 'CONFIRMADO')
GROUP BY mp.nombre, m.codigo_iso
ORDER BY moneda, pagos_confirmados DESC, monto_total DESC;


GO
/* Q06 - HU02: estudiantes activos que participan en actividades y no tienen cuenta de cobro principal */
SELECT   DISTINCT u.id_usuario,
                  u.nombres + ' ' + u.apellidos AS estudiante,
                  u.correo
FROM     Usuario AS u
         INNER JOIN
         Participante_Actividad AS pa
         ON pa.id_usuario = u.id_usuario
         LEFT OUTER JOIN
         Cuenta_Cobro_Usuario AS c
         ON c.id_usuario = u.id_usuario
            AND c.es_principal = 1
WHERE    u.estado_usuario = 'ACTIVO'
         AND pa.estado_participacion = 'ACTIVO'
         AND u.id_usuario IN (SELECT ur.id_usuario
                              FROM   Usuario_Rol AS ur
                                     INNER JOIN
                                     Rol AS r
                                     ON r.id_rol = ur.id_rol
                              WHERE  r.nombre = 'ESTUDIANTE'
                                     AND ur.estado_activo = 1)
         AND c.id_cuenta_cobro IS NULL
ORDER BY u.id_usuario;


GO
/* Q07 - HU14: prioridad y antigüedad */
SELECT   1 AS orden_prioridad,
         r.id_reporte,
         ti.nombre AS tipo,
         ti.prioridad_sla,
         r.estado_reporte,
         rep.nombres + ' ' + rep.apellidos AS reportado_por,
         asg.nombres + ' ' + asg.apellidos AS asignado_a,
         r.fecha_reporte
FROM     Reporte_Incidencia AS r
         INNER JOIN
         Tipo_Incidencia AS ti
         ON ti.id_tipo_incidencia = r.id_tipo_incidencia
         INNER JOIN
         Usuario AS rep
         ON rep.id_usuario = r.id_usuario_reporta
         LEFT OUTER JOIN
         Usuario AS asg
         ON asg.id_usuario = r.id_usuario_asignado
WHERE    r.estado_reporte IN ('ABIERTO', 'EN_REVISION')
         AND ti.prioridad_sla = 'CRITICA'
UNION
SELECT   2 AS orden_prioridad,
         r.id_reporte,
         ti.nombre AS tipo,
         ti.prioridad_sla,
         r.estado_reporte,
         rep.nombres + ' ' + rep.apellidos AS reportado_por,
         asg.nombres + ' ' + asg.apellidos AS asignado_a,
         r.fecha_reporte
FROM     Reporte_Incidencia AS r
         INNER JOIN
         Tipo_Incidencia AS ti
         ON ti.id_tipo_incidencia = r.id_tipo_incidencia
         INNER JOIN
         Usuario AS rep
         ON rep.id_usuario = r.id_usuario_reporta
         LEFT OUTER JOIN
         Usuario AS asg
         ON asg.id_usuario = r.id_usuario_asignado
WHERE    r.estado_reporte IN ('ABIERTO', 'EN_REVISION')
         AND ti.prioridad_sla = 'ALTA'
UNION
SELECT   3 AS orden_prioridad,
         r.id_reporte,
         ti.nombre AS tipo,
         ti.prioridad_sla,
         r.estado_reporte,
         rep.nombres + ' ' + rep.apellidos AS reportado_por,
         asg.nombres + ' ' + asg.apellidos AS asignado_a,
         r.fecha_reporte
FROM     Reporte_Incidencia AS r
         INNER JOIN
         Tipo_Incidencia AS ti
         ON ti.id_tipo_incidencia = r.id_tipo_incidencia
         INNER JOIN
         Usuario AS rep
         ON rep.id_usuario = r.id_usuario_reporta
         LEFT OUTER JOIN
         Usuario AS asg
         ON asg.id_usuario = r.id_usuario_asignado
WHERE    r.estado_reporte IN ('ABIERTO', 'EN_REVISION')
         AND ti.prioridad_sla = 'MEDIA'
UNION
SELECT   4 AS orden_prioridad,
         r.id_reporte,
         ti.nombre AS tipo,
         ti.prioridad_sla,
         r.estado_reporte,
         rep.nombres + ' ' + rep.apellidos AS reportado_por,
         asg.nombres + ' ' + asg.apellidos AS asignado_a,
         r.fecha_reporte
FROM     Reporte_Incidencia AS r
         INNER JOIN
         Tipo_Incidencia AS ti
         ON ti.id_tipo_incidencia = r.id_tipo_incidencia
         INNER JOIN
         Usuario AS rep
         ON rep.id_usuario = r.id_usuario_reporta
         LEFT OUTER JOIN
         Usuario AS asg
         ON asg.id_usuario = r.id_usuario_asignado
WHERE    r.estado_reporte IN ('ABIERTO', 'EN_REVISION')
         AND ti.prioridad_sla = 'BAJA'
ORDER BY orden_prioridad, fecha_reporte;


GO
/* Q08 - HU15: bitácora de auditoría por administrador */
SELECT   u.nombres + ' ' + u.apellidos AS administrador,
         ac.tabla_afectada,
         ac.id_registro_afectado,
         ac.accion,
         ac.valor_anterior,
         ac.valor_nuevo,
         ac.motivo,
         ac.fecha_cambio
FROM     Auditoria_Cambio AS ac
         INNER JOIN
         Usuario AS u
         ON u.id_usuario = ac.id_usuario_administrador
ORDER BY ac.fecha_cambio DESC;


GO
/* Q09 - HU17: ajustes financieros aplicados y su impacto */
SELECT aj.id_ajuste,
       g.concepto,
       a.nombre AS actividad,
       aj.monto_anterior,
       aj.monto_nuevo,
       aj.monto_nuevo - aj.monto_anterior AS diferencia,
       aj.motivo,
       ti.nombre AS origen
FROM   Ajuste_Gasto AS aj
       INNER JOIN
       Gasto AS g
       ON g.id_gasto = aj.id_gasto
       INNER JOIN
       Actividad AS a
       ON a.id_actividad = g.id_actividad
       LEFT OUTER JOIN
       Reporte_Incidencia AS r
       ON r.id_reporte = aj.id_reporte
       LEFT OUTER JOIN
       Tipo_Incidencia AS ti
       ON ti.id_tipo_incidencia = r.id_tipo_incidencia;


GO
/* Q10 - HU18: usuarios con notificaciones sin leer */
SELECT   u.nombres + ' ' + u.apellidos AS usuario,
         COUNT(*) AS no_leidas,
         MAX(n.fecha_envio) AS ultima
FROM     Notificacion AS n
         INNER JOIN
         Usuario AS u
         ON u.id_usuario = n.id_usuario_destinatario
WHERE    n.leido = 0
GROUP BY u.id_usuario, u.nombres, u.apellidos
ORDER BY no_leidas DESC, ultima DESC;


GO
/* Q11 - HU06: gastos vigentes sin comprobante adjunto */
SELECT   g.id_gasto,
         m.codigo_iso AS moneda,
         a.nombre AS actividad,
         g.concepto,
         g.monto_total,
         u.nombres + ' ' + u.apellidos AS pagador
FROM     Gasto AS g
         INNER JOIN
         Actividad AS a
         ON a.id_actividad = g.id_actividad
         INNER JOIN
         Moneda AS m
         ON m.id_moneda = a.id_moneda
         INNER JOIN
         Usuario AS u
         ON u.id_usuario = g.id_usuario_pagador
         INNER JOIN
         Estado_Gasto AS eg
         ON eg.id_estado_gasto = g.id_estado_gasto
WHERE    eg.afecta_saldo = 1
         AND g.id_gasto NOT IN (SELECT cg.id_gasto
                                FROM   Comprobante_Gasto AS cg)
ORDER BY moneda, g.monto_total DESC;


GO
/* Q12 - HU09: gastos con más de un comentario (posibles disputas) */
SELECT   g.id_gasto,
         g.concepto,
         eg.nombre AS estado,
         COUNT(c.id_comentario) AS comentarios,
         MAX(c.fecha_comentario) AS ultimo_comentario
FROM     Gasto AS g
         INNER JOIN
         Comentario_Gasto AS c
         ON c.id_gasto = g.id_gasto
         INNER JOIN
         Estado_Gasto AS eg
         ON eg.id_estado_gasto = g.id_estado_gasto
GROUP BY g.id_gasto, g.concepto, eg.nombre
HAVING   COUNT(c.id_comentario) >= 2;


GO
/* Q13 - HU01: usuarios registrados por institución según el estado de su cuenta */
SELECT   ie.siglas,
         'ACTIVOS' AS grupo,
         COUNT(u.id_usuario) AS usuarios
FROM     Institucion_Educativa AS ie
         INNER JOIN
         Usuario AS u
         ON u.id_institucion = ie.id_institucion
WHERE    u.estado_usuario = 'ACTIVO'
GROUP BY ie.siglas
UNION
SELECT   ie.siglas,
         'RESTRINGIDOS',
         COUNT(u.id_usuario)
FROM     Institucion_Educativa AS ie
         INNER JOIN
         Usuario AS u
         ON u.id_institucion = ie.id_institucion
WHERE    u.estado_usuario IN ('INACTIVO', 'SUSPENDIDO', 'BLOQUEADO')
GROUP BY ie.siglas
ORDER BY ie.siglas, grupo;


GO
/* Q14 - HU04: invitaciones pendientes de respuesta por actividad */
SELECT   a.nombre AS actividad,
         inv.nombres + ' ' + inv.apellidos AS invitado,
         org.nombres + ' ' + org.apellidos AS invitado_por,
         i.fecha_envio
FROM     Invitacion AS i
         INNER JOIN
         Actividad AS a
         ON a.id_actividad = i.id_actividad
         INNER JOIN
         Usuario AS inv
         ON inv.id_usuario = i.id_usuario_invitado
         INNER JOIN
         Usuario AS org
         ON org.id_usuario = i.id_usuario_invitador
WHERE    i.estado_invitacion = 'PENDIENTE'
ORDER BY i.fecha_envio;


GO
/* Q15 - HU03: actividades cuyo gasto real supera el presupuesto estimado */
SELECT   a.nombre AS actividad,
         m.codigo_iso AS moneda,
         a.presupuesto_estimado,
         SUM(g.monto_total) AS total_real,
         SUM(g.monto_total) - a.presupuesto_estimado AS exceso
FROM     Actividad AS a
         INNER JOIN
         Moneda AS m
         ON m.id_moneda = a.id_moneda
         INNER JOIN
         Gasto AS g
         ON g.id_actividad = a.id_actividad
WHERE    g.id_estado_gasto IN (SELECT id_estado_gasto
                               FROM   Estado_Gasto
                               WHERE  afecta_saldo = 1)
GROUP BY a.id_actividad, a.nombre, a.presupuesto_estimado, m.codigo_iso
HAVING   SUM(g.monto_total) > a.presupuesto_estimado
ORDER BY moneda, exceso DESC;
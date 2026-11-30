USE PayGrid;


GO
/* Catálogos */
INSERT  INTO Institucion_Educativa (
    nombre,
    siglas,
    dominio_correo
)
VALUES                             ('Universidad Peruana de Ciencias Aplicadas', 'UPC', 'upc.edu.pe'),
                                   ('Pontificia Universidad Católica del Perú', 'PUCP', 'pucp.edu.pe'),
                                   ('Universidad de Lima', 'ULIMA', 'aloe.ulima.edu.pe'),
                                   ('Universidad Nacional de Ingeniería', 'UNI', 'uni.pe');

INSERT  INTO Rol (
    nombre,
    descripcion,
    nivel_privilegio
)
VALUES           ('ESTUDIANTE', 'Usuario final que crea actividades y registra gastos', 1),
                 ('SOPORTE_BASICO', 'Personal de mesa de ayuda con permisos de solo lectura', 2),
                 ('ADMIN_GENERAL', 'Administrador con permisos para ajustes y anulaciones', 3);

INSERT  INTO Metodo_Pago (
    nombre,
    descripcion,
    requiere_comprobante
)
VALUES                   ('Yape', 'Billetera digital BCP', 1),
                         ('Plin', 'Billetera digital interbancaria', 1),
                         ('Transferencia', 'Transferencia bancaria o interbancaria (CCI)', 1),
                         ('Efectivo', 'Pago en efectivo entre compañeros', 0);

INSERT  INTO Moneda (
    codigo_iso,
    nombre,
    simbolo
)
VALUES              ('PEN', 'Sol peruano', 'S/'),
                    ('USD', 'Dólar estadounidense', '$');

INSERT  INTO Categoria_Actividad (
    nombre,
    descripcion
)
VALUES                           ('Salida gastronómica', 'Almuerzos, cenas o salidas a comer'),
                                 ('Proyecto universitario', 'Compras de materiales para trabajos académicos'),
                                 ('Viaje grupal', 'Viajes y paseos entre compañeros'),
                                 ('Convivencia/Roommates', 'Gastos de vivienda compartida'),
                                 ('Deporte', 'Alquiler de canchas y actividades deportivas');

INSERT  INTO Estado_Actividad (
    nombre,
    descripcion,
    permite_nuevos_gastos
)
VALUES                        ('EN_PLANIFICACION', 'Actividad creada, aún sin realizarse', 1),
                              ('ACTIVA', 'Actividad en curso, admite gastos', 1),
                              ('EN_LIQUIDACION', 'Se están saldando deudas; no admite nuevos gastos', 0),
                              ('CERRADA', 'Todas las deudas fueron conciliadas', 0),
                              ('CANCELADA', 'Actividad cancelada', 0);

INSERT  INTO Categoria_Gasto (
    nombre,
    descripcion
)
VALUES                       ('Alimentación', 'Comidas y bebidas'),
                             ('Transporte/Movilidad', 'Taxis, pasajes, combustible'),
                             ('Materiales académicos', 'Impresiones, maquetas, útiles'),
                             ('Alquiler de local/cancha', 'Alquiler de espacios'),
                             ('Entretenimiento', 'Entradas, juegos, suscripciones'),
                             ('Hospedaje', 'Alojamiento en viajes');

INSERT  INTO Estado_Gasto (
    nombre,
    descripcion,
    afecta_saldo
)
VALUES                    ('VALIDO', 'Gasto vigente que suma a los saldos', 1),
                          ('OBSERVADO', 'Gasto en disputa, se mantiene en saldos hasta resolverse', 1),
                          ('ANULADO', 'Gasto anulado por borrado lógico; no afecta saldos', 0);

INSERT  INTO Tipo_Division (
    nombre,
    descripcion
)
VALUES                     ('PARTES_IGUALES', 'El monto se divide en partes iguales entre los participantes'),
                           ('MONTO_EXACTO', 'Cada participante asume un monto específico por consumo individual'),
                           ('PORCENTUAL', 'Cada participante asume un porcentaje del total');

INSERT  INTO Estado_Pago (
    nombre,
    descripcion
)
VALUES                   ('PENDIENTE', 'Pago registrado pendiente de confirmación del acreedor'),
                         ('CONFIRMADO', 'Pago confirmado por el acreedor'),
                         ('RECHAZADO', 'Pago rechazado por el acreedor'),
                         ('ANULADO', 'Pago anulado por un administrador');

INSERT  INTO Tipo_Incidencia (
    nombre,
    descripcion,
    prioridad_sla
)
VALUES                       ('Monto de gasto erróneo', 'El importe del gasto no coincide con el comprobante', 'ALTA'),
                             ('Pago no reconocido', 'El acreedor no reconoce el pago registrado', 'ALTA'),
                             ('Suplantación', 'Posible uso indebido de una cuenta', 'CRITICA'),
                             ('Comprobante ilegible', 'La evidencia adjunta no se puede leer', 'BAJA'),
                             ('Disputa de división', 'Desacuerdo en la forma de repartir un gasto', 'MEDIA');

/* Usuarios (1-12 son estudiantes, 13-14 son de soporte, 15 es un admin) */
INSERT  INTO Usuario (
    id_institucion,
    nombres,
    apellidos,
    correo,
    telefono,
    contrasenia_hash,
    estado_usuario,
    fecha_registro
)
VALUES               (1, 'Diego Emerson', 'Huayta Córdova', 'u202310001@upc.edu.pe', '987654321', '$2b$12$hashA', 'ACTIVO', '2026-08-20'),
                     (1, 'Gonzalo', 'Calenda Chan', 'u202510002@upc.edu.pe', '987654322', '$2b$12$hashB', 'ACTIVO', '2026-08-21'),
                     (1, 'María Fernanda', 'Quispe Rojas', 'u202410003@upc.edu.pe', '987654323', '$2b$12$hashC', 'ACTIVO', '2026-08-22'),
                     (1, 'Luis Ángel', 'Paredes Soto', 'u202410004@upc.edu.pe', '987654324', '$2b$12$hashD', 'ACTIVO', '2026-08-25'),
                     (2, 'Camila', 'Torres Vega', 'a20231005@pucp.edu.pe', '987654325', '$2b$12$hashE', 'ACTIVO', '2026-08-26'),
                     (2, 'Renzo', 'Gutiérrez Lazo', 'a20231006@pucp.edu.pe', '987654326', '$2b$12$hashF', 'ACTIVO', '2026-09-01'),
                     (3, 'Valeria', 'Mendoza Ríos', '20221007@aloe.ulima.edu.pe', '987654327', '$2b$12$hashG', 'ACTIVO', '2026-09-02'),
                     (3, 'Sebastián', 'Castro Núñez', '20221008@aloe.ulima.edu.pe', '987654328', '$2b$12$hashH', 'SUSPENDIDO', '2026-09-03'),
                     (1, 'Andrea', 'Salazar Ponce', 'u202410009@upc.edu.pe', '987654329', '$2b$12$hashI', 'ACTIVO', '2026-09-05'),
                     (4, 'Kevin', 'Ramos Huamán', 'kramos@uni.pe', '987654330', '$2b$12$hashJ', 'ACTIVO', '2026-09-07'),
                     (1, 'Lucía', 'Vargas Peña', 'u202510011@upc.edu.pe', '987654331', '$2b$12$hashK', 'ACTIVO', '2026-09-10'),
                     (1, 'Matías', 'Flores Chávez', 'u202510012@upc.edu.pe', NULL, '$2b$12$hashL', 'INACTIVO', '2026-09-12'),
                     (1, 'José David', 'Canales Rupay', 'soporte1@upc.edu.pe', '987000001', '$2b$12$hashM', 'ACTIVO', '2026-08-01'),
                     (1, 'Jefferson Steve', 'Bastante Giraldo', 'soporte2@upc.edu.pe', '987000002', '$2b$12$hashN', 'ACTIVO', '2026-08-01'),
                     (1, 'Carla', 'Benavides Ortiz', 'admin@upc.edu.pe', '987000003', '$2b$12$hashO', 'ACTIVO', '2026-08-01');

INSERT INTO Usuario_Rol (
    id_usuario,
    id_rol,
    fecha_asignacion
)
SELECT id_usuario,
       1,
       fecha_registro
FROM   Usuario
WHERE  id_usuario <= 12;

INSERT  INTO Usuario_Rol (
    id_usuario,
    id_rol,
    fecha_asignacion
)
VALUES                   (13, 2, '2026-08-01'),
                         (14, 2, '2026-08-01'),
                         (15, 3, '2026-08-01'),
                         (15, 2, '2026-08-01');

INSERT  INTO Intento_Acceso (
    id_usuario,
    fecha_intento,
    direccion_ip,
    dispositivo,
    fue_exitoso,
    motivo_fallo
)
VALUES                      (1, '2026-11-20 10:01', '190.12.45.10', 'Android 14', 1, NULL),
                            (2, '2026-11-20 11:15', '190.12.45.11', 'iOS 18', 1, NULL),
                            (8, '2026-11-21 02:10', '45.77.10.200', 'Windows 11', 0, 'Contraseña incorrecta'),
                            (8, '2026-11-21 02:11', '45.77.10.200', 'Windows 11', 0, 'Contraseña incorrecta'),
                            (8, '2026-11-21 02:12', '45.77.10.200', 'Windows 11', 0, 'Contraseña incorrecta'),
                            (8, '2026-11-21 02:13', '45.77.10.200', 'Windows 11', 0, 'Cuenta bloqueada temporalmente'),
                            (NULL, '2026-11-22 03:00', '103.21.8.9', 'Linux', 0, 'Correo no registrado'),
                            (5, '2026-11-22 18:40', '181.65.3.22', 'Android 13', 1, NULL),
                            (15, '2026-11-23 08:00', '200.37.10.5', 'Windows 11', 1, NULL);

INSERT  INTO Cuenta_Cobro_Usuario (
    id_usuario,
    id_metodo_pago,
    alias_cuenta,
    numero_cuenta_telefono,
    cci,
    es_principal
)
VALUES                            (1, 1, 'Yape Diego', '987654321', NULL, 1),
                                  (2, 2, 'Plin Gonzalo', '987654322', NULL, 1),
                                  (3, 1, 'Yape Mafer', '987654323', NULL, 1),
                                  (3, 3, 'BCP Mafer', '19112345678012', '00219111234567801254', 0),
                                  (4, 1, 'Yape Luis', '987654324', NULL, 1),
                                  (5, 3, 'Interbank Camila', '8983123456789', '00389801312345678941', 1),
                                  (7, 1, 'Yape Valeria', '987654327', NULL, 1),
                                  (9, 2, 'Plin Andrea', '987654329', NULL, 1);

/* Actividades */
INSERT  INTO Actividad (
    id_categoria_actividad,
    id_estado_actividad,
    id_moneda,
    id_usuario_creador,
    nombre,
    descripcion,
    presupuesto_estimado,
    fecha_evento,
    fecha_creacion
)
VALUES                 (1, 2, 1, 1, 'Almuerzo fin de TB1', 'Chifa después de la entrega del TB1', 300.00, '2026-10-02', '2026-10-01'),
                       (2, 2, 1, 3, 'Maqueta Base de Datos', 'Compra de materiales e impresiones del proyecto', 150.00, '2026-10-15', '2026-10-10'),
                       (3, 3, 1, 5, 'Viaje a Paracas', 'Paseo de fin de ciclo', 1800.00, '2026-11-07', '2026-10-20'),
                       (5, 4, 1, 2, 'Fulbito de los viernes', 'Alquiler de cancha sintética', 120.00, '2026-09-26', '2026-09-25'),
                       (4, 2, 1, 9, 'Depa Miraflores - Noviembre', 'Servicios compartidos del departamento', 900.00, '2026-11-01', '2026-10-28'),
                       (1, 1, 2, 7, 'Cena aniversario promoción', 'Cena planificada para diciembre', 500.00, '2026-12-12', '2026-11-20');

INSERT  INTO Participante_Actividad (
    id_actividad,
    id_usuario,
    es_organizador,
    fecha_ingreso
)
VALUES                              (1, 1, 1, '2026-10-01'),
                                    (1, 2, 0, '2026-10-01'),
                                    (1, 3, 0, '2026-10-01'),
                                    (1, 4, 0, '2026-10-01'),
                                    (1, 9, 0, '2026-10-01'),
                                    (2, 3, 1, '2026-10-10'),
                                    (2, 1, 0, '2026-10-10'),
                                    (2, 4, 0, '2026-10-10'),
                                    (2, 11, 0, '2026-10-11'),
                                    (3, 5, 1, '2026-10-20'),
                                    (3, 6, 0, '2026-10-20'),
                                    (3, 7, 0, '2026-10-21'),
                                    (3, 1, 0, '2026-10-21'),
                                    (3, 2, 0, '2026-10-22'),
                                    (3, 10, 0, '2026-10-22'),
                                    (4, 2, 1, '2026-09-25'),
                                    (4, 1, 0, '2026-09-25'),
                                    (4, 4, 0, '2026-09-25'),
                                    (4, 10, 0, '2026-09-25'),
                                    (5, 9, 1, '2026-10-28'),
                                    (5, 11, 0, '2026-10-28'),
                                    (5, 3, 0, '2026-10-28'),
                                    (6, 7, 1, '2026-11-20'),
                                    (6, 5, 0, '2026-11-20');

INSERT  INTO Invitacion (
    id_actividad,
    id_usuario_invitador,
    id_usuario_invitado,
    estado_invitacion,
    fecha_envio,
    fecha_respuesta
)
VALUES                  (1, 1, 2, 'ACEPTADA', '2026-10-01', '2026-10-01'),
                        (1, 1, 3, 'ACEPTADA', '2026-10-01', '2026-10-01'),
                        (1, 1, 4, 'ACEPTADA', '2026-10-01', '2026-10-01'),
                        (1, 1, 9, 'ACEPTADA', '2026-10-01', '2026-10-01'),
                        (1, 1, 11, 'RECHAZADA', '2026-10-01', '2026-10-02'),
                        (3, 5, 6, 'ACEPTADA', '2026-10-20', '2026-10-20'),
                        (3, 5, 7, 'ACEPTADA', '2026-10-20', '2026-10-21'),
                        (3, 5, 1, 'ACEPTADA', '2026-10-20', '2026-10-21'),
                        (3, 5, 2, 'ACEPTADA', '2026-10-20', '2026-10-22'),
                        (3, 5, 10, 'ACEPTADA', '2026-10-20', '2026-10-22'),
                        (3, 5, 8, 'PENDIENTE', '2026-10-20', NULL),
                        (6, 7, 5, 'ACEPTADA', '2026-11-20', '2026-11-20'),
                        (6, 7, 6, 'PENDIENTE', '2026-11-20', NULL),
                        (6, 7, 3, 'PENDIENTE', '2026-11-21', NULL);

/* Gastos */
INSERT  INTO Gasto (
    id_actividad,
    id_usuario_pagador,
    id_categoria_gasto,
    id_estado_gasto,
    id_tipo_division,
    concepto,
    monto_total,
    fecha_gasto,
    fecha_registro
)
VALUES             (1, 1, 1, 1, 1, 'Chifa Lung Fung - menú grupal', 250.00, '2026-10-02 13:30', '2026-10-02 15:00'), -- 1
                   (1, 2, 2, 1, 1, 'Taxi de regreso a la UPC', 35.00, '2026-10-02 15:10', '2026-10-02 16:00'), -- 2
                   (1, 3, 1, 1, 2, 'Postres y bebidas individuales', 48.00, '2026-10-02 14:20', '2026-10-02 16:10'), -- 3
                   (2, 3, 3, 1, 1, 'Impresiones A1 del diagrama ER', 60.00, '2026-10-12 10:00', '2026-10-12 11:00'), -- 4
                   (2, 1, 3, 1, 1, 'Cartón prensado y silicona', 44.00, '2026-10-13 18:00', '2026-10-13 19:00'), -- 5
                   (2, 4, 3, 3, 1, 'Impresión duplicada (error)', 60.00, '2026-10-13 18:30', '2026-10-13 19:05'), -- 6 anulado
                   (3, 5, 6, 1, 1, 'Hospedaje 2 noches - Hostal Paracas', 900.00, '2026-11-07 12:00', '2026-11-07 12:30'), -- 7
                   (3, 6, 2, 1, 1, 'Bus Lima-Paracas ida y vuelta', 540.00, '2026-11-07 06:00', '2026-11-07 07:00'), -- 8
                   (3, 7, 5, 2, 3, 'Tour Islas Ballestas', 420.00, '2026-11-08 09:00', '2026-11-08 12:00'), -- 9 observado
                   (3, 1, 1, 1, 1, 'Cena de pescados', 330.00, '2026-11-08 20:00', '2026-11-08 22:00'), -- 10
                   (4, 2, 4, 1, 1, 'Cancha sintética 2 horas', 120.00, '2026-09-26 19:00', '2026-09-26 21:00'), -- 11
                   (5, 9, 4, 1, 3, 'Alquiler noviembre', 1500.00, '2026-11-01 09:00', '2026-11-01 10:00'), -- 12
                   (5, 11, 1, 1, 1, 'Supermercado semanal', 210.00, '2026-11-05 19:00', '2026-11-05 20:00'), -- 13
                   (5, 3, 5, 1, 1, 'Internet y streaming', 129.00, '2026-11-06 12:00', '2026-11-06 12:10'); -- 14

/* Distribución en partes iguales para los gastos con tipo 1 (INSERT...SELECT).
   La subconsulta correlacionada cuenta los participantes de la actividad de cada gasto. */
-- cuota de los participantes que no pagaron el gasto
INSERT INTO Distribucion_Gasto (
    id_gasto,
    id_participante_actividad,
    porcentaje_asignado,
    monto_asignado,
    esta_pagado
)
SELECT g.id_gasto,
       pa.id_participante_actividad,
       100.0 / (SELECT COUNT(*)
                FROM   Participante_Actividad AS x
                WHERE  x.id_actividad = g.id_actividad),
       g.monto_total / (SELECT COUNT(*)
                        FROM   Participante_Actividad AS x
                        WHERE  x.id_actividad = g.id_actividad),
       0
FROM   Gasto AS g
       INNER JOIN
       Participante_Actividad AS pa
       ON pa.id_actividad = g.id_actividad
WHERE  g.id_tipo_division = 1
       AND pa.id_usuario <> g.id_usuario_pagador;

-- cuota del pagador (ya está pagada)
INSERT INTO Distribucion_Gasto (
    id_gasto,
    id_participante_actividad,
    porcentaje_asignado,
    monto_asignado,
    esta_pagado
)
SELECT g.id_gasto,
       pa.id_participante_actividad,
       100.0 - (SELECT SUM(d.porcentaje_asignado)
                FROM   Distribucion_Gasto AS d
                WHERE  d.id_gasto = g.id_gasto),
       g.monto_total - (SELECT SUM(d.monto_asignado)
                        FROM   Distribucion_Gasto AS d
                        WHERE  d.id_gasto = g.id_gasto),
       1
FROM   Gasto AS g
       INNER JOIN
       Participante_Actividad AS pa
       ON pa.id_actividad = g.id_actividad
WHERE  g.id_tipo_division = 1
       AND pa.id_usuario = g.id_usuario_pagador;

/* Gasto 3: montos exactos (consumos individuales) en actividad 1 -> participantes 1..5 */
INSERT  INTO Distribucion_Gasto (
    id_gasto,
    id_participante_actividad,
    porcentaje_asignado,
    monto_asignado,
    esta_pagado
)
VALUES                          (3, 1, NULL, 12.00, 0),
                                (3, 3, NULL, 10.00, 1),
                                (3, 4, NULL, 14.00, 0),
                                (3, 5, NULL, 12.00, 0);

/* Gasto 9: porcentual en actividad 3 -> participantes 10..15 */
INSERT  INTO Distribucion_Gasto (
    id_gasto,
    id_participante_actividad,
    porcentaje_asignado,
    monto_asignado,
    esta_pagado
)
VALUES                          (9, 10, 20.00, 84.00, 0),
                                (9, 11, 20.00, 84.00, 0),
                                (9, 12, 20.00, 84.00, 1),
                                (9, 13, 20.00, 84.00, 0),
                                (9, 14, 20.00, 84.00, 0);

/* Gasto 12: porcentual en actividad 5 -> participantes 20..22 */
INSERT  INTO Distribucion_Gasto (
    id_gasto,
    id_participante_actividad,
    porcentaje_asignado,
    monto_asignado,
    esta_pagado
)
VALUES                          (12, 20, 40.00, 600.00, 1),
                                (12, 21, 30.00, 450.00, 0),
                                (12, 22, 30.00, 450.00, 0);

INSERT  INTO Comprobante_Gasto (
    id_gasto,
    tipo_documento,
    numero_comprobante,
    archivo_url,
    fecha_subida
)
VALUES                         (1, 'BOLETA', 'B001-004521', 'https://cdn.paygrid.pe/gastos/1/boleta.jpg', '2026-10-02 15:01'),
                               (2, 'RECIBO', 'TX-88213', 'https://cdn.paygrid.pe/gastos/2/taxi.png', '2026-10-02 16:01'),
                               (4, 'BOLETA', 'B010-000987', 'https://cdn.paygrid.pe/gastos/4/impresion.jpg', '2026-10-12 11:02'),
                               (7, 'FACTURA', 'F001-000321', 'https://cdn.paygrid.pe/gastos/7/hostal.pdf', '2026-11-07 12:31'),
                               (8, 'BOLETA', 'B003-112233', 'https://cdn.paygrid.pe/gastos/8/bus.jpg', '2026-11-07 07:05'),
                               (9, 'TICKET', NULL, 'https://cdn.paygrid.pe/gastos/9/tour.jpg', '2026-11-08 12:05'),
                               (12, 'RECIBO', 'ALQ-NOV-2026', 'https://cdn.paygrid.pe/gastos/12/alquiler.pdf', '2026-11-01 10:02');

INSERT  INTO Comentario_Gasto (
    id_gasto,
    id_usuario,
    contenido,
    fecha_comentario
)
VALUES                        (9, 6, 'El tour costó S/ 70 por persona, no S/ 84. ¿Pueden revisar el ticket?', '2026-11-08 13:00'),
                              (9, 7, 'Incluí la propina del guía, subiré la foto completa.', '2026-11-08 13:20'),
                              (6, 4, 'Me equivoqué, esta impresión ya estaba registrada.', '2026-10-13 19:10'),
                              (12, 11, '¿El alquiler incluye mantenimiento?', '2026-11-01 11:00');

INSERT  INTO Pago (
    id_actividad,
    id_usuario_origen,
    id_usuario_destino,
    id_metodo_pago,
    id_estado_pago,
    monto,
    codigo_operacion,
    nota,
    fecha_pago,
    fecha_confirmacion
)
VALUES            (1, 2, 1, 1, 2, 50.00, 'YP-100201', 'Mi parte del chifa', '2026-10-03 09:00', '2026-10-03 09:30'),
                  (1, 4, 1, 2, 2, 50.00, 'PL-552310', NULL, '2026-10-03 12:00', '2026-10-03 18:00'),
                  (1, 9, 1, 1, 1, 50.00, 'YP-100299', 'Chifa', '2026-10-04 08:00', NULL),
                  (1, 3, 2, 4, 2, 7.00, NULL, 'Parte del taxi', '2026-10-03 10:00', '2026-10-03 10:05'),
                  (2, 1, 3, 1, 2, 15.00, 'YP-200111', 'Impresiones', '2026-10-14 08:00', '2026-10-14 08:10'),
                  (3, 1, 5, 3, 2, 150.00, 'TR-998812', 'Hospedaje', '2026-11-09 10:00', '2026-11-09 15:00'),
                  (3, 2, 5, 1, 3, 150.00, 'YP-300455', 'Hospedaje', '2026-11-09 11:00', NULL),
                  (3, 10, 6, 2, 1, 90.00, 'PL-778899', 'Bus', '2026-11-10 09:00', NULL),
                  (4, 1, 2, 1, 2, 30.00, 'YP-400001', 'Cancha', '2026-09-27 10:00', '2026-09-27 10:30'),
                  (4, 4, 2, 4, 2, 30.00, NULL, 'Cancha', '2026-09-27 11:00', '2026-09-27 11:00'),
                  (4, 10, 2, 2, 2, 30.00, 'PL-400010', 'Cancha', '2026-09-28 09:00', '2026-09-28 09:20'),
                  (5, 11, 9, 1, 2, 450.00, 'YP-500111', 'Alquiler', '2026-11-02 09:00', '2026-11-02 10:00');

INSERT  INTO Comprobante_Pago (
    id_pago,
    archivo_url,
    fecha_subida
)
VALUES                        (1, 'https://cdn.paygrid.pe/pagos/1/yape.png', '2026-10-03 09:01'),
                              (2, 'https://cdn.paygrid.pe/pagos/2/plin.png', '2026-10-03 12:01'),
                              (6, 'https://cdn.paygrid.pe/pagos/6/transfer.pdf', '2026-11-09 10:01'),
                              (7, 'https://cdn.paygrid.pe/pagos/7/yape.png', '2026-11-09 11:01'),
                              (12, 'https://cdn.paygrid.pe/pagos/12/yape.png', '2026-11-02 09:01');

INSERT  INTO Reporte_Incidencia (
    id_tipo_incidencia,
    id_usuario_reporta,
    id_usuario_asignado,
    id_actividad,
    id_gasto,
    id_pago,
    descripcion,
    evidencia_url,
    estado_reporte,
    fecha_reporte,
    fecha_resolucion
)
VALUES                          (1, 6, 15, 3, 9, NULL, 'El tour fue de S/ 350 en total, no S/ 420', 'https://cdn.paygrid.pe/inc/1.jpg', 'EN_REVISION', '2026-11-08 14:00', NULL),
                                (2, 5, 13, 3, NULL, 7, 'No recibí el Yape de Gonzalo por S/ 150', NULL, 'ABIERTO', '2026-11-09 18:00', NULL),
                                (5, 4, 15, 2, 6, NULL, 'Gasto duplicado de impresión', 'https://cdn.paygrid.pe/inc/3.jpg', 'RESUELTO', '2026-10-13 19:15', '2026-10-14 09:00'),
                                (4, 9, 14, 1, NULL, 3, 'La captura del pago no se ve bien', NULL, 'ABIERTO', '2026-10-04 09:00', NULL);

INSERT  INTO Ajuste_Gasto (
    id_gasto,
    id_reporte,
    id_usuario_administrador,
    monto_anterior,
    monto_nuevo,
    motivo,
    fecha_ajuste
)
VALUES                    (6, 3, 15, 60.00, 0.00, 'Anulación por gasto duplicado (borrado lógico)', '2026-10-14 09:00');

INSERT  INTO Auditoria_Cambio (
    id_usuario_administrador,
    tabla_afectada,
    id_registro_afectado,
    accion,
    valor_anterior,
    valor_nuevo,
    motivo,
    direccion_ip,
    fecha_cambio
)
VALUES                        (15, 'Gasto', 6, 'UPDATE', '{"id_estado_gasto":1}', '{"id_estado_gasto":3}', 'Gasto duplicado - reporte 3', '200.37.10.5', '2026-10-14 09:00'),
                              (15, 'Usuario', 8, 'UPDATE', '{"estado_usuario":"ACTIVO"}', '{"estado_usuario":"SUSPENDIDO"}', 'Intentos fallidos repetidos', '200.37.10.5', '2026-11-21 08:00');

INSERT  INTO Notificacion (
    id_usuario_destinatario,
    id_actividad,
    tipo_notificacion,
    titulo,
    mensaje,
    leido,
    fecha_envio
)
VALUES                    (9, 1, 'RECORDATORIO_COBRO', 'Tienes un pago pendiente', 'Debes S/ 62.00 en "Almuerzo fin de TB1"', 0, '2026-10-10 09:00'),
                          (4, 2, 'AJUSTE_ADMIN', 'Gasto anulado', 'El gasto "Impresión duplicada" fue anulado', 1, '2026-10-14 09:05'),
                          (2, 3, 'RECORDATORIO_COBRO', 'Pago rechazado', 'Tu pago de S/ 150 fue rechazado', 0, '2026-11-09 19:00'),
                          (5, 6, 'INVITACION', 'Invitación aceptada', 'Te uniste a "Cena aniversario promoción"', 1, '2026-11-20 10:00'),
                          (6, 6, 'INVITACION', 'Nueva invitación', 'Valeria te invitó a "Cena aniversario promoción"', 0, '2026-11-20 10:00');
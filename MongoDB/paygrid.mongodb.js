use('PayGrid');

// PayGrid - ejecutar SOLO sobre una base de prueba
if (db.getName() !== "PayGrid") {
    throw new Error("Selecciona primero la base PayGrid de pruebas");
}
db.actividades_resumen.drop();
db.createCollection("actividades_resumen", {
    "validator": {
        "$jsonSchema": {
            "bsonType": "object",
            "required": [
                "id_actividad",
                "nombre",
                "categoria",
                "estado",
                "moneda",
                "organizador",
                "participantes",
                "totales"
            ],
            "properties": {
                "id_actividad": {
                    "bsonType": "int",
                    "minimum": 1,
                    "description": "Id de la actividad en SQL Server; obligatorio"
                },
                "nombre": {
                    "bsonType": "string",
                    "description": "Nombre de la actividad; obligatorio"
                },
                "categoria": {
                    "enum": [
                        "Salida gastronómica",
                        "Proyecto universitario",
                        "Viaje grupal",
                        "Convivencia/Roommates",
                        "Deporte"
                    ],
                    "description": "Categoría válida de la actividad"
                },
                "estado": {
                    "enum": [
                        "EN_PLANIFICACION",
                        "ACTIVA",
                        "EN_LIQUIDACION",
                        "CERRADA",
                        "CANCELADA"
                    ],
                    "description": "Estado válido de la actividad"
                },
                "moneda": {
                    "enum": [
                        "PEN",
                        "USD"
                    ],
                    "description": "Debe ser PEN o USD"
                },
                "fecha_evento": {
                    "bsonType": "date",
                    "description": "Fecha del evento"
                },
                "organizador": {
                    "bsonType": "object",
                    "required": [
                        "id_usuario",
                        "nombre"
                    ],
                    "properties": {
                        "id_usuario": {
                            "bsonType": "int",
                            "minimum": 1,
                            "description": "Id del organizador"
                        },
                        "nombre": {
                            "bsonType": "string",
                            "description": "Nombre del organizador"
                        }
                    }
                },
                "participantes": {
                    "bsonType": "array",
                    "minItems": 1,
                    "items": {
                        "bsonType": "object",
                        "required": [
                            "id_usuario",
                            "nombre",
                            "saldo_neto"
                        ],
                        "properties": {
                            "id_usuario": {
                                "bsonType": "int",
                                "minimum": 1,
                                "description": "Id del participante"
                            },
                            "nombre": {
                                "bsonType": "string",
                                "description": "Nombre"
                            },
                            "es_organizador": {
                                "bsonType": "bool"
                            },
                            "saldo_neto": {
                                "bsonType": [
                                    "double",
                                    "int"
                                ],
                                "description": "Positivo: le deben; negativo: debe"
                            }
                        }
                    }
                },
                "gastos_recientes": {
                    "bsonType": "array",
                    "description": "Patrón subset: solo los últimos gastos; el historial completo está en SQL Server"
                },
                "totales": {
                    "bsonType": "object",
                    "required": [
                        "total_gastado",
                        "cantidad_gastos"
                    ],
                    "properties": {
                        "total_gastado": {
                            "bsonType": [
                                "double",
                                "int"
                            ],
                            "minimum": 0
                        },
                        "cantidad_gastos": {
                            "bsonType": "int",
                            "minimum": 0
                        },
                        "presupuesto": {
                            "bsonType": [
                                "double",
                                "int"
                            ],
                            "minimum": 0
                        }
                    }
                },
                "actualizado_en": {
                    "bsonType": "date",
                    "description": "Fecha de la última sincronización"
                }
            }
        }
    },
    "validationLevel": "strict",
    "validationAction": "error"
});
db.actividades_resumen.insertMany([
    {
        "id_actividad": Int32(1),
        "nombre": "Almuerzo fin de TB1",
        "categoria": "Salida gastronómica",
        "estado": "ACTIVA",
        "moneda": "PEN",
        "fecha_evento": ISODate("2026-10-02T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(1),
            "nombre": "Diego Emerson Huayta Córdova"
        },
        "participantes": [
            {
                "id_usuario": Int32(1),
                "nombre": "Diego Emerson Huayta Córdova",
                "es_organizador": true,
                "saldo_neto": 81.0
            },
            {
                "id_usuario": Int32(2),
                "nombre": "Gonzalo Calenda Chan",
                "es_organizador": false,
                "saldo_neto": 21.0
            },
            {
                "id_usuario": Int32(3),
                "nombre": "María Fernanda Quispe Rojas",
                "es_organizador": false,
                "saldo_neto": -12.0
            },
            {
                "id_usuario": Int32(4),
                "nombre": "Luis Ángel Paredes Soto",
                "es_organizador": false,
                "saldo_neto": -21.0
            },
            {
                "id_usuario": Int32(9),
                "nombre": "Andrea Salazar Ponce",
                "es_organizador": false,
                "saldo_neto": -69.0
            }
        ],
        "gastos_recientes": [
            {
                "id_gasto": Int32(2),
                "concepto": "Taxi de regreso a la UPC",
                "categoria": "Transporte/Movilidad",
                "monto": 35.0,
                "pagado_por": "Gonzalo Calenda Chan",
                "fecha": ISODate("2026-10-02T15:10:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(3),
                "concepto": "Postres y bebidas individuales",
                "categoria": "Alimentación",
                "monto": 48.0,
                "pagado_por": "María Fernanda Quispe Rojas",
                "fecha": ISODate("2026-10-02T14:20:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(1),
                "concepto": "Chifa Lung Fung - menú grupal",
                "categoria": "Alimentación",
                "monto": 250.0,
                "pagado_por": "Diego Emerson Huayta Córdova",
                "fecha": ISODate("2026-10-02T13:30:00Z"),
                "estado": "VALIDO"
            }
        ],
        "totales": {
            "total_gastado": 333.0,
            "cantidad_gastos": Int32(3),
            "presupuesto": 300.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    },
    {
        "id_actividad": Int32(2),
        "nombre": "Maqueta Base de Datos",
        "categoria": "Proyecto universitario",
        "estado": "ACTIVA",
        "moneda": "PEN",
        "fecha_evento": ISODate("2026-10-15T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(3),
            "nombre": "María Fernanda Quispe Rojas"
        },
        "participantes": [
            {
                "id_usuario": Int32(3),
                "nombre": "María Fernanda Quispe Rojas",
                "es_organizador": true,
                "saldo_neto": 19.0
            },
            {
                "id_usuario": Int32(1),
                "nombre": "Diego Emerson Huayta Córdova",
                "es_organizador": false,
                "saldo_neto": 33.0
            },
            {
                "id_usuario": Int32(4),
                "nombre": "Luis Ángel Paredes Soto",
                "es_organizador": false,
                "saldo_neto": -26.0
            },
            {
                "id_usuario": Int32(11),
                "nombre": "Lucía Vargas Peña",
                "es_organizador": false,
                "saldo_neto": -26.0
            }
        ],
        "gastos_recientes": [
            {
                "id_gasto": Int32(5),
                "concepto": "Cartón prensado y silicona",
                "categoria": "Materiales académicos",
                "monto": 44.0,
                "pagado_por": "Diego Emerson Huayta Córdova",
                "fecha": ISODate("2026-10-13T18:00:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(4),
                "concepto": "Impresiones A1 del diagrama ER",
                "categoria": "Materiales académicos",
                "monto": 60.0,
                "pagado_por": "María Fernanda Quispe Rojas",
                "fecha": ISODate("2026-10-12T10:00:00Z"),
                "estado": "VALIDO"
            }
        ],
        "totales": {
            "total_gastado": 104.0,
            "cantidad_gastos": Int32(2),
            "presupuesto": 150.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    },
    {
        "id_actividad": Int32(3),
        "nombre": "Viaje a Paracas",
        "categoria": "Viaje grupal",
        "estado": "EN_LIQUIDACION",
        "moneda": "PEN",
        "fecha_evento": ISODate("2026-11-07T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(5),
            "nombre": "Camila Torres Vega"
        },
        "participantes": [
            {
                "id_usuario": Int32(5),
                "nombre": "Camila Torres Vega",
                "es_organizador": true,
                "saldo_neto": 371.0
            },
            {
                "id_usuario": Int32(6),
                "nombre": "Renzo Gutiérrez Lazo",
                "es_organizador": false,
                "saldo_neto": 161.0
            },
            {
                "id_usuario": Int32(7),
                "nombre": "Valeria Mendoza Ríos",
                "es_organizador": false,
                "saldo_neto": 41.0
            },
            {
                "id_usuario": Int32(1),
                "nombre": "Diego Emerson Huayta Córdova",
                "es_organizador": false,
                "saldo_neto": 101.0
            },
            {
                "id_usuario": Int32(2),
                "nombre": "Gonzalo Calenda Chan",
                "es_organizador": false,
                "saldo_neto": -379.0
            },
            {
                "id_usuario": Int32(10),
                "nombre": "Kevin Ramos Huamán",
                "es_organizador": false,
                "saldo_neto": -295.0
            }
        ],
        "gastos_recientes": [
            {
                "id_gasto": Int32(10),
                "concepto": "Cena de pescados",
                "categoria": "Alimentación",
                "monto": 330.0,
                "pagado_por": "Diego Emerson Huayta Córdova",
                "fecha": ISODate("2026-11-08T20:00:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(9),
                "concepto": "Tour Islas Ballestas",
                "categoria": "Entretenimiento",
                "monto": 420.0,
                "pagado_por": "Valeria Mendoza Ríos",
                "fecha": ISODate("2026-11-08T09:00:00Z"),
                "estado": "OBSERVADO"
            },
            {
                "id_gasto": Int32(7),
                "concepto": "Hospedaje 2 noches - Hostal Paracas",
                "categoria": "Hospedaje",
                "monto": 900.0,
                "pagado_por": "Camila Torres Vega",
                "fecha": ISODate("2026-11-07T12:00:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(8),
                "concepto": "Bus Lima-Paracas ida y vuelta",
                "categoria": "Transporte/Movilidad",
                "monto": 540.0,
                "pagado_por": "Renzo Gutiérrez Lazo",
                "fecha": ISODate("2026-11-07T06:00:00Z"),
                "estado": "VALIDO"
            }
        ],
        "totales": {
            "total_gastado": 2190.0,
            "cantidad_gastos": Int32(4),
            "presupuesto": 1800.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    },
    {
        "id_actividad": Int32(4),
        "nombre": "Fulbito de los viernes",
        "categoria": "Deporte",
        "estado": "CERRADA",
        "moneda": "PEN",
        "fecha_evento": ISODate("2026-09-26T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(2),
            "nombre": "Gonzalo Calenda Chan"
        },
        "participantes": [
            {
                "id_usuario": Int32(2),
                "nombre": "Gonzalo Calenda Chan",
                "es_organizador": true,
                "saldo_neto": 0.0
            },
            {
                "id_usuario": Int32(1),
                "nombre": "Diego Emerson Huayta Córdova",
                "es_organizador": false,
                "saldo_neto": 0.0
            },
            {
                "id_usuario": Int32(4),
                "nombre": "Luis Ángel Paredes Soto",
                "es_organizador": false,
                "saldo_neto": 0.0
            },
            {
                "id_usuario": Int32(10),
                "nombre": "Kevin Ramos Huamán",
                "es_organizador": false,
                "saldo_neto": 0.0
            }
        ],
        "gastos_recientes": [
            {
                "id_gasto": Int32(11),
                "concepto": "Cancha sintética 2 horas",
                "categoria": "Alquiler de local/cancha",
                "monto": 120.0,
                "pagado_por": "Gonzalo Calenda Chan",
                "fecha": ISODate("2026-09-26T19:00:00Z"),
                "estado": "VALIDO"
            }
        ],
        "totales": {
            "total_gastado": 120.0,
            "cantidad_gastos": Int32(1),
            "presupuesto": 120.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    },
    {
        "id_actividad": Int32(5),
        "nombre": "Depa Miraflores - Noviembre",
        "categoria": "Convivencia/Roommates",
        "estado": "ACTIVA",
        "moneda": "PEN",
        "fecha_evento": ISODate("2026-11-01T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(9),
            "nombre": "Andrea Salazar Ponce"
        },
        "participantes": [
            {
                "id_usuario": Int32(9),
                "nombre": "Andrea Salazar Ponce",
                "es_organizador": true,
                "saldo_neto": 337.0
            },
            {
                "id_usuario": Int32(11),
                "nombre": "Lucía Vargas Peña",
                "es_organizador": false,
                "saldo_neto": 97.0
            },
            {
                "id_usuario": Int32(3),
                "nombre": "María Fernanda Quispe Rojas",
                "es_organizador": false,
                "saldo_neto": -434.0
            }
        ],
        "gastos_recientes": [
            {
                "id_gasto": Int32(14),
                "concepto": "Internet y streaming",
                "categoria": "Entretenimiento",
                "monto": 129.0,
                "pagado_por": "María Fernanda Quispe Rojas",
                "fecha": ISODate("2026-11-06T12:00:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(13),
                "concepto": "Supermercado semanal",
                "categoria": "Alimentación",
                "monto": 210.0,
                "pagado_por": "Lucía Vargas Peña",
                "fecha": ISODate("2026-11-05T19:00:00Z"),
                "estado": "VALIDO"
            },
            {
                "id_gasto": Int32(12),
                "concepto": "Alquiler noviembre",
                "categoria": "Alquiler de local/cancha",
                "monto": 1500.0,
                "pagado_por": "Andrea Salazar Ponce",
                "fecha": ISODate("2026-11-01T09:00:00Z"),
                "estado": "VALIDO"
            }
        ],
        "totales": {
            "total_gastado": 1839.0,
            "cantidad_gastos": Int32(3),
            "presupuesto": 900.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    },
    {
        "id_actividad": Int32(6),
        "nombre": "Cena aniversario promoción",
        "categoria": "Salida gastronómica",
        "estado": "EN_PLANIFICACION",
        "moneda": "USD",
        "fecha_evento": ISODate("2026-12-12T00:00:00Z"),
        "organizador": {
            "id_usuario": Int32(7),
            "nombre": "Valeria Mendoza Ríos"
        },
        "participantes": [
            {
                "id_usuario": Int32(7),
                "nombre": "Valeria Mendoza Ríos",
                "es_organizador": true,
                "saldo_neto": 0.0
            },
            {
                "id_usuario": Int32(5),
                "nombre": "Camila Torres Vega",
                "es_organizador": false,
                "saldo_neto": 0.0
            }
        ],
        "gastos_recientes": [],
        "totales": {
            "total_gastado": 0.0,
            "cantidad_gastos": Int32(0),
            "presupuesto": 500.0
        },
        "actualizado_en": ISODate("2026-11-28T23:00:00Z")
    }
]);
print("Documentos actividades_resumen:");
printjson(db.actividades_resumen.countDocuments({}));

db.comprobantes.drop();
db.createCollection("comprobantes", {
    "validator": {
        "$jsonSchema": {
            "bsonType": "object",
            "required": [
                "origen",
                "id_referencia",
                "id_actividad",
                "tipo",
                "archivo",
                "subido_por",
                "fecha_subida",
                "estado_validacion"
            ],
            "properties": {
                "origen": {
                    "enum": [
                        "GASTO",
                        "PAGO"
                    ],
                    "description": "Debe ser GASTO o PAGO"
                },
                "id_referencia": {
                    "bsonType": "int",
                    "minimum": 1,
                    "description": "id_gasto o id_pago de SQL Server"
                },
                "id_actividad": {
                    "bsonType": "int",
                    "minimum": 1,
                    "description": "Actividad a la que pertenece"
                },
                "tipo": {
                    "enum": [
                        "BOLETA",
                        "FACTURA",
                        "TICKET",
                        "RECIBO",
                        "CAPTURA_YAPE",
                        "CAPTURA_PLIN",
                        "VOUCHER"
                    ],
                    "description": "Tipo de evidencia"
                },
                "archivo": {
                    "bsonType": "object",
                    "required": [
                        "url",
                        "formato"
                    ],
                    "properties": {
                        "url": {
                            "bsonType": "string",
                            "description": "Ruta del archivo"
                        },
                        "formato": {
                            "enum": [
                                "jpg",
                                "png",
                                "pdf"
                            ]
                        },
                        "tamano_kb": {
                            "bsonType": "int",
                            "minimum": 1
                        }
                    }
                },
                "emisor": {
                    "bsonType": "object",
                    "description": "Solo boletas y facturas: razón social y RUC"
                },
                "items": {
                    "bsonType": "array",
                    "description": "Detalle de consumos (boletas, facturas, tickets)"
                },
                "monto_detectado": {
                    "bsonType": [
                        "double",
                        "int"
                    ],
                    "minimum": 0
                },
                "codigo_operacion": {
                    "bsonType": [
                        "string",
                        "null"
                    ]
                },
                "subido_por": {
                    "bsonType": "object",
                    "required": [
                        "id_usuario",
                        "nombre"
                    ]
                },
                "fecha_subida": {
                    "bsonType": "date",
                    "description": "Fecha de subida; obligatoria"
                },
                "estado_validacion": {
                    "enum": [
                        "PENDIENTE",
                        "VALIDADO",
                        "RECHAZADO"
                    ]
                },
                "etiquetas": {
                    "bsonType": "array",
                    "items": {
                        "bsonType": "string"
                    }
                }
            }
        }
    },
    "validationLevel": "strict",
    "validationAction": "error"
});
db.comprobantes.insertMany([
    {
        "origen": "GASTO",
        "id_referencia": Int32(1),
        "id_actividad": Int32(1),
        "tipo": "BOLETA",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/1/boleta.jpg",
            "formato": "jpg",
            "tamano_kb": Int32(820)
        },
        "emisor": {
            "razon_social": "Chifa Lung Fung S.A.C.",
            "ruc": "20512345671"
        },
        "items": [
            {
                "descripcion": "Menú ejecutivo",
                "cantidad": Int32(5),
                "precio": 40.0
            },
            {
                "descripcion": "Chicha morada 1L",
                "cantidad": Int32(2),
                "precio": 25.0
            }
        ],
        "monto_detectado": 250.0,
        "subido_por": {
            "id_usuario": Int32(1),
            "nombre": "Diego Emerson Huayta Córdova"
        },
        "fecha_subida": ISODate("2026-10-02T15:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "comida",
            "grupal"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(2),
        "id_actividad": Int32(1),
        "tipo": "RECIBO",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/2/taxi.png",
            "formato": "png",
            "tamano_kb": Int32(310)
        },
        "monto_detectado": 35.0,
        "codigo_operacion": "TX-88213",
        "subido_por": {
            "id_usuario": Int32(2),
            "nombre": "Gonzalo Calenda Chan"
        },
        "fecha_subida": ISODate("2026-10-02T16:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "movilidad"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(4),
        "id_actividad": Int32(2),
        "tipo": "BOLETA",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/4/impresion.jpg",
            "formato": "jpg",
            "tamano_kb": Int32(640)
        },
        "emisor": {
            "razon_social": "Copias Express E.I.R.L.",
            "ruc": "20601234567"
        },
        "items": [
            {
                "descripcion": "Impresión A1 a color",
                "cantidad": Int32(2),
                "precio": 30.0
            }
        ],
        "monto_detectado": 60.0,
        "subido_por": {
            "id_usuario": Int32(3),
            "nombre": "María Fernanda Quispe Rojas"
        },
        "fecha_subida": ISODate("2026-10-12T11:02:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "universidad",
            "materiales"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(7),
        "id_actividad": Int32(3),
        "tipo": "FACTURA",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/7/hostal.pdf",
            "formato": "pdf",
            "tamano_kb": Int32(410)
        },
        "emisor": {
            "razon_social": "Hostal Paracas Bay S.A.C.",
            "ruc": "20555666777"
        },
        "items": [
            {
                "descripcion": "Habitación múltiple x 2 noches",
                "cantidad": Int32(3),
                "precio": 300.0
            }
        ],
        "monto_detectado": 900.0,
        "subido_por": {
            "id_usuario": Int32(5),
            "nombre": "Camila Torres Vega"
        },
        "fecha_subida": ISODate("2026-11-07T12:31:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "viaje",
            "hospedaje"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(8),
        "id_actividad": Int32(3),
        "tipo": "BOLETA",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/8/bus.jpg",
            "formato": "jpg",
            "tamano_kb": Int32(700)
        },
        "emisor": {
            "razon_social": "Transportes Costa Sur S.A.",
            "ruc": "20444555666"
        },
        "items": [
            {
                "descripcion": "Pasaje Lima-Paracas ida y vuelta",
                "cantidad": Int32(6),
                "precio": 90.0
            }
        ],
        "monto_detectado": 540.0,
        "subido_por": {
            "id_usuario": Int32(6),
            "nombre": "Renzo Gutiérrez Lazo"
        },
        "fecha_subida": ISODate("2026-11-07T07:05:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "viaje",
            "movilidad"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(9),
        "id_actividad": Int32(3),
        "tipo": "TICKET",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/9/tour.jpg",
            "formato": "jpg",
            "tamano_kb": Int32(580)
        },
        "items": [
            {
                "descripcion": "Tour Islas Ballestas",
                "cantidad": Int32(5),
                "precio": 70.0
            },
            {
                "descripcion": "Propina guía",
                "cantidad": Int32(1),
                "precio": 70.0
            }
        ],
        "monto_detectado": 420.0,
        "subido_por": {
            "id_usuario": Int32(7),
            "nombre": "Valeria Mendoza Ríos"
        },
        "fecha_subida": ISODate("2026-11-08T12:05:00Z"),
        "estado_validacion": "PENDIENTE",
        "etiquetas": [
            "viaje",
            "en_disputa"
        ]
    },
    {
        "origen": "GASTO",
        "id_referencia": Int32(12),
        "id_actividad": Int32(5),
        "tipo": "RECIBO",
        "archivo": {
            "url": "https://cdn.paygrid.pe/gastos/12/alquiler.pdf",
            "formato": "pdf",
            "tamano_kb": Int32(220)
        },
        "monto_detectado": 1500.0,
        "codigo_operacion": "ALQ-NOV-2026",
        "subido_por": {
            "id_usuario": Int32(9),
            "nombre": "Andrea Salazar Ponce"
        },
        "fecha_subida": ISODate("2026-11-01T10:02:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "vivienda"
        ]
    },
    {
        "origen": "PAGO",
        "id_referencia": Int32(1),
        "id_actividad": Int32(1),
        "tipo": "CAPTURA_YAPE",
        "archivo": {
            "url": "https://cdn.paygrid.pe/pagos/1/yape.png",
            "formato": "png",
            "tamano_kb": Int32(150)
        },
        "monto_detectado": 50.0,
        "codigo_operacion": "YP-100201",
        "subido_por": {
            "id_usuario": Int32(2),
            "nombre": "Gonzalo Calenda Chan"
        },
        "fecha_subida": ISODate("2026-10-03T09:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "pago",
            "yape"
        ]
    },
    {
        "origen": "PAGO",
        "id_referencia": Int32(2),
        "id_actividad": Int32(1),
        "tipo": "CAPTURA_PLIN",
        "archivo": {
            "url": "https://cdn.paygrid.pe/pagos/2/plin.png",
            "formato": "png",
            "tamano_kb": Int32(150)
        },
        "monto_detectado": 50.0,
        "codigo_operacion": "PL-552310",
        "subido_por": {
            "id_usuario": Int32(4),
            "nombre": "Luis Ángel Paredes Soto"
        },
        "fecha_subida": ISODate("2026-10-03T12:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "pago",
            "plin"
        ]
    },
    {
        "origen": "PAGO",
        "id_referencia": Int32(6),
        "id_actividad": Int32(3),
        "tipo": "VOUCHER",
        "archivo": {
            "url": "https://cdn.paygrid.pe/pagos/6/transfer.pdf",
            "formato": "pdf",
            "tamano_kb": Int32(150)
        },
        "monto_detectado": 150.0,
        "codigo_operacion": "TR-998812",
        "subido_por": {
            "id_usuario": Int32(1),
            "nombre": "Diego Emerson Huayta Córdova"
        },
        "fecha_subida": ISODate("2026-11-09T10:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "pago",
            "transferencia"
        ]
    },
    {
        "origen": "PAGO",
        "id_referencia": Int32(7),
        "id_actividad": Int32(3),
        "tipo": "CAPTURA_YAPE",
        "archivo": {
            "url": "https://cdn.paygrid.pe/pagos/7/yape.png",
            "formato": "png",
            "tamano_kb": Int32(150)
        },
        "monto_detectado": 150.0,
        "codigo_operacion": "YP-300455",
        "subido_por": {
            "id_usuario": Int32(2),
            "nombre": "Gonzalo Calenda Chan"
        },
        "fecha_subida": ISODate("2026-11-09T11:01:00Z"),
        "estado_validacion": "RECHAZADO",
        "etiquetas": [
            "pago",
            "yape"
        ]
    },
    {
        "origen": "PAGO",
        "id_referencia": Int32(12),
        "id_actividad": Int32(5),
        "tipo": "CAPTURA_YAPE",
        "archivo": {
            "url": "https://cdn.paygrid.pe/pagos/12/yape.png",
            "formato": "png",
            "tamano_kb": Int32(150)
        },
        "monto_detectado": 450.0,
        "codigo_operacion": "YP-500111",
        "subido_por": {
            "id_usuario": Int32(11),
            "nombre": "Lucía Vargas Peña"
        },
        "fecha_subida": ISODate("2026-11-02T09:01:00Z"),
        "estado_validacion": "VALIDADO",
        "etiquetas": [
            "pago",
            "yape"
        ]
    }
]);
print("Documentos comprobantes:");
printjson(db.comprobantes.countDocuments({}));

db.bitacora_auditoria.drop();
db.createCollection("bitacora_auditoria", {
    "validator": {
        "$jsonSchema": {
            "bsonType": "object",
            "required": [
                "fecha",
                "administrador",
                "entidad",
                "id_registro",
                "accion",
                "cambios",
                "motivo"
            ],
            "properties": {
                "fecha": {
                    "bsonType": "date",
                    "description": "Fecha de la acción"
                },
                "administrador": {
                    "bsonType": "object",
                    "required": [
                        "id_usuario",
                        "nombre",
                        "rol"
                    ],
                    "properties": {
                        "id_usuario": {
                            "bsonType": "int",
                            "minimum": 1,
                            "description": "Id del administrador"
                        },
                        "nombre": {
                            "bsonType": "string",
                            "description": "Nombre"
                        },
                        "rol": {
                            "enum": [
                                "ADMIN_GENERAL",
                                "SOPORTE_BASICO"
                            ]
                        }
                    }
                },
                "entidad": {
                    "enum": [
                        "Gasto",
                        "Pago",
                        "Usuario",
                        "Actividad"
                    ],
                    "description": "Entidad afectada"
                },
                "id_registro": {
                    "bsonType": "int",
                    "minimum": 1,
                    "description": "Id del registro afectado"
                },
                "accion": {
                    "enum": [
                        "INSERT",
                        "UPDATE",
                        "DELETE",
                        "ANULACION",
                        "AJUSTE",
                        "SUSPENSION"
                    ]
                },
                "cambios": {
                    "bsonType": "array",
                    "minItems": 1,
                    "items": {
                        "bsonType": "object",
                        "required": [
                            "campo"
                        ]
                    }
                },
                "motivo": {
                    "bsonType": "string",
                    "description": "Justificación; obligatoria"
                }
            }
        }
    },
    "validationLevel": "strict",
    "validationAction": "error"
});
db.bitacora_auditoria.insertMany([
    {
        "fecha": ISODate("2026-10-14T09:00:00Z"),
        "administrador": {
            "id_usuario": Int32(15),
            "nombre": "Carla Benavides Ortiz",
            "rol": "ADMIN_GENERAL"
        },
        "entidad": "Gasto",
        "id_registro": Int32(6),
        "accion": "ANULACION",
        "cambios": [
            {
                "campo": "estado",
                "valor_anterior": "VALIDO",
                "valor_nuevo": "ANULADO"
            },
            {
                "campo": "impacto_financiero",
                "valor_anterior": 60.0,
                "valor_nuevo": 0.0
            }
        ],
        "motivo": "Gasto duplicado - reporte 3"
    },
    {
        "fecha": ISODate("2026-11-21T08:00:00Z"),
        "administrador": {
            "id_usuario": Int32(15),
            "nombre": "Carla Benavides Ortiz",
            "rol": "ADMIN_GENERAL"
        },
        "entidad": "Usuario",
        "id_registro": Int32(8),
        "accion": "SUSPENSION",
        "cambios": [
            {
                "campo": "estado_usuario",
                "valor_anterior": "ACTIVO",
                "valor_nuevo": "SUSPENDIDO"
            }
        ],
        "motivo": "Intentos fallidos repetidos"
    }
]);
print("Documentos bitacora_auditoria:");
printjson(db.bitacora_auditoria.countDocuments({}));

// ---------- Índices ----------
// actividades_resumen: un documento por actividad de SQL Server -> índice ÚNICO.
db.actividades_resumen.createIndex({ id_actividad: 1 }, { unique: true, name: 'uq_actividad_id' });
// comprobantes: búsqueda por gasto/pago de origen. No es único porque un mismo gasto o pago
// puede tener más de un comprobante (por ejemplo, la boleta y una foto adicional).
db.comprobantes.createIndex({ origen: 1, id_referencia: 1 }, { name: 'ix_comprobante_origen_referencia' });
// bitacora_auditoria: las consultas filtran y ordenan por fecha (más reciente primero).
db.bitacora_auditoria.createIndex({ fecha: -1 }, { name: 'ix_bitacora_fecha' });
print("Índices creados:");
printjson(db.actividades_resumen.getIndexes().map(i => i.name));
printjson(db.comprobantes.getIndexes().map(i => i.name));
printjson(db.bitacora_auditoria.getIndexes().map(i => i.name));

// ---------- Consultas y agregaciones, ordenadas por historia de usuario ----------

// ============================================================================
// HU03: CREACIÓN DE ACTIVIDAD (RF03)
// ============================================================================
use('PayGrid');
print("\nHU03: CREACIÓN DE ACTIVIDAD ");

// HU03 (1) N02 - Actividades abiertas con gasto de al menos S/ 300 (find)
// Responsable: Cuicapuza Flores, Danielynn Alejandra
// Filtra actividades en soles que siguen abiertas ($in) y cuyo gasto total es de al menos S/ 300 ($gte).
print("=== HU03 - N02: Actividades abiertas con gasto de al menos S/ 300 ===");
printjson(db.actividades_resumen.find({ "moneda": "PEN", "estado": { "$in": ["ACTIVA", "EN_LIQUIDACION"] }, "totales.total_gastado": { "$gte": 300 } }, { "nombre": 1, "estado": 1, "totales.total_gastado": 1, "totales.presupuesto": 1, "_id": 0 }).toArray());

// HU03 (2) A04 - Top 3 actividades en soles con mayor gasto y su presupuesto (aggregate)
// Responsable: Cuicapuza Flores, Danielynn Alejandra
// Proyecta nombre, gasto y presupuesto de las actividades en soles y muestra las 3 con mayor gasto.
use('PayGrid');
print("=== HU03- A04: Top 3 actividades en soles con mayor gasto y su presupuesto ===");
printjson(db.actividades_resumen.aggregate([
    {
        "$match": {
            "moneda": "PEN"
        }
    },
    {
        "$project": {
            "_id": 0,
            "nombre": 1,
            "estado": 1,
            "total_gastado": "$totales.total_gastado",
            "presupuesto": "$totales.presupuesto"
        }
    },
    {
        "$sort": {
            "total_gastado": -1
        }
    },
    {
        "$limit": 3
    }
]).toArray());

// ============================================================================
// HU06: ADJUNTAR COMPROBANTE DE GASTO (RF07)
// ============================================================================
use('PayGrid');
print("\n##### HU06: ADJUNTAR COMPROBANTE DE GASTO #####");

// HU06 (1) N07 - Boletas o facturas con algún ítem mayor a S/ 40 (find)
// Responsable: Sanchez Ortiz, Diego Mariano
// Boletas o facturas que tienen algún ítem con precio mayor a S/ 40 (consulta sobre un arreglo de subdocumentos).
print("=== HU06 (1) N07: Boletas o facturas con algún ítem mayor a S/ 40 ===");
printjson(db.comprobantes.find({ "tipo": { "$in": ["BOLETA", "FACTURA"] }, "items.precio": { "$gt": 40 }, "origen": "GASTO", "id_actividad": { "$in": [1, 2, 3, 4, 5] } }, { "tipo": 1, "emisor.razon_social": 1, "monto_detectado": 1, "_id": 0, "items": 1 }).toArray());

// HU06 (2) N10 - Comprobantes de viaje en disputa (find)
// Responsable: Tolentino Cardoza, Brenda Ivana
// Comprobantes que tienen a la vez las etiquetas viaje y en_disputa.
print("=== HU06 (2) N10: Comprobantes de viaje en disputa ===");
printjson(db.comprobantes.find({ "$and": [{ "etiquetas": "viaje" }, { "etiquetas": "en_disputa" }] }, { "id_referencia": 1, "tipo": 1, "monto_detectado": 1, "etiquetas": 1, "_id": 0 }).toArray());

// HU06 (3) A01 - Total y promedio del monto detectado por tipo de comprobante de gasto validado en PEN (actividades iniciales) (aggregate)
// Responsable: Sanchez Ortiz, Diego Mariano
// Agrupa los comprobantes de gasto validados por tipo y calcula cantidad, total ($sum) y promedio ($avg).
print("=== HU06 (3) A01: Total y promedio del monto detectado por tipo de comprobante de gasto validado en PEN (actividades iniciales) ===");
printjson(db.comprobantes.aggregate([
    {
        "$match": {
            "estado_validacion": "VALIDADO",
            "origen": "GASTO",
            "id_actividad": {
                "$in": [
                    1,
                    2,
                    3,
                    4,
                    5
                ]
            }
        }
    },
    {
        "$group": {
            "_id": "$tipo",
            "cantidad": {
                "$sum": 1
            },
            "monto_total": {
                "$sum": "$monto_detectado"
            },
            "monto_promedio": {
                "$avg": "$monto_detectado"
            }
        }
    },
    {
        "$sort": {
            "monto_total": -1
        }
    }
]).toArray());

// ============================================================================
// HU10: CONSULTA DE SALDO NETO (RF12)
// ============================================================================
use('PayGrid')
print("\n##### HU10: CONSULTA DE SALDO NETO #####");

// HU10 (1) N03 - Las 2 actividades con mayor gasto en PEN (find)
// Responsable: Ibarra Romero, José Alfredo
// Ordena por total gastado de mayor a menor (sort -1) y se queda con las 2 primeras (limit).
print("=== HU10 (1) N03: Las 2 actividades con mayor gasto en PEN ===");
printjson(db.actividades_resumen.find({ "moneda": "PEN" }, { "nombre": 1, "totales.total_gastado": 1, "_id": 0 }).sort({ "totales.total_gastado": -1 }).limit(2).toArray());

// HU10 (2) N11 - Resumen de una sola actividad (findOne) (findOne)
// Responsable: Cuicapuza Flores, Danielynn Alejandra
// Devuelve un solo documento (findOne) con el resumen de la actividad 3.
print("=== HU10 (2) N11: Resumen de una sola actividad (findOne) ===");
printjson(db.actividades_resumen.findOne({ "id_actividad": 3 }, { "nombre": 1, "estado": 1, "totales": 1, "_id": 0 }));

// HU10 (3) A03 - Gasto total por categoría de actividad en PEN (aggregate)
// Responsable: Ibarra Romero, José Alfredo
// Agrupa las actividades en soles no canceladas por categoría y suma su gasto total.
print("=== HU10 (3) A03: Gasto total por categoría de actividad en PEN ===");
printjson(db.actividades_resumen.aggregate([
    {
        "$match": {
            "estado": {
                "$ne": "CANCELADA"
            },
            "moneda": "PEN"
        }
    },
    {
        "$group": {
            "_id": "$categoria",
            "actividades": {
                "$sum": 1
            },
            "total_gastado": {
                "$sum": "$totales.total_gastado"
            }
        }
    },
    {
        "$sort": {
            "total_gastado": -1
        }
    }
]).toArray());

// ============================================================================
// HU11: REPORTE DE DEUDORES (RF12)
// ============================================================================
print("\n##### HU11: REPORTE DE DEUDORES #####");

// HU11 (1) N04 - Actividades no cerradas con participantes que deben (find)
// Responsable: Ibarra Romero, José Alfredo
// Actividades que no están cerradas ni canceladas ($nin) y que tienen al menos un participante con saldo negativo ($lt 0).
print("=== HU11 (1) N04: Actividades no cerradas con participantes que deben ===");
printjson(db.actividades_resumen.find({ "estado": { "$nin": ["CERRADA", "CANCELADA"] }, "participantes.saldo_neto": { "$lt": 0 } }, { "nombre": 1, "participantes.nombre": 1, "participantes.saldo_neto": 1, "_id": 0 }).toArray());

// ============================================================================
// HU12: HISTORIAL DE ACTIVIDADES (RF12)
// ============================================================================
print("\n##### HU12: HISTORIAL DE ACTIVIDADES #####");

// HU12 (1) N01 - Actividades en las que participa un usuario (find)
// Responsable: Cuicapuza Flores, Danielynn Alejandra
// Busca dentro del arreglo embebido participantes las actividades del usuario 1 y las ordena de la más reciente a la más antigua.
print("=== HU12 (1) N01: Actividades en las que participa un usuario ===");
printjson(db.actividades_resumen.find({ "participantes.id_usuario": 1 }, { "nombre": 1, "estado": 1, "totales.total_gastado": 1, "_id": 0 }).sort({ "fecha_evento": -1 }).toArray());

// ============================================================================
// HU14: REPORTE DE INCIDENCIAS (RF14)
// ============================================================================
print("\n##### HU14: REPORTE DE INCIDENCIAS #####");

// HU14 (1) N08 - Comprobantes pendientes o rechazados (del más antiguo al más reciente) (find)
// Responsable: Sanchez Ortiz, Diego Mariano
// Comprobantes pendientes o rechazados ($or), del más antiguo al más reciente.
print("=== HU14 (1) N08: Comprobantes pendientes o rechazados (del más antiguo al más reciente) ===");
printjson(db.comprobantes.find({ "$or": [{ "estado_validacion": "PENDIENTE" }, { "estado_validacion": "RECHAZADO" }] }, { "origen": 1, "id_referencia": 1, "tipo": 1, "estado_validacion": 1, "subido_por.nombre": 1, "_id": 0, "etiquetas": 1 }).sort({ "fecha_subida": 1 }).toArray());

// HU14 (2) N12 - Segunda página de comprobantes (skip + limit, 5 por página) (find)
// Responsable: Sanchez Ortiz, Diego Mariano
// Paginación: salta los 5 primeros comprobantes (skip) y muestra los 5 siguientes (limit).
print("=== HU14 (2) N12: Segunda página de comprobantes (skip + limit, 5 por página) ===");
printjson(db.comprobantes.find({}, { "origen": 1, "id_referencia": 1, "tipo": 1, "_id": 0 }).sort({ "fecha_subida": -1 }).skip(5).limit(5).toArray());

// HU14 (3) A05 - Comprobantes por estado de validación en actividades de viaje (aggregate)
// Responsable: Tolentino Cardoza, Brenda Ivana
// Agrupa los comprobantes etiquetados como viaje según su estado de validación.
print("=== HU14 (3) A05: Comprobantes por estado de validación en actividades de viaje ===");
printjson(db.comprobantes.aggregate([
    {
        "$match": {
            "etiquetas": "viaje"
        }
    },
    {
        "$group": {
            "_id": "$estado_validacion",
            "cantidad": {
                "$sum": 1
            }
        }
    },
    {
        "$sort": {
            "cantidad": -1
        }
    }
]).toArray());

// ============================================================================
// HU15: BITÁCORA DE AUDITORÍA (RF15)
// ============================================================================
print("\n##### HU15: BITÁCORA DE AUDITORÍA #####");

// HU15 (1) N05 - Acciones de la administradora general en noviembre (find)
// Responsable: Meléndez Geldres, José Luis
// Acciones de la administradora (id 15) dentro de noviembre usando un rango de fechas ($gte / $lt).
print("=== HU15 (1) N05: Acciones de la administradora general en noviembre ===");
printjson(db.bitacora_auditoria.find({ "administrador.id_usuario": 15, "fecha": { "$gte": ISODate("2026-11-01T00:00:00Z"), "$lt": ISODate("2026-12-01T00:00:00Z") } }, { "fecha": 1, "entidad": 1, "id_registro": 1, "accion": 1, "motivo": 1, "_id": 0 }).sort({ "fecha": -1 }).toArray());

// HU15 (2) N06 - Cantidad de anulaciones hechas por un ADMIN_GENERAL (countDocuments)
// Responsable: Meléndez Geldres, José Luis
// Cuenta (countDocuments) las anulaciones registradas por un ADMIN_GENERAL; ambas condiciones con $and.
print("=== HU15 (2) N06: Cantidad de anulaciones hechas por un ADMIN_GENERAL ===");
printjson(db.bitacora_auditoria.countDocuments({ "$and": [{ "administrador.rol": "ADMIN_GENERAL" }, { "accion": "ANULACION" }] }));

// HU15 (3) A02 - Cantidad de acciones de auditoría por administrador (aggregate)
// Responsable: Meléndez Geldres, José Luis
// Agrupa la bitácora por administrador y cuenta cuántas acciones hizo cada uno.
print("=== HU15 (3) A02: Cantidad de acciones de auditoría por administrador ===");
printjson(db.bitacora_auditoria.aggregate([
    {
        "$group": {
            "_id": "$administrador.nombre",
            "total_acciones": {
                "$sum": 1
            }
        }
    },
    {
        "$sort": {
            "total_acciones": -1
        }
    }
]).toArray());

// ============================================================================
// HU17: REVISIÓN DE AJUSTES FINANCIEROS (RF17)
// ============================================================================
print("\n##### HU17: REVISIÓN DE AJUSTES FINANCIEROS #####");

// HU17 (1) N09 - Eventos de auditoría que cambiaron el impacto financiero de un gasto (find)
// Responsable: Tolentino Cardoza, Brenda Ivana
// Eventos de auditoría sobre gastos cuyo arreglo cambios incluye el campo impacto_financiero.
print("=== HU17 (1) N09: Eventos de auditoría que cambiaron el impacto financiero de un gasto ===");
printjson(db.bitacora_auditoria.find({ "entidad": "Gasto", "cambios.campo": "impacto_financiero" }, { "id_registro": 1, "accion": 1, "cambios": 1, "motivo": 1, "administrador.nombre": 1, "_id": 0 }).toArray());

// ---------- CRUD de prueba ----------
// C01 - insertOne(): registrar un comprobante (HU06, Sanchez Ortiz, Diego Mariano)
print("=== C01 ===");
printjson(db.comprobantes.insertOne({ "origen": "GASTO", "id_referencia": Int32(13), "id_actividad": Int32(5), "tipo": "BOLETA", "archivo": { "url": "https://cdn.paygrid.pe/gastos/13/super.jpg", "formato": "jpg", "tamano_kb": Int32(540) }, "monto_detectado": 210.0, "subido_por": { "id_usuario": Int32(11), "nombre": "Lucía Vargas Peña" }, "fecha_subida": ISODate("2026-11-27T10:00:00Z"), "estado_validacion": "PENDIENTE", "etiquetas": ["vivienda"] }));

// C02 - updateOne() con $set: validar el comprobante registrado (HU14, Meléndez Geldres, José Luis)
print("=== C02 ===");
printjson(db.comprobantes.updateOne({ "origen": "GASTO", "id_referencia": 13, "monto_detectado": 210, "estado_validacion": "PENDIENTE" }, { "$set": { "estado_validacion": "VALIDADO" } }));

// C03 - updateMany() con $push: etiquetar todos los comprobantes de la actividad 5 (HU06, Cuicapuza Flores, Danielynn Alejandra)
print("=== C03 ===");
printjson(db.comprobantes.updateMany({ "id_actividad": 5 }, { "$push": { "etiquetas": "depa_miraflores" } }));

// C04 - updateOne() con $inc: aumentar temporalmente el presupuesto de la actividad 5 (HU03, Ibarra Romero, José Alfredo)
print("=== C04 ===");
printjson(db.actividades_resumen.updateOne({ "id_actividad": 5 }, { "$inc": { "totales.presupuesto": 100 } }));

printjson(db.actividades_resumen.findOne({ "id_actividad": 5 }, { "totales.presupuesto": 1, "_id": 0 }));
db.actividades_resumen.updateOne({ "id_actividad": 5 }, { $inc: { "totales.presupuesto": -100 } });

// C05 - deleteOne(): eliminar el comprobante de prueba (HU06, Tolentino Cardoza, Brenda Ivana)
print("=== C05 ===");
printjson(db.comprobantes.deleteOne({ "origen": "GASTO", "id_referencia": 13, "archivo.url": "https://cdn.paygrid.pe/gastos/13/super.jpg" }));

// Restauración de etiquetas iniciales después de las pruebas C03/C05 (no es otra consulta evaluada).
db.comprobantes.updateOne({ "origen": "GASTO", "id_referencia": 12 }, { $set: { "etiquetas": ["vivienda"] } });
db.comprobantes.updateOne({ "origen": "PAGO", "id_referencia": 12 }, { $set: { "etiquetas": ["pago", "yape"] } });

// ---------- Pruebas negativas de validación ----------
print("=== Validacion 1 ===");
try { db.comprobantes.insertOne({ "origen": "COMPRA", "id_referencia": "99", "id_actividad": Int32(1), "tipo": "BOLETA", "archivo": { "url": "https://cdn.paygrid.pe/x.jpg", "formato": "jpg" }, "subido_por": { "id_usuario": Int32(1), "nombre": "X" }, "fecha_subida": ISODate("2026-11-29T00:00:00Z"), "estado_validacion": "PENDIENTE" }); print("ERROR: se aceptó"); }
catch (e) { print("Rechazado correctamente: " + e.message); }

print("=== Validacion 2 ===");
try { db.actividades_resumen.insertOne({ "id_actividad": Int32(0) }); print("ERROR: se aceptó"); }
catch (e) { print("Rechazado correctamente: " + e.message); }

print("=== Validacion 3 ===");
try { db.bitacora_auditoria.insertOne({ "entidad": "Gasto", "id_registro": Int32(1) }); print("ERROR: se aceptó"); }
catch (e) { print("Rechazado correctamente: " + e.message); }


printjson(db.actividades_resumen.countDocuments({}));
printjson(db.comprobantes.countDocuments({}));
printjson(db.bitacora_auditoria.countDocuments({}));


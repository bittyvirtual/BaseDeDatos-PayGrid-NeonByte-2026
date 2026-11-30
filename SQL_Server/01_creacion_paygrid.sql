CREATE DATABASE PayGrid;


GO
USE PayGrid;


GO
CREATE TABLE Institucion_Educativa (
    id_institucion INT           IDENTITY (1, 1) CONSTRAINT PK_Institucion PRIMARY KEY,
    nombre         VARCHAR (150) NOT NULL CONSTRAINT UQ_Institucion_nombre UNIQUE,
    siglas         VARCHAR (20)  NOT NULL CONSTRAINT UQ_Institucion_siglas UNIQUE,
    dominio_correo VARCHAR (100) NOT NULL CONSTRAINT UQ_Institucion_dominio UNIQUE,
    estado_activo  BIT           CONSTRAINT DF_Institucion_estado DEFAULT 1 NOT NULL
);

CREATE TABLE Usuario (
    id_usuario       INT           IDENTITY (1, 1) CONSTRAINT PK_Usuario PRIMARY KEY,
    id_institucion   INT           NOT NULL,
    nombres          VARCHAR (100) NOT NULL,
    apellidos        VARCHAR (100) NOT NULL,
    correo           VARCHAR (150) NOT NULL CONSTRAINT UQ_Usuario_correo UNIQUE,
    telefono         VARCHAR (20)  NULL,
    contrasenia_hash VARCHAR (255) NOT NULL,
    estado_usuario   VARCHAR (20)  CONSTRAINT DF_Usuario_estado DEFAULT 'ACTIVO' NOT NULL CONSTRAINT CK_Usuario_estado CHECK (estado_usuario IN ('ACTIVO', 'INACTIVO', 'SUSPENDIDO', 'BLOQUEADO')),
    fecha_registro   DATETIME      CONSTRAINT DF_Usuario_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Usuario_Institucion FOREIGN KEY (id_institucion) REFERENCES Institucion_Educativa (id_institucion)
);

CREATE TABLE Rol (
    id_rol           INT           IDENTITY (1, 1) CONSTRAINT PK_Rol PRIMARY KEY,
    nombre           VARCHAR (50)  NOT NULL CONSTRAINT UQ_Rol_nombre UNIQUE,
    descripcion      VARCHAR (200) NULL,
    nivel_privilegio INT           NOT NULL CONSTRAINT CK_Rol_nivel CHECK (nivel_privilegio >= 1)
);

CREATE TABLE Usuario_Rol (
    id_usuario_rol   INT      IDENTITY (1, 1) CONSTRAINT PK_Usuario_Rol PRIMARY KEY,
    id_usuario       INT      NOT NULL,
    id_rol           INT      NOT NULL,
    fecha_asignacion DATETIME CONSTRAINT DF_UsuarioRol_fecha DEFAULT GETDATE() NOT NULL,
    estado_activo    BIT      CONSTRAINT DF_UsuarioRol_estado DEFAULT 1 NOT NULL,
    CONSTRAINT UQ_Usuario_Rol UNIQUE (id_usuario, id_rol),
    CONSTRAINT FK_UsuarioRol_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_UsuarioRol_Rol FOREIGN KEY (id_rol) REFERENCES Rol (id_rol)
);

CREATE TABLE Intento_Acceso (
    id_intento    INT           IDENTITY (1, 1) CONSTRAINT PK_Intento_Acceso PRIMARY KEY,
    id_usuario    INT           NULL,
    fecha_intento DATETIME      CONSTRAINT DF_Intento_fecha DEFAULT GETDATE() NOT NULL,
    direccion_ip  VARCHAR (45)  NOT NULL,
    dispositivo   VARCHAR (100) NULL,
    fue_exitoso   BIT           NOT NULL,
    motivo_fallo  VARCHAR (150) NULL,
    CONSTRAINT FK_Intento_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Metodo_Pago (
    id_metodo_pago       INT           IDENTITY (1, 1) CONSTRAINT PK_Metodo_Pago PRIMARY KEY,
    nombre               VARCHAR (50)  NOT NULL CONSTRAINT UQ_MetodoPago_nombre UNIQUE,
    descripcion          VARCHAR (200) NULL,
    requiere_comprobante BIT           NOT NULL,
    estado_activo        BIT           CONSTRAINT DF_MetodoPago_estado DEFAULT 1 NOT NULL
);

CREATE TABLE Cuenta_Cobro_Usuario (
    id_cuenta_cobro        INT           IDENTITY (1, 1) CONSTRAINT PK_Cuenta_Cobro PRIMARY KEY,
    id_usuario             INT           NOT NULL,
    id_metodo_pago         INT           NOT NULL,
    alias_cuenta           VARCHAR (100) NULL,
    numero_cuenta_telefono VARCHAR (30)  NOT NULL,
    cci                    VARCHAR (20)  NULL,
    es_principal           BIT           CONSTRAINT DF_Cuenta_principal DEFAULT 0 NOT NULL,
    CONSTRAINT FK_Cuenta_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Cuenta_Metodo FOREIGN KEY (id_metodo_pago) REFERENCES Metodo_Pago (id_metodo_pago)
);

/* ---------- Dominio 2: Actividades colaborativas ---------- */
CREATE TABLE Moneda (
    id_moneda  INT          IDENTITY (1, 1) CONSTRAINT PK_Moneda PRIMARY KEY,
    codigo_iso CHAR (3)     NOT NULL CONSTRAINT UQ_Moneda_iso UNIQUE CONSTRAINT CK_Moneda_iso CHECK (codigo_iso IN ('PEN', 'USD')),
    nombre     VARCHAR (50) NOT NULL CONSTRAINT UQ_Moneda_nombre UNIQUE,
    simbolo    VARCHAR (5)  NOT NULL
);

CREATE TABLE Categoria_Actividad (
    id_categoria_actividad INT           IDENTITY (1, 1) CONSTRAINT PK_Categoria_Actividad PRIMARY KEY,
    nombre                 VARCHAR (80)  NOT NULL CONSTRAINT UQ_CatActividad_nombre UNIQUE,
    descripcion            VARCHAR (200) NULL
);

CREATE TABLE Estado_Actividad (
    id_estado_actividad   INT           IDENTITY (1, 1) CONSTRAINT PK_Estado_Actividad PRIMARY KEY,
    nombre                VARCHAR (50)  NOT NULL CONSTRAINT UQ_EstActividad_nombre UNIQUE,
    descripcion           VARCHAR (200) NULL,
    permite_nuevos_gastos BIT           NOT NULL
);

CREATE TABLE Actividad (
    id_actividad           INT             IDENTITY (1, 1) CONSTRAINT PK_Actividad PRIMARY KEY,
    id_categoria_actividad INT             NOT NULL,
    id_estado_actividad    INT             NOT NULL,
    id_moneda              INT             NOT NULL,
    id_usuario_creador     INT             NOT NULL,
    nombre                 VARCHAR (150)   NOT NULL,
    descripcion            VARCHAR (300)   NULL,
    presupuesto_estimado   DECIMAL (10, 2) NULL CONSTRAINT CK_Actividad_presupuesto CHECK (presupuesto_estimado >= 0),
    fecha_evento           DATE            NULL,
    fecha_creacion         DATETIME        CONSTRAINT DF_Actividad_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Actividad_Categoria FOREIGN KEY (id_categoria_actividad) REFERENCES Categoria_Actividad (id_categoria_actividad),
    CONSTRAINT FK_Actividad_Estado FOREIGN KEY (id_estado_actividad) REFERENCES Estado_Actividad (id_estado_actividad),
    CONSTRAINT FK_Actividad_Moneda FOREIGN KEY (id_moneda) REFERENCES Moneda (id_moneda),
    CONSTRAINT FK_Actividad_Creador FOREIGN KEY (id_usuario_creador) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Participante_Actividad (
    id_participante_actividad INT             IDENTITY (1, 1) CONSTRAINT PK_Participante_Actividad PRIMARY KEY,
    id_actividad              INT             NOT NULL,
    id_usuario                INT             NOT NULL,
    es_organizador            BIT             CONSTRAINT DF_Participante_org DEFAULT 0 NOT NULL,
    saldo_neto_calculado      DECIMAL (10, 2) CONSTRAINT DF_Participante_saldo DEFAULT 0 NOT NULL,
    fecha_ingreso             DATETIME        CONSTRAINT DF_Participante_fecha DEFAULT GETDATE() NOT NULL,
    estado_participacion      VARCHAR (20)    CONSTRAINT DF_Participante_estado DEFAULT 'ACTIVO' NOT NULL CONSTRAINT CK_Participante_estado CHECK (estado_participacion IN ('ACTIVO', 'RETIRADO')),
    CONSTRAINT UQ_Participante_Actividad UNIQUE (id_actividad, id_usuario),
    CONSTRAINT FK_Participante_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad),
    CONSTRAINT FK_Participante_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Invitacion (
    id_invitacion        INT          IDENTITY (1, 1) CONSTRAINT PK_Invitacion PRIMARY KEY,
    id_actividad         INT          NOT NULL,
    id_usuario_invitador INT          NOT NULL,
    id_usuario_invitado  INT          NOT NULL,
    estado_invitacion    VARCHAR (20) CONSTRAINT DF_Invitacion_estado DEFAULT 'PENDIENTE' NOT NULL CONSTRAINT CK_Invitacion_estado CHECK (estado_invitacion IN ('PENDIENTE', 'ACEPTADA', 'RECHAZADA')),
    fecha_envio          DATETIME     CONSTRAINT DF_Invitacion_envio DEFAULT GETDATE() NOT NULL,
    fecha_respuesta      DATETIME     NULL,
    CONSTRAINT UQ_Invitacion UNIQUE (id_actividad, id_usuario_invitado),
    CONSTRAINT CK_Invitacion_distintos CHECK (id_usuario_invitador <> id_usuario_invitado),
    CONSTRAINT FK_Invitacion_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad),
    CONSTRAINT FK_Invitacion_Invitador FOREIGN KEY (id_usuario_invitador) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Invitacion_Invitado FOREIGN KEY (id_usuario_invitado) REFERENCES Usuario (id_usuario)
);

/* ---------- Dominio 3: Motor financiero de gastos y pagos ---------- */
CREATE TABLE Categoria_Gasto (
    id_categoria_gasto INT           IDENTITY (1, 1) CONSTRAINT PK_Categoria_Gasto PRIMARY KEY,
    nombre             VARCHAR (80)  NOT NULL CONSTRAINT UQ_CatGasto_nombre UNIQUE,
    descripcion        VARCHAR (200) NULL
);

CREATE TABLE Estado_Gasto (
    id_estado_gasto INT           IDENTITY (1, 1) CONSTRAINT PK_Estado_Gasto PRIMARY KEY,
    nombre          VARCHAR (50)  NOT NULL CONSTRAINT UQ_EstGasto_nombre UNIQUE,
    descripcion     VARCHAR (200) NULL,
    afecta_saldo    BIT           CONSTRAINT DF_EstGasto_afecta DEFAULT 1 NOT NULL
);

CREATE TABLE Tipo_Division (
    id_tipo_division INT           IDENTITY (1, 1) CONSTRAINT PK_Tipo_Division PRIMARY KEY,
    nombre           VARCHAR (50)  NOT NULL CONSTRAINT UQ_TipoDivision_nombre UNIQUE,
    descripcion      VARCHAR (200) NULL
);

CREATE TABLE Gasto (
    id_gasto           INT             IDENTITY (1, 1) CONSTRAINT PK_Gasto PRIMARY KEY,
    id_actividad       INT             NOT NULL,
    id_usuario_pagador INT             NOT NULL,
    id_categoria_gasto INT             NOT NULL,
    id_estado_gasto    INT             NOT NULL,
    id_tipo_division   INT             NOT NULL,
    concepto           VARCHAR (200)   NOT NULL,
    monto_total        DECIMAL (10, 2) NOT NULL CONSTRAINT CK_Gasto_monto CHECK (monto_total > 0),
    fecha_gasto        DATETIME        CONSTRAINT DF_Gasto_fecha DEFAULT GETDATE() NOT NULL,
    fecha_registro     DATETIME        CONSTRAINT DF_Gasto_registro DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Gasto_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad),
    CONSTRAINT FK_Gasto_Pagador FOREIGN KEY (id_usuario_pagador) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Gasto_Categoria FOREIGN KEY (id_categoria_gasto) REFERENCES Categoria_Gasto (id_categoria_gasto),
    CONSTRAINT FK_Gasto_Estado FOREIGN KEY (id_estado_gasto) REFERENCES Estado_Gasto (id_estado_gasto),
    CONSTRAINT FK_Gasto_TipoDivision FOREIGN KEY (id_tipo_division) REFERENCES Tipo_Division (id_tipo_division)
);

CREATE TABLE Distribucion_Gasto (
    id_distribucion_gasto     INT             IDENTITY (1, 1) CONSTRAINT PK_Distribucion_Gasto PRIMARY KEY,
    id_gasto                  INT             NOT NULL,
    id_participante_actividad INT             NOT NULL,
    porcentaje_asignado       DECIMAL (5, 2)  NULL CONSTRAINT CK_Distribucion_pct CHECK (porcentaje_asignado > 0
                                                                                         AND porcentaje_asignado <= 100),
    monto_asignado            DECIMAL (10, 2) NOT NULL CONSTRAINT CK_Distribucion_monto CHECK (monto_asignado > 0),
    esta_pagado               BIT             CONSTRAINT DF_Distribucion_pagado DEFAULT 0 NOT NULL,
    CONSTRAINT UQ_Distribucion_Gasto UNIQUE (id_gasto, id_participante_actividad),
    CONSTRAINT FK_Distribucion_Gasto FOREIGN KEY (id_gasto) REFERENCES Gasto (id_gasto),
    CONSTRAINT FK_Distribucion_Participante FOREIGN KEY (id_participante_actividad) REFERENCES Participante_Actividad (id_participante_actividad)
);

CREATE TABLE Comprobante_Gasto (
    id_comprobante_gasto INT           IDENTITY (1, 1) CONSTRAINT PK_Comprobante_Gasto PRIMARY KEY,
    id_gasto             INT           NOT NULL,
    tipo_documento       VARCHAR (30)  NULL,
    numero_comprobante   VARCHAR (50)  NULL,
    archivo_url          VARCHAR (500) NOT NULL,
    fecha_subida         DATETIME      CONSTRAINT DF_ComprobanteGasto_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_ComprobanteGasto_Gasto FOREIGN KEY (id_gasto) REFERENCES Gasto (id_gasto)
);

CREATE TABLE Comentario_Gasto (
    id_comentario    INT           IDENTITY (1, 1) CONSTRAINT PK_Comentario_Gasto PRIMARY KEY,
    id_gasto         INT           NOT NULL,
    id_usuario       INT           NOT NULL,
    contenido        VARCHAR (500) NOT NULL CONSTRAINT CK_Comentario_contenido CHECK (LEN(contenido) > 0),
    fecha_comentario DATETIME      CONSTRAINT DF_Comentario_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Comentario_Gasto FOREIGN KEY (id_gasto) REFERENCES Gasto (id_gasto),
    CONSTRAINT FK_Comentario_Usuario FOREIGN KEY (id_usuario) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Estado_Pago (
    id_estado_pago INT           IDENTITY (1, 1) CONSTRAINT PK_Estado_Pago PRIMARY KEY,
    nombre         VARCHAR (50)  NOT NULL CONSTRAINT UQ_EstPago_nombre UNIQUE,
    descripcion    VARCHAR (200) NULL
);

CREATE TABLE Pago (
    id_pago            INT             IDENTITY (1, 1) CONSTRAINT PK_Pago PRIMARY KEY,
    id_actividad       INT             NOT NULL,
    id_usuario_origen  INT             NOT NULL,
    id_usuario_destino INT             NOT NULL,
    id_metodo_pago     INT             NOT NULL,
    id_estado_pago     INT             NOT NULL,
    monto              DECIMAL (10, 2) NOT NULL CONSTRAINT CK_Pago_monto CHECK (monto > 0),
    codigo_operacion   VARCHAR (50)    NULL,
    nota               VARCHAR (200)   NULL,
    fecha_pago         DATETIME        CONSTRAINT DF_Pago_fecha DEFAULT GETDATE() NOT NULL,
    fecha_confirmacion DATETIME        NULL,
    CONSTRAINT CK_Pago_distintos CHECK (id_usuario_origen <> id_usuario_destino),
    CONSTRAINT FK_Pago_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad),
    CONSTRAINT FK_Pago_Origen FOREIGN KEY (id_usuario_origen) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Pago_Destino FOREIGN KEY (id_usuario_destino) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Pago_Metodo FOREIGN KEY (id_metodo_pago) REFERENCES Metodo_Pago (id_metodo_pago),
    CONSTRAINT FK_Pago_Estado FOREIGN KEY (id_estado_pago) REFERENCES Estado_Pago (id_estado_pago)
);

CREATE TABLE Comprobante_Pago (
    id_comprobante_pago INT           IDENTITY (1, 1) CONSTRAINT PK_Comprobante_Pago PRIMARY KEY,
    id_pago             INT           NOT NULL,
    archivo_url         VARCHAR (500) NOT NULL,
    fecha_subida        DATETIME      CONSTRAINT DF_ComprobantePago_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_ComprobantePago_Pago FOREIGN KEY (id_pago) REFERENCES Pago (id_pago)
);

/* ---------- Dominio 4: Auditoría y soporte administrativo ---------- */
CREATE TABLE Tipo_Incidencia (
    id_tipo_incidencia INT           IDENTITY (1, 1) CONSTRAINT PK_Tipo_Incidencia PRIMARY KEY,
    nombre             VARCHAR (80)  NOT NULL CONSTRAINT UQ_TipoIncidencia_nombre UNIQUE,
    descripcion        VARCHAR (200) NULL,
    prioridad_sla      VARCHAR (10)  NOT NULL CONSTRAINT CK_TipoIncidencia_sla CHECK (prioridad_sla IN ('BAJA', 'MEDIA', 'ALTA', 'CRITICA'))
);

CREATE TABLE Reporte_Incidencia (
    id_reporte          INT           IDENTITY (1, 1) CONSTRAINT PK_Reporte_Incidencia PRIMARY KEY,
    id_tipo_incidencia  INT           NOT NULL,
    id_usuario_reporta  INT           NOT NULL,
    id_usuario_asignado INT           NULL,
    id_actividad        INT           NULL,
    id_gasto            INT           NULL,
    id_pago             INT           NULL,
    descripcion         VARCHAR (500) NOT NULL,
    evidencia_url       VARCHAR (500) NULL,
    estado_reporte      VARCHAR (20)  CONSTRAINT DF_Reporte_estado DEFAULT 'ABIERTO' NOT NULL CONSTRAINT CK_Reporte_estado CHECK (estado_reporte IN ('ABIERTO', 'EN_REVISION', 'RESUELTO', 'RECHAZADO')),
    fecha_reporte       DATETIME      CONSTRAINT DF_Reporte_fecha DEFAULT GETDATE() NOT NULL,
    fecha_resolucion    DATETIME      NULL,
    CONSTRAINT CK_Reporte_distintos CHECK (id_usuario_asignado IS NULL
                                           OR id_usuario_reporta <> id_usuario_asignado),
    CONSTRAINT FK_Reporte_Tipo FOREIGN KEY (id_tipo_incidencia) REFERENCES Tipo_Incidencia (id_tipo_incidencia),
    CONSTRAINT FK_Reporte_Reporta FOREIGN KEY (id_usuario_reporta) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Reporte_Asignado FOREIGN KEY (id_usuario_asignado) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Reporte_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad),
    CONSTRAINT FK_Reporte_Gasto FOREIGN KEY (id_gasto) REFERENCES Gasto (id_gasto),
    CONSTRAINT FK_Reporte_Pago FOREIGN KEY (id_pago) REFERENCES Pago (id_pago)
);

CREATE TABLE Ajuste_Gasto (
    id_ajuste                INT             IDENTITY (1, 1) CONSTRAINT PK_Ajuste_Gasto PRIMARY KEY,
    id_gasto                 INT             NOT NULL,
    id_reporte               INT             NULL,
    id_usuario_administrador INT             NOT NULL,
    monto_anterior           DECIMAL (10, 2) NOT NULL CONSTRAINT CK_Ajuste_anterior CHECK (monto_anterior >= 0),
    monto_nuevo              DECIMAL (10, 2) NOT NULL CONSTRAINT CK_Ajuste_nuevo CHECK (monto_nuevo >= 0),
    motivo                   VARCHAR (300)   NOT NULL,
    fecha_ajuste             DATETIME        CONSTRAINT DF_Ajuste_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT CK_Ajuste_distintos CHECK (monto_nuevo <> monto_anterior),
    CONSTRAINT FK_Ajuste_Gasto FOREIGN KEY (id_gasto) REFERENCES Gasto (id_gasto),
    CONSTRAINT FK_Ajuste_Reporte FOREIGN KEY (id_reporte) REFERENCES Reporte_Incidencia (id_reporte),
    CONSTRAINT FK_Ajuste_Admin FOREIGN KEY (id_usuario_administrador) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Auditoria_Cambio (
    id_auditoria             INT           IDENTITY (1, 1) CONSTRAINT PK_Auditoria_Cambio PRIMARY KEY,
    id_usuario_administrador INT           NOT NULL,
    tabla_afectada           VARCHAR (100) NOT NULL,
    id_registro_afectado     INT           NOT NULL,
    accion                   VARCHAR (20)  NOT NULL CONSTRAINT CK_Auditoria_accion CHECK (accion IN ('INSERT', 'UPDATE', 'DELETE')),
    valor_anterior           VARCHAR (MAX) NULL,
    valor_nuevo              VARCHAR (MAX) NULL,
    motivo                   VARCHAR (300) NULL,
    direccion_ip             VARCHAR (45)  NULL,
    fecha_cambio             DATETIME      CONSTRAINT DF_Auditoria_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Auditoria_Admin FOREIGN KEY (id_usuario_administrador) REFERENCES Usuario (id_usuario)
);

CREATE TABLE Notificacion (
    id_notificacion         INT           IDENTITY (1, 1) CONSTRAINT PK_Notificacion PRIMARY KEY,
    id_usuario_destinatario INT           NOT NULL,
    id_actividad            INT           NULL,
    tipo_notificacion       VARCHAR (40)  NOT NULL,
    titulo                  VARCHAR (150) NOT NULL,
    mensaje                 VARCHAR (500) NOT NULL,
    leido                   BIT           CONSTRAINT DF_Notificacion_leido DEFAULT 0 NOT NULL,
    fecha_envio             DATETIME      CONSTRAINT DF_Notificacion_fecha DEFAULT GETDATE() NOT NULL,
    CONSTRAINT FK_Notificacion_Usuario FOREIGN KEY (id_usuario_destinatario) REFERENCES Usuario (id_usuario),
    CONSTRAINT FK_Notificacion_Actividad FOREIGN KEY (id_actividad) REFERENCES Actividad (id_actividad)
);
/* ============================================================
   PROYECTO: AndesMarket 360 SpA
   ASIGNATURA: Inteligencia de Negocios
   MODELO: Esquema Estrella
   MOTOR: Microsoft SQL Server

   Granularidad:
   Una fila de Fact_Ventas representa una línea de producto
   perteneciente a una venta.

   Tabla de hechos:
   Fact_Ventas

   Dimensiones:
   Dim_Tiempo
   Dim_Producto
   Dim_Cliente
   Dim_Sucursal
   Dim_Vendedor
   Dim_Canal
   Dim_Promocion
   ============================================================ */


/* ============================================================
   1. DIMENSIÓN TIEMPO
   ============================================================ */

CREATE TABLE dbo.Dim_Tiempo
(
    id_tiempo      INT       NOT NULL,
    fecha          DATE      NOT NULL,
    dia            TINYINT   NOT NULL,
    mes            TINYINT   NOT NULL,
    trimestre      TINYINT   NOT NULL,
    anio           SMALLINT  NOT NULL,

    CONSTRAINT PK_Dim_Tiempo
        PRIMARY KEY (id_tiempo),

    CONSTRAINT UQ_Dim_Tiempo_Fecha
        UNIQUE (fecha),

    CONSTRAINT CK_Dim_Tiempo_Dia
        CHECK (dia BETWEEN 1 AND 31),

    CONSTRAINT CK_Dim_Tiempo_Mes
        CHECK (mes BETWEEN 1 AND 12),

    CONSTRAINT CK_Dim_Tiempo_Trimestre
        CHECK (trimestre BETWEEN 1 AND 4)
);
GO


/* ============================================================
   2. DIMENSIÓN PRODUCTO
   ============================================================ */

CREATE TABLE dbo.Dim_Producto
(
    id_producto   INT            NOT NULL,
    nombre        NVARCHAR(150)  NOT NULL,
    categoria     NVARCHAR(100)  NOT NULL,
    subcategoria  NVARCHAR(100)  NOT NULL,
    marca         NVARCHAR(100)  NOT NULL,

    CONSTRAINT PK_Dim_Producto
        PRIMARY KEY (id_producto)
);
GO


/* ============================================================
   3. DIMENSIÓN CLIENTE
   ============================================================ */

CREATE TABLE dbo.Dim_Cliente
(
    id_cliente      INT            NOT NULL,
    segmento        NVARCHAR(100)  NOT NULL,
    comuna          NVARCHAR(100)  NOT NULL,
    region          NVARCHAR(100)  NOT NULL,
    fecha_registro  DATE           NOT NULL,

    CONSTRAINT PK_Dim_Cliente
        PRIMARY KEY (id_cliente)
);
GO


/* ============================================================
   4. DIMENSIÓN SUCURSAL
   ============================================================ */

CREATE TABLE dbo.Dim_Sucursal
(
    id_sucursal  INT            NOT NULL,
    nombre       NVARCHAR(150)  NOT NULL,
    comuna       NVARCHAR(100)  NOT NULL,
    region       NVARCHAR(100)  NOT NULL,

    CONSTRAINT PK_Dim_Sucursal
        PRIMARY KEY (id_sucursal)
);
GO


/* ============================================================
   5. DIMENSIÓN VENDEDOR
   ============================================================ */

CREATE TABLE dbo.Dim_Vendedor
(
    id_vendedor  INT            NOT NULL,
    nombre       NVARCHAR(150)  NOT NULL,
    cargo        NVARCHAR(100)  NOT NULL,

    CONSTRAINT PK_Dim_Vendedor
        PRIMARY KEY (id_vendedor)
);
GO


/* ============================================================
   6. DIMENSIÓN CANAL
   ============================================================ */

CREATE TABLE dbo.Dim_Canal
(
    id_canal      INT            NOT NULL,
    nombre_canal  NVARCHAR(100)  NOT NULL,

    CONSTRAINT PK_Dim_Canal
        PRIMARY KEY (id_canal),

    CONSTRAINT UQ_Dim_Canal_Nombre
        UNIQUE (nombre_canal)
);
GO


/* ============================================================
   7. DIMENSIÓN PROMOCIÓN
   ============================================================ */

CREATE TABLE dbo.Dim_Promocion
(
    id_promocion  INT            NOT NULL,
    nombre        NVARCHAR(150)  NOT NULL,
    tipo          NVARCHAR(100)  NOT NULL,
    fecha_inicio  DATE           NULL,
    fecha_fin     DATE           NULL,

    CONSTRAINT PK_Dim_Promocion
        PRIMARY KEY (id_promocion),

    CONSTRAINT CK_Dim_Promocion_Fechas
        CHECK
        (
            fecha_inicio IS NULL
            OR fecha_fin IS NULL
            OR fecha_fin >= fecha_inicio
        )
);
GO


/* ============================================================
   REGISTRO ESPECIAL PARA VENTAS SIN PROMOCIÓN

   Una venta puede no tener promoción.
   Para evitar NULL en la FK se utiliza el registro 0.
   ============================================================ */

INSERT INTO dbo.Dim_Promocion
(
    id_promocion,
    nombre,
    tipo,
    fecha_inicio,
    fecha_fin
)
VALUES
(
    0,
    N'Sin Promoción',
    N'Sin Promoción',
    NULL,
    NULL
);
GO


/* ============================================================
   8. TABLA DE HECHOS FACT_VENTAS

   Granularidad:
   Una fila representa una línea de producto dentro de una venta.
   ============================================================ */

CREATE TABLE dbo.Fact_Ventas
(
    /* Clave sustituta de la tabla de hechos */
    id_fact_venta BIGINT IDENTITY(1,1) NOT NULL,

    /* Dimensión degenerada:
       identifica la venta operacional */
    id_venta INT NOT NULL,

    /* Claves foráneas */
    id_tiempo     INT NOT NULL,
    id_producto   INT NOT NULL,
    id_cliente    INT NOT NULL,
    id_sucursal   INT NOT NULL,
    id_vendedor   INT NOT NULL,
    id_canal      INT NOT NULL,

    id_promocion INT NOT NULL
        CONSTRAINT DF_Fact_Ventas_Promocion
        DEFAULT (0),

    /* ========================================================
       MEDIDAS ALMACENADAS
       ======================================================== */

    cantidad             INT            NOT NULL,
    precio_unitario      DECIMAL(18,2)  NOT NULL,
    descuento_unitario   DECIMAL(18,2)  NOT NULL,
    costo_unitario       DECIMAL(18,2)  NOT NULL,


    /* ========================================================
       MEDIDAS DERIVADAS
       ======================================================== */

    venta_neta AS
    (
        (precio_unitario - descuento_unitario)
        * cantidad
    ) PERSISTED,

    descuento_total AS
    (
        descuento_unitario * cantidad
    ) PERSISTED,

    costo_total AS
    (
        costo_unitario * cantidad
    ) PERSISTED,

    margen_bruto AS
    (
        ((precio_unitario - descuento_unitario) * cantidad)
        -
        (costo_unitario * cantidad)
    ) PERSISTED,


    /* ========================================================
       PRIMARY KEY
       ======================================================== */

    CONSTRAINT PK_Fact_Ventas
        PRIMARY KEY (id_fact_venta),


    /* ========================================================
       FOREIGN KEYS
       ======================================================== */

    CONSTRAINT FK_Fact_Ventas_Tiempo
        FOREIGN KEY (id_tiempo)
        REFERENCES dbo.Dim_Tiempo(id_tiempo),

    CONSTRAINT FK_Fact_Ventas_Producto
        FOREIGN KEY (id_producto)
        REFERENCES dbo.Dim_Producto(id_producto),

    CONSTRAINT FK_Fact_Ventas_Cliente
        FOREIGN KEY (id_cliente)
        REFERENCES dbo.Dim_Cliente(id_cliente),

    CONSTRAINT FK_Fact_Ventas_Sucursal
        FOREIGN KEY (id_sucursal)
        REFERENCES dbo.Dim_Sucursal(id_sucursal),

    CONSTRAINT FK_Fact_Ventas_Vendedor
        FOREIGN KEY (id_vendedor)
        REFERENCES dbo.Dim_Vendedor(id_vendedor),

    CONSTRAINT FK_Fact_Ventas_Canal
        FOREIGN KEY (id_canal)
        REFERENCES dbo.Dim_Canal(id_canal),

    CONSTRAINT FK_Fact_Ventas_Promocion
        FOREIGN KEY (id_promocion)
        REFERENCES dbo.Dim_Promocion(id_promocion),


    /* ========================================================
       RESTRICCIONES DE INTEGRIDAD
       ======================================================== */

    CONSTRAINT CK_Fact_Ventas_Cantidad
        CHECK (cantidad > 0),

    CONSTRAINT CK_Fact_Ventas_Precio
        CHECK (precio_unitario >= 0),

    CONSTRAINT CK_Fact_Ventas_Descuento
        CHECK (descuento_unitario >= 0),

    CONSTRAINT CK_Fact_Ventas_Costo
        CHECK (costo_unitario >= 0),

    CONSTRAINT CK_Fact_Ventas_Descuento_Precio
        CHECK (descuento_unitario <= precio_unitario)
);

GO
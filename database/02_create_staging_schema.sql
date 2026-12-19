USE AndesMarket_Dev;
GO
CREATE SCHEMA stg;
GO
CREATE TABLE stg.Ventas
(
    nro_venta INT NOT NULL,
    fecha_venta DATE NOT NULL,
    id_tiempo INT NOT NULL,
    id_producto INT NOT NULL,
    producto NVARCHAR(150) NOT NULL,
    categoria NVARCHAR(100) NOT NULL,
    subcategoria NVARCHAR(100) NOT NULL,
    marca NVARCHAR(100) NULL,
    id_cliente INT NOT NULL,
    segmento_cliente NVARCHAR(100) NULL,
    comuna_cliente NVARCHAR(100) NULL,
    region_cliente NVARCHAR(100) NOT NULL,
    fecha_registro_cliente DATE NOT NULL,
    id_sucursal INT NOT NULL,
    sucursal NVARCHAR(150) NOT NULL,
    comuna_sucursal NVARCHAR(100) NOT NULL,
    region_sucursal NVARCHAR(100) NOT NULL,
    id_vendedor INT NOT NULL,
    vendedor NVARCHAR(150) NOT NULL,
    cargo_vendedor NVARCHAR(100) NULL,
    id_canal INT NOT NULL,
    canal NVARCHAR(100) NOT NULL,
    id_promocion INT NOT NULL,
    promocion NVARCHAR(150) NULL,
    tipo_promocion NVARCHAR(100) NULL,
    inicio_promocion DATE NULL,
    fin_promocion DATE NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(18,2) NOT NULL,
    descuento_unitario DECIMAL(18,2) NOT NULL,
    costo_unitario DECIMAL(18,2) NOT NULL
);
GO

select * from stg.Ventas;
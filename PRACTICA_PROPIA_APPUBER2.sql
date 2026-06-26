USE master
GO

CREATE DATABASE UberAppDB
GO
------------------TABLAS SIN DEPENDENCIAS------------------
CREATE TABLE TipoProducto(
	IdTipo			INT IDENTITY(1,1)		NOT NULL,
	Descripcion		NVARCHAR(50)			NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	DeletedAt		DATETIME2				NULL,

	CONSTRAINT PK_TipoProD PRIMARY KEY (IdTipo)
);
GO

CREATE TABLE EstadoPedido(
	IdEstado		INT IDENTITY(1,1)		NOT NULL,
	Descripcion		NVARCHAR(50)			NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	DeletedAt		DATETIME2				NULL,

	CONSTRAINT PK_EstadoPedido PRIMARY KEY (IdEstado),
	CONSTRAINT UQ_Estado UNIQUE (Descripcion)
);
GO
CREATE TABLE Usuarios(
	IdUsuario		UNIQUEIDENTIFIER		NOT NULL DEFAULT NEWID(),
	Nombre			NVARCHAR(50)			NOT NULL,
	Correo			NVARCHAR(100)			NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	UpdatedAt		DATETIME2				NULL,
	DeletedAt		DATETIME2				NULL,
	
	CONSTRAINT PK_Usuarios PRIMARY KEY (IdUsuario),
	CONSTRAINT UQ_Correo UNIQUE (Correo)
);
GO

CREATE TABLE Restaurantes(
	IdRestaurante	UNIQUEIDENTIFIER		NOT NULL DEFAULT NEWID(),
	Nombre			NVARCHAR(50)			NOT NULL,
	Direccion		NVARCHAR(200)			NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	UpdatedAt		DATETIME2				NULL,
	DeletedAt		DATETIME2				NULL,

	CONSTRAINT PK_Restaurantes PRIMARY KEY (IdRestaurante)
);
GO
-----------------------TABLAS CON DEPENDENCIAS----------------------------
CREATE TABLE Productos(
	IdProducto		UNIQUEIDENTIFIER		NOT NULL DEFAULT NEWID(),
	Nombre			NVARCHAR(50)			NOT NULL,
	Precio			DECIMAL(10,2)			NOT NULL,
	Estado			BIT						NOT NULL DEFAULT 1,
	Stock			INT						NOT NULL,
	RestauranteId	UNIQUEIDENTIFIER		NOT NULL,
	IdTipo			INT						NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	UpdatedAt		DATETIME2				NULL,
	DeletedAt		DATETIME2				NULL,

	CONSTRAINT PK_Productos PRIMARY KEY (IdProducto),

	CONSTRAINT FK_Productos_Restaurante FOREIGN KEY (RestauranteId)
		REFERENCES Restaurantes(IdRestaurante),
	CONSTRAINT FK_Productos_TipoProd FOREIGN KEY (IdTipo)
		REFERENCES TipoProducto(IdTipo),

	CONSTRAINT CK_Precio CHECK (Precio > 0),
	CONSTRAINT CK_Stock CHECK (Stock >= 0)
);
GO

CREATE TABLE PedidoCabecera(
	IdPedido		UNIQUEIDENTIFIER		NOT NULL DEFAULT NEWID(),
	Usuario_pedId	UNIQUEIDENTIFIER		NOT NULL,
	Restau_respId	UNIQUEIDENTIFIER		NOT NULL,
	Estado			INT						NOT NULL,
	TotalPagar		DECIMAL(10,2)			NOT NULL,
	CreatedAt		DATETIME2				NOT NULL DEFAULT SYSUTCDATETIME(),
	CompletedAt		DATETIME2				NULL,
	DeletedAt		DATETIME2				NULL,

	CONSTRAINT PK_PedidoCabecera PRIMARY KEY (IdPedido),

	CONSTRAINT FK_PedidoCabecera_Restaurante FOREIGN KEY (Restau_respId)
		REFERENCES Restaurantes(IdRestaurante),
	CONSTRAINT FK_PedidoCabecera_Usuario FOREIGN KEY (Usuario_pedId)
		REFERENCES Usuarios(IdUsuario),
	CONSTRAINT FK_PedidoCabecera_EstadoPedido FOREIGN KEY (Estado)
		REFERENCES EstadoPedido(IdEstado),

	--CONSTRAINT CK_Estado CHECK (Estado IN (1,2,3,4)) ya no es necesario pero recuerda que puedes hacer esto
	CONSTRAINT CK_TotalPagar CHECK (TotalPagar >= 0)
);
GO

CREATE TABLE PedidoDetalle(
	IdDetalle		UNIQUEIDENTIFIER			NOT NULL DEFAULT NEWID(),	
	IdPedido		UNIQUEIDENTIFIER			NOT NULL,
	IdProducto		UNIQUEIDENTIFIER			NOT NULL,
	Cantidad		INT							NOT NULL,
	PrecioUnit		DECIMAL(10,2)				NOT NULL,
	SubTotal		DECIMAL(10,2)				NOT NULL,

	CONSTRAINT PK_PedDet PRIMARY KEY (IdDetalle),

	CONSTRAINT FK_PedDet_PedCab FOREIGN KEY (IdPedido)
		REFERENCES PedidoCabecera(IdPedido),
	CONSTRAINT FK_PedDet_Productos FOREIGN KEY (IdProducto)
		REFERENCES Productos(IdProducto),

	CONSTRAINT CK_Cantidad CHECK (Cantidad > 0),
	CONSTRAINT CK_PrecioUnit CHECK (PrecioUnit > 0),
	CONSTRAINT CK_SubTotal CHECK (SubTotal > 0),
	CONSTRAINT CK_SubTotal2 CHECK (SubTotal = Cantidad * PrecioUnit)-- esto es bastante practico
);
GO

------------OPCION QUE ME PROPUSO CHATGPT-------------------------
--INDICES UNITARIOS
CREATE INDEX idx_ped_usuario 
	ON PedidoCabecera(Usuario_pedId);
CREATE INDEX idx_ped_restaurante 
	ON PedidoCabecera(Restau_respId);
CREATE INDEX idx_det_pedido 
	ON PedidoDetalle(IdPedido);
CREATE INDEX idx_det_producto 
	ON PedidoDetalle(IdProducto);
CREATE INDEX idx_usuario_correo 
ON Usuarios(Correo);
--INDICES COMPUESTO--
CREATE INDEX idx_pedido_usuario_fecha
ON PedidoCabecera(Usuario_pedId, CreatedAt)
WHERE DeletedAt IS NULL;

CREATE INDEX idx_productos_activos
ON Productos(Estado)
WHERE DeletedAt IS NULL;
--esto hay que cambiarlo
--PedsCab	=>	PedidoCabecera
--PedDet	=>	PedidoDetalle
--TipoProD	=>	TipoProducto

-------------RELLENADO DE TABLAS-----------------------------
ALTER TABLE TipoProducto
	ADD CONSTRAINT UQ_TipoProducto UNIQUE (Descripcion);

DECLARE @TipoProd NVARCHAR(50) = 'DESSERT'; 
IF NOT EXISTS (
    SELECT 1 FROM TipoProducto WHERE Descripcion = @TipoProd
) 
BEGIN
    INSERT INTO TipoProducto(Descripcion)
    VALUES (@TipoProd);
END
--SI NO EXISTE un registro con Descripcion = 'DRINK'
--ENTONCES inserta 'DRINK'

SELECT * 
FROM TipoProducto 
-- Store each stock adjustment as an audit record and add an index for product history lookups.
IF OBJECT_ID(N'dbo.StockMovements', N'U') IS NULL
BEGIN
	CREATE TABLE dbo.StockMovements
	(
		StockMovementId int NOT NULL,
		ProductId int NOT NULL,
		UserId int NOT NULL,
		QuantityChange int NOT NULL,
		OldQuantity int NOT NULL,
		NewQuantity int NOT NULL,
		Reason varchar(250) NOT NULL,
		AdjustedAt datetime NOT NULL,
		CONSTRAINT PK_StockMovements PRIMARY KEY (StockMovementId),
		CONSTRAINT FK_StockMovements_Products FOREIGN KEY (ProductId) REFERENCES dbo.Products (ProductId),
		CONSTRAINT FK_StockMovements_Users FOREIGN KEY (UserId) REFERENCES dbo.Users (UserId),
		CONSTRAINT CK_StockMovements_QuantityChange CHECK (QuantityChange <> 0),
		CONSTRAINT CK_StockMovements_NewQuantity CHECK (NewQuantity >= 0)
	);
END;

IF NOT EXISTS
(
	SELECT 1
	FROM sys.indexes
	WHERE object_id = OBJECT_ID(N'dbo.StockMovements')
	  AND name = N'IX_StockMovements_Product_AdjustedAt'
)
BEGIN
	CREATE INDEX IX_StockMovements_Product_AdjustedAt
		ON dbo.StockMovements (ProductId, AdjustedAt DESC);
END;

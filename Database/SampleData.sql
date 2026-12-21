-- Sample sales and inventory seed data for a presentation database.
-- Safe to run once. Historical sales are attributed to the first active administrator.
-- The transaction makes the seed all-or-nothing; existing sample SKUs stop a duplicate run before changes begin.
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
	BEGIN TRANSACTION;

	IF EXISTS
	(
		SELECT 1 FROM dbo.Products
		WHERE SKU IN ('DRK-002','DRK-003','DRK-004','DAI-001','BAK-001','PAN-001',
					  'PAN-002','PAN-003','PAN-004','SNK-001','HOM-001','HOM-002')
	)
		THROW 50001, 'Sample product SKUs already exist; no data was changed.', 1;

	DECLARE @AdminUserId int;
	SELECT TOP (1) @AdminUserId = UserId
	FROM dbo.Users
	WHERE Role = 'Admin' AND IsActive = 1
	ORDER BY UserId;

	IF @AdminUserId IS NULL
		THROW 50002, 'Create an active administrator account before adding sample records.', 1;

	-- Add only categories that are not already present, assigning new keys after the current maximum.
	DECLARE @CategorySeed TABLE (Name varchar(100) NOT NULL, Description varchar(250) NOT NULL);
	INSERT INTO @CategorySeed (Name, Description)
	VALUES
		('Bakery', 'Bread and baked goods'),
		('Dairy', 'Milk and chilled dairy products'),
		('Drinks', 'Bottled and packaged beverages'),
		('Household', 'Everyday household essentials'),
		('Pantry', 'Staple food and cooking ingredients'),
		('Snacks', 'Biscuits and packaged snacks');

	DECLARE @NewCategories TABLE (CategoryId int NOT NULL, Name varchar(100) NOT NULL);
	INSERT INTO @NewCategories (CategoryId, Name)
	SELECT (SELECT ISNULL(MAX(CategoryId), 0) FROM dbo.Categories WITH (TABLOCKX, HOLDLOCK))
		   + ROW_NUMBER() OVER (ORDER BY s.Name), s.Name
	FROM @CategorySeed s
	WHERE NOT EXISTS (SELECT 1 FROM dbo.Categories c WHERE c.Name = s.Name);

	INSERT INTO dbo.Categories (CategoryId, Name, Description, IsActive, CreatedAt)
	SELECT n.CategoryId, n.Name, s.Description, 1, '2026-11-01T08:00:00'
	FROM @NewCategories n
	JOIN @CategorySeed s ON s.Name = n.Name;

	DECLARE @ProductSeed TABLE
	(
		CategoryName varchar(100) NOT NULL,
		SKU varchar(50) NOT NULL,
		Name varchar(100) NOT NULL,
		Description varchar(500) NOT NULL,
		UnitPrice decimal(10,2) NOT NULL,
		InitialQuantity int NOT NULL
	);
	INSERT INTO @ProductSeed (CategoryName, SKU, Name, Description, UnitPrice, InitialQuantity)
	VALUES
		('Drinks', 'DRK-002', 'Bottled Water 1.5L', 'Still drinking water, 1.5 litre bottle', 50.00, 180),
		('Drinks', 'DRK-003', 'Cola 500ml', 'Carbonated cola drink, 500 ml bottle', 80.00, 140),
		('Drinks', 'DRK-004', 'Mango Juice 1L', 'Mango juice drink, 1 litre carton', 180.00, 90),
		('Dairy', 'DAI-001', 'Fresh Milk 500ml', 'Pasteurised fresh milk, 500 ml packet', 70.00, 130),
		('Bakery', 'BAK-001', 'White Bread', 'Standard white sandwich loaf', 65.00, 100),
		('Pantry', 'PAN-001', 'Rice 1kg', 'Long-grain white rice, 1 kg packet', 220.00, 80),
		('Pantry', 'PAN-002', 'Sugar 1kg', 'White granulated sugar, 1 kg packet', 190.00, 85),
		('Pantry', 'PAN-003', 'Cooking Oil 1L', 'Vegetable cooking oil, 1 litre bottle', 350.00, 70),
		('Snacks', 'SNK-001', 'Tea Biscuits 400g', 'Assorted tea biscuits, 400 g packet', 120.00, 110),
		('Household', 'HOM-001', 'Laundry Soap Bar', 'Multipurpose laundry soap bar', 150.00, 75),
		('Household', 'HOM-002', 'Toothpaste 100ml', 'Mint toothpaste, 100 ml tube', 180.00, 65),
		('Pantry', 'PAN-004', 'Tea Leaves 250g', 'Loose black tea leaves, 250 g packet', 260.00, 60);

	INSERT INTO dbo.Products
		(ProductId, CategoryId, SKU, Name, Description, UnitPrice, QuantityInStock, IsActive, CreatedAt, UpdatedAt)
	SELECT (SELECT ISNULL(MAX(ProductId), 0) FROM dbo.Products WITH (TABLOCKX, HOLDLOCK))
		   + ROW_NUMBER() OVER (ORDER BY s.SKU),
		   c.CategoryId, s.SKU, s.Name, s.Description, s.UnitPrice, s.InitialQuantity, 1,
		   '2026-11-01T08:30:00', '2026-11-01T08:30:00'
	FROM @ProductSeed s
	JOIN dbo.Categories c ON c.Name = s.CategoryName;

	DECLARE @SampleProducts TABLE
	(
		ProductNo int NOT NULL,
		ProductId int NOT NULL,
		SKU varchar(50) NOT NULL,
		UnitPrice decimal(10,2) NOT NULL,
		Available int NOT NULL
	);
	INSERT INTO @SampleProducts (ProductNo, ProductId, SKU, UnitPrice, Available)
	SELECT ROW_NUMBER() OVER (ORDER BY SKU), ProductId, SKU, UnitPrice, QuantityInStock
	FROM dbo.Products
	WHERE SKU IN ('DRK-002','DRK-003','DRK-004','DAI-001','BAK-001','PAN-001',
				  'PAN-002','PAN-003','PAN-004','SNK-001','HOM-001','HOM-002');

	-- These fixed dates and payment methods make the generated history repeatable for demos.
	DECLARE @Sales TABLE
	(
		SampleNo int NOT NULL,
		SaleDate datetime NOT NULL,
		PaymentMethod varchar(30) NOT NULL,
		ExtraPaid decimal(10,2) NOT NULL
	);
	INSERT INTO @Sales (SampleNo, SaleDate, PaymentMethod, ExtraPaid)
	VALUES
		(1,  '2026-11-01T09:18:00', 'Cash', 50.00),
		(2,  '2026-11-03T11:42:00', 'M-Pesa', 0.00),
		(3,  '2026-11-05T14:06:00', 'Cash', 100.00),
		(4,  '2026-11-07T10:31:00', 'Card', 0.00),
		(5,  '2026-11-09T16:20:00', 'M-Pesa', 0.00),
		(6,  '2026-11-11T12:14:00', 'Cash', 50.00),
		(7,  '2026-11-13T09:55:00', 'Card', 0.00),
		(8,  '2026-11-15T13:08:00', 'M-Pesa', 0.00),
		(9,  '2026-11-17T17:26:00', 'Cash', 100.00),
		(10, '2026-11-19T10:43:00', 'M-Pesa', 0.00),
		(11, '2026-11-21T15:11:00', 'Cash', 50.00),
		(12, '2026-11-23T11:32:00', 'Card', 0.00),
		(13, '2026-11-25T16:04:00', 'M-Pesa', 0.00),
		(14, '2026-11-27T09:47:00', 'Cash', 100.00),
		(15, '2026-11-29T14:38:00', 'Card', 0.00),
		(16, '2026-12-01T10:16:00', 'M-Pesa', 0.00),
		(17, '2026-12-03T13:52:00', 'Cash', 50.00),
		(18, '2026-12-05T16:27:00', 'Card', 0.00),
		(19, '2026-12-07T11:05:00', 'M-Pesa', 0.00),
		(20, '2026-12-09T15:43:00', 'Cash', 100.00),
		(21, '2026-12-11T09:29:00', 'Card', 0.00),
		(22, '2026-12-13T12:57:00', 'M-Pesa', 0.00),
		(23, '2026-12-15T10:22:00', 'Cash', 50.00),
		(24, '2026-12-16T14:41:00', 'M-Pesa', 0.00),
		(25, '2026-12-17T11:16:00', 'Card', 0.00),
		(26, '2026-12-18T16:33:00', 'Cash', 100.00),
		(27, '2026-12-19T13:24:00', 'M-Pesa', 0.00),
		(28, '2026-12-20T10:08:00', 'Cash', 50.00),
		(29, '2026-12-21T09:36:00', 'Card', 0.00),
		(30, '2026-12-21T15:12:00', 'M-Pesa', 0.00);

	-- Generate two deterministic product lines per sale, then calculate totals using the checkout tax rate.
	DECLARE @SaleLines TABLE
	(
		SampleNo int NOT NULL,
		ProductNo int NOT NULL,
		Quantity int NOT NULL,
		ProductId int NOT NULL,
		UnitPrice decimal(10,2) NOT NULL
	);
	INSERT INTO @SaleLines (SampleNo, ProductNo, Quantity, ProductId, UnitPrice)
	SELECT s.SampleNo, pick.ProductNo, pick.Quantity, p.ProductId, p.UnitPrice
	FROM @Sales s
	CROSS APPLY
	(
		VALUES
			((s.SampleNo * 5) % 12 + 1, s.SampleNo % 3 + 1),
			((s.SampleNo * 7 + 3) % 12 + 1, (s.SampleNo + 1) % 2 + 1)
	) pick (ProductNo, Quantity)
	JOIN @SampleProducts p ON p.ProductNo = pick.ProductNo;

	DECLARE @Totals TABLE
	(
		SampleNo int NOT NULL,
		Subtotal decimal(12,2) NOT NULL,
		Tax decimal(12,2) NOT NULL,
		TotalAmount decimal(12,2) NOT NULL
	);
	INSERT INTO @Totals (SampleNo, Subtotal, Tax, TotalAmount)
	SELECT SampleNo, Subtotal, ROUND(Subtotal * 0.16, 2), Subtotal + ROUND(Subtotal * 0.16, 2)
	FROM
	(
		SELECT SampleNo, SUM(UnitPrice * Quantity) AS Subtotal
		FROM @SaleLines
		GROUP BY SampleNo
	) subtotals;

	-- Check aggregate demand before applying any stock deductions so insufficient inventory aborts the seed.
	IF EXISTS
	(
		SELECT 1
		FROM @SaleLines l
		JOIN @SampleProducts p ON p.ProductNo = l.ProductNo
		GROUP BY p.ProductNo, p.Available
		HAVING SUM(l.Quantity) > p.Available
	)
		THROW 50003, 'Sample sales exceed available stock; no data was changed.', 1;

	-- Allocate explicit keys so this seed works with schemas whose primary keys are not IDENTITY columns.
	DECLARE @SaleIds TABLE (SampleNo int NOT NULL, SaleId int NOT NULL);
	INSERT INTO @SaleIds (SampleNo, SaleId)
	SELECT SampleNo,
		   (SELECT ISNULL(MAX(SaleId), 0) FROM dbo.Sales WITH (TABLOCKX, HOLDLOCK))
		   + ROW_NUMBER() OVER (ORDER BY SampleNo)
	FROM @Sales;

	INSERT INTO dbo.Sales (SaleId, UserId, SaleDate, TotalAmount, PaymentMethod, AmountPaid, ChangeDue)
	SELECT ids.SaleId, @AdminUserId, s.SaleDate, t.TotalAmount,
		   s.PaymentMethod, t.TotalAmount + s.ExtraPaid, s.ExtraPaid
	FROM @Sales s
	JOIN @Totals t ON t.SampleNo = s.SampleNo
	JOIN @SaleIds ids ON ids.SampleNo = s.SampleNo;

	DECLARE @SaleItemIds TABLE (SampleNo int NOT NULL, ProductNo int NOT NULL, SaleItemId int NOT NULL);
	INSERT INTO @SaleItemIds (SampleNo, ProductNo, SaleItemId)
	SELECT SampleNo, ProductNo,
		   (SELECT ISNULL(MAX(SaleItemId), 0) FROM dbo.SaleItems WITH (TABLOCKX, HOLDLOCK))
		   + ROW_NUMBER() OVER (ORDER BY SampleNo, ProductNo)
	FROM @SaleLines;

	INSERT INTO dbo.SaleItems (SaleItemId, SaleId, ProductId, Quantity, UnitPrice, Total)
	SELECT itemIds.SaleItemId, saleIds.SaleId, lines.ProductId, lines.Quantity,
		   lines.UnitPrice, lines.UnitPrice * lines.Quantity
	FROM @SaleLines lines
	JOIN @SaleIds saleIds ON saleIds.SampleNo = lines.SampleNo
	JOIN @SaleItemIds itemIds ON itemIds.SampleNo = lines.SampleNo AND itemIds.ProductNo = lines.ProductNo;

	UPDATE p
	SET p.QuantityInStock = p.QuantityInStock - sold.QuantitySold,
		p.UpdatedAt = '2026-12-21T15:12:00'
	FROM dbo.Products p
	JOIN
	(
		SELECT ProductId, SUM(Quantity) AS QuantitySold
		FROM @SaleLines
		GROUP BY ProductId
	) sold ON sold.ProductId = p.ProductId;

	COMMIT TRANSACTION;
	SELECT 'Sample records added' AS Result,
		   (SELECT COUNT(*) FROM @Sales) AS SalesAdded,
		   (SELECT COUNT(*) FROM @SaleLines) AS SaleItemsAdded,
		   CAST('2026-11-01' AS date) AS FirstSaleDate,
		   CAST('2026-12-21' AS date) AS LastSaleDate;
END TRY
BEGIN CATCH
	IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
	THROW;
END CATCH;

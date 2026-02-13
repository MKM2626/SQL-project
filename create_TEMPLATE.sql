IF DB_ID('CompanyDB') IS NOT NULL
	BEGIN
		PRINT 'Database exists - dropping.';

		USE master;
		ALTER DATABASE CompanyDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;

		DROP DATABASE CompanyDB;
	END
GO

PRINT 'Creating database.';

CREATE DATABASE CompanyDB;

GO

USE CompanyDB;

GO

PRINT 'Creating ';

PRINT 'Creating Customer';

CREATE TABLE Customer
(	CustomerID		INT IDENTITY PRIMARY KEY, 
	FirstName		VARCHAR(25) NOT NULL, 
	LastName		VARCHAR(25) NOT NULL,
	Email			VARCHAR(320) NOT NULL,
	PasswordHash	VARCHAR(80) NOT NULL, 
	NewsLetter		CHAR(1) NOT NULL DEFAULT 'Y',
	Referrer		INT NULL,

	CHECK (NewsLetter IN ('Y', 'N')),
	CHECK (Referrer != CustomerID)
);

PRINT 'Creating Categories';

CREATE TABLE Categories
(	CategoryID		SMALLINT IDENTITY PRIMARY KEY,
	CategoryName	VARCHAR(25) NOT NULL UNIQUE
);

PRINT 'Creating CustomerInterests';

CREATE TABLE CustomerInterest
(	CategoryID		SMALLINT NOT NULL FOREIGN KEY REFERENCES Categories(CategoryID),
	CustomerID		INT NOT NULL FOREIGN KEY REFERENCES Customer(CustomerID),
	CONSTRAINT CustIntPK PRIMARY KEY (CategoryID, CustomerID)
);

PRINT 'Creating Addresses';

CREATE TABLE Addresses
(	AddressID		INT IDENTITY PRIMARY KEY,
	AddressName		VARCHAR(25) NULL,
	AddressLocation	VARCHAR(225) NOT NULL,
	CustomerID		INT NOT NULL FOREIGN KEY REFERENCES Customer(CustomerID)
);

PRINT 'Creating Supplier';

CREATE TABLE Supplier 
(	SupplierID		SMALLINT IDENTITY PRIMARY KEY, 
	BusinessName	VARCHAR(50) NOT NULL, 
	PhoneNum		VARCHAR(20) NOT NULL, 
	Website			VARCHAR(2000) NOT NULL
);

PRINT 'Creating Items';

CREATE TABLE Items
(	ItemID				INT IDENTITY PRIMARY KEY,
	ItemName			VARCHAR(50) NOT NULL,
	ItemDescription		VARCHAR(MAX) NOT NULL,
	Price				MONEY NOT NULL, 
	Cost				MONEY NOT NULL, 
	Stock				SMALLINT NOT NULL,
	PrimarySupplier		SMALLINT NOT NULL FOREIGN KEY REFERENCES Supplier(SupplierID),
	SecondarySupplier	SMALLINT NULL FOREIGN KEY REFERENCES Supplier(SupplierID)
);

PRINT 'Creating ItemCategory';

CREATE TABLE ItemCategory
(	ItemID			INT NOT NULL FOREIGN KEY REFERENCES Items(ItemID), 
	CategoryID		SMALLINT NOT NULL FOREIGN KEY REFERENCES Categories(CategoryID),
	CONSTRAINT ItmCatPK PRIMARY KEY (ItemID, CategoryID)
);

PRINT 'Creating CustomerOrder';

CREATE TABLE CustomerOrder
(	OrderID				INT IDENTITY PRIMARY KEY,
	CustomerID			INT NOT NULL FOREIGN KEY REFERENCES Customer(CustomerID),
	DT					DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	DeliveryAddress		INT NOT NULL FOREIGN KEY REFERENCES Addresses(AddressID),
	BillingAddress		INT NOT NULL FOREIGN KEY REFERENCES Addresses(AddressID)
);

PRINT 'Creating OrderedItems';

CREATE TABLE OrderedItems 
(	OrderID			INT NOT NULL FOREIGN KEY REFERENCES CustomerOrder(OrderID),
	ItemID			INT NOT NULL FOREIGN KEY REFERENCES Items(ItemID),
	Quantity		TINYINT NOT NULL DEFAULT 1, 

	CHECK(Quantity > 0),
	CONSTRAINT OrdrItmsPK PRIMARY KEY (OrderID, ItemID)
);


/*	Database Population Statements
	Following the SQL statements to create your database and its tables, you must include statements to populate the database with sufficient test data.
	You are only required to populate the database with enough data to make sure that all views and queries return meaningful results.
	
	You can start working on your views and queries and write INSERT statements as needed for testing as you go.
	The final create.sql should be able to create your database and populate it with enough data to make sure that all views and queries return meaningful results.

	Data has been provided for some of the tables.
	Adapt the INSERT statements as needed, and write your own INSERT statements for the remaining tables.
*/


/*	The following statement inserts the details of 4 suppliers into a table named "supplier".
    It specifies values for columns named "business_name", "phone" and "website".
	Supplier ID numbers are not specified since it is assumed that an auto-incrementing integer is being used.
	If required, change the table and column names to match those in your database.
*/

INSERT INTO supplier (BusinessName, PhoneNum, Website)
VALUES	('Techsupply Co.', '+61 08 9201 5475', 'http://www.techsupplyco.com'),		-- Supplier 1
		('Gadget World',   '+61 06 7544 4512', 'http://buy.gadgetworld.com.au/'),	-- Supplier 2
		('ElectroGoods',   '+86 258 765 4321', 'http://www.electrogoods.com'),		-- Supplier 3
		('Deal Express',   '+86 591 613 8356', 'http://dealexpress.com.cn/');		-- Supplier 4



/*	The following statement inserts the details of 20 items into a table named "item".
    It specifies values for columns named "item_name", "description", "price" (how much the store sells it for), "cost" (how much it costs the store to buy), "stock", "primary_supplier_id" and "secondary_supplier_id".
	Item ID numbers are not specified since it is assumed that an auto-incrementing integer is being used.
	If required, change the table and column names to match those in your database.
*/

INSERT INTO Items(ItemName, ItemDescription, Price, Cost, Stock, PrimarySupplier, SecondarySupplier) 
VALUES	('Ergonomic Wireless Mouse', 'A sleek, ergonomic mouse with a comfortable grip and precise tracking, complete with a USB receiver.', 29.99, 12.00, 100, 1, 2),						-- Item 1
		('RGB Mechanical Keyboard', 'A mechanical keyboard featuring customizable RGB backlighting and durable key switches for a premium typing experience.', 79.99, 43.00, 50, 2, 1),		-- Item 2
		('27-Inch HD Monitor', 'A stunning 27-inch Full HD monitor with vibrant colors and crisp visuals, perfect for both work and play.', 199.99, 150.00, 75, 3, 4),						-- Item 3
		('Adjustable Aluminum Laptop Stand', 'A lightweight and sturdy laptop stand that improves posture and cooling, adjustable to various angles.', 49.99, 30.00, 20, 4, NULL),			-- Item 4
		('Noise Cancelling Over-Ear Headphones', 'Wireless over-ear headphones with advanced noise cancellation technology, delivering immersive sound quality.', 149.99, 80.00, 10, 1, 3),	-- Item 5
		('Portable Charger with Fast Charging', 'A compact 10000mAh power bank with fast charging capabilities to keep your devices powered on the go.', 39.99, 20.00, 150, 2, 4),			-- Item 6
		('Portable Bluetooth Speaker', 'A small yet powerful Bluetooth speaker that delivers deep bass and clear sound, perfect for any occasion.', 59.99, 35.00, 200, 3, 2),				-- Item 7
		('Smart Fitness Tracker Smartwatch', 'A sleek smartwatch with fitness tracking, heart rate monitoring, and smart notifications to keep you connected.', 129.99, 90.00, 120, 4, 3),	-- Item 8
		('1TB USB 3.0 External Hard Drive', 'A high-speed external hard drive with 1TB of storage, ideal for backing up and transferring large files.', 79.99, 50.00, 90, 1, 4),			-- Item 9
		('1080p HD Webcam with Microphone', 'A high-definition webcam with a built-in microphone, perfect for video calls and streaming.', 49.99, 25.00, 80, 2, NULL),						-- Item 10
		('6-in-1 USB-C Hub with HDMI', 'A versatile USB-C hub with multiple ports, including HDMI and Ethernet, to expand your laptop�s connectivity.', 69.99, 40.00, 60, 3, NULL),			-- Item 11
		('High Precision Gaming Mouse', 'A high-performance gaming mouse with adjustable DPI settings and RGB lighting for an enhanced gaming experience.', 59.99, 35.00, 30, 4, NULL),		-- Item 12
		('Adjustable Tablet Stand', 'A durable tablet stand that can be adjusted to various viewing angles, making it perfect for desk use.', 29.99, 15.00, 40, 1, 3),						-- Item 13
		('Fast Wireless Charging Pad', 'A sleek and fast wireless charger that quickly powers up your Qi-compatible devices.', 39.99, 25.00, 70, 2, 3),										-- Item 14
		('WiFi-Enabled Smart LED Light Bulb', 'A smart LED light bulb that can be controlled via WiFi, offering a range of colors and brightness levels.', 19.99, 14.00, 110, 3, 1),		-- Item 15
		('Noise Isolating In-Ear Earbuds', 'Compact in-ear earbuds with excellent noise isolation and superior sound quality.', 29.99, 15.00, 55, 4, 2),									-- Item 16
		('Water-Resistant Laptop Backpack', 'A stylish and water-resistant laptop backpack with multiple compartments to keep your belongings organized.', 69.99, 45.00, 65, 1, 4),			-- Item 17
		('Compact Wireless Keyboard with Touchpad', 'A slim and portable wireless keyboard with an integrated touchpad, perfect for on-the-go use.', 49.99, 15.00, 85, 2, NULL),			-- Item 18
		('WiFi-Enabled Smart Plug', 'A smart plug that allows you to control your appliances remotely via a smartphone app or voice commands.', 24.99, 15.00, 95, 3, NULL),					-- Item 19
		('Wireless Bluetooth Headset with Mic', 'A comfortable wireless headset with a built-in microphone, offering clear audio for calls and music.', 79.99, 30.00, 25, 4, NULL);			-- Item 20



/*	The following statement inserts the details of 6 categories into a table named "category".
    It specifies values for a column named "category_name".
	Category ID numbers are not specified since it is assumed that an auto-incrementing integer is being used.
	If required, change the table and column names to match those in your database.
*/

INSERT INTO Categories(CategoryName) 
VALUES	('Computers & Accessories'),	-- Category 1
		('Mobile & Tablets'),			-- Category 2
		('Audio & Headphones'),			-- Category 3
		('Home & Office'),				-- Category 4
		('Gaming'),						-- Category 5
		('Optical Media');				-- Category 6 (empty category)


		
/*	The following statement inserts data into a table named "category_item" to place the items into the categories as indicated above.
    It specifies values for columns named "item_id" and "category_id".
	If required, change the table and column names to match those in your database.
*/

INSERT INTO ItemCategory(ItemID, CategoryID)
VALUES	(1, 1),						-- Ergonomic Wireless Mouse - Computers & Accessories
		(2, 1),						-- RGB Mechanical Keyboard - Computers & Accessories
		(3, 1),						-- 27-Inch HD Monitor - Computers & Accessories
		(4, 1),						-- Adjustable Aluminum Laptop Stand - Computers & Accessories
		(5, 3), (5, 4),				-- Noise Cancelling Over-Ear Headphones - Audio & Headphones, Home & Office
		(6, 2), (6, 4),				-- Portable Charger with Fast Charging - Mobile & Tablets, Home & Office
		(7, 3), (7, 4),				-- Portable Bluetooth Speaker - Audio & Headphones, Home & Office
		(8, 2),						-- Smart Fitness Tracker Smartwatch - Mobile & Tablets
		(9, 1),						-- 1TB USB 3.0 External Hard Drive - Computers & Accessories
		(10, 1),					-- 1080p HD Webcam with Microphone - Computers & Accessories
		(11, 1),					-- 6-in-1 USB-C Hub with HDMI - Computers & Accessories
		(12, 1), (12, 5),			-- High Precision Gaming Mouse - Computers & Accessories, Gaming
		(13, 1), (13, 2),			-- Adjustable Tablet Stand - Computers & Accessories, Mobile & Tablets
		(14, 2),					-- Fast Wireless Charging Pad - Mobile & Tablets
		(15, 4),					-- WiFi-Enabled Smart LED Light Bulb - Home & Office
		(16, 3), (16, 2),			-- Noise Isolating In-Ear Earbuds - Audio & Headphones, Mobile & Tablets
		(17, 4), (17, 2),			-- Water-Resistant Laptop Backpack - Home & Office, Mobile & Tablets
		(18, 1),					-- Compact Wireless Keyboard with Touchpad - Computers & Accessories
		(19, 4),					-- WiFi-Enabled Smart Plug - Home & Office
		(20, 3), (20, 2), (20, 5);	-- Wireless Bluetooth Headset with Mic - Audio & Headphones, Mobile & Tablets, Gaming



-- Write your INSERT statements for the remaining tables here
INSERT INTO Customer(FirstName, LastName, Email, PasswordHash, Referrer)
VALUES	('a', 'a', 'a@a', 1111, 2),
		('b', 'b', 'b@b', 2222, 1), 
		('c', 'c', 'c@c', 3333, 2),
		('d', 'd', 'd@d', 4444, 1);

INSERT INTO CustomerInterest(CategoryID, CustomerID)
VALUES	(1, 1), 
		(2, 2),
		(3, 2), 
		(4, 1), 
		(2, 1);

INSERT INTO Addresses(AddressName, AddressLocation, CustomerID)
VALUES	('home', '12 home st', 1), 
		('home', '12 home st', 2),
		('home', '12 home st', 3), 
		('home', '12 home st', 4)

INSERT INTO CustomerOrder(CustomerID, DeliveryAddress, BillingAddress)
VALUES	(1, 1, 1),
		(2, 2, 2),
		(3, 3, 3),
		(4, 4, 4)

INSERT INTO OrderedItems(OrderID, ItemID, Quantity)
VALUES	(1, 1, 5),
		(1, 2, 5),
		(2, 1, 5),  
		(2, 7, 5),
		(3, 1, 5), 
		(3, 10, 5),
		(4, 9, 6), 
		(4, 4, 5)

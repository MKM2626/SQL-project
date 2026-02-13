

USE CompanyDB;
GO

/*	Order View 
	Create a view that selects the following details of all orders (use column aliases as appropriate):
	 � All of the columns from the order table
	 � The customer�s first and last name concatenated into a full name (e.g. �John Smith�)
	 � The billing address and the delivery address
*/

SELECT	CustomerOrder.CustomerID, 
		CONCAT(FirstName, LastName) AS FullName, 
		OrderID, DT, DeliveryAddress, 
		BillingAddress

FROM CustomerOrder INNER JOIN Customer ON CustomerOrder.CustomerID = Customer.CustomerID;



GO
/*	Item View 
	Create a view that selects the following details of all items (use column aliases as appropriate):
	 � All of the columns from the item table
	 � The �profit� made from selling the item (item price minus item cost)
	 � Details of the item�s primary supplier concatenated into �Name (phone, URL)� format, e.g. �Deal Express (+86 591 613 8356, http://dealexpress.com.cn/)�
	 � Details of the item�s secondary supplier in the same format, or �N/A� if the item does not have a secondary supplier
*/

SELECT	ItemID, 
		ItemName, 
		ItemDescription, 
		Price, 
		Cost, 
		(Price - Cost) AS Profit, 
		Stock, 
		CONCAT(PS.BusinessName, ' (', PS.PhoneNum, ', ', PS.Website, ')') AS Primary_Supplier_Details,
		CASE 
			WHEN (SP.BusinessName IS NULL OR SP.BusinessName = '') 
			  AND (SP.PhoneNum IS NULL OR SP.PhoneNum = '') 
			  AND (SP.Website IS NULL OR SP.Website = '') 
			THEN 'N/A'
			ELSE CONCAT(SP.BusinessName, ' (', SP.PhoneNum, ', ', SP.Website, ')')
		END AS Secondary_Supplier_Details

FROM Items 
	INNER JOIN Supplier AS PS ON PS.SupplierID = PrimarySupplier
	LEFT JOIN Supplier AS SP ON SP.SupplierID = SecondarySupplier;

GO
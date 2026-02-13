USE CompanyDB;

/*	Query 1 � Item Search 
	Write a query that selects the item ID, item name and profit (item price minus item cost) of any items 
	that have a profit of at least $20 and include the words �portable� or �compact� in the item name.  
	Order the results by profit, in descending order.
*/

SELECT	ItemID, 
		ItemName,
		(Price - Cost) AS Profit

FROM Items
WHERE (Price - Cost) > 0
	AND ItemName LIKE '%portable%' OR ItemName LIKE '%compact%'

ORDER BY Profit DESC;




/*	Query 2 � Unpopular Items 
	Write a query that selects the item ID, item name, stock and primary supplier details concatenated into �name (phone, website)� format 
	of any items that have never been purchased, i.e. items that do not appear in the ordered item table.  
	Order the results by the stock in descending order.
*/

SELECT	Items.ItemID,
		ItemName, 
		Stock,
		CONCAT(ItemName, ' (', PhoneNum, ', ', Website, ')') AS Primary_Supplier_Details

FROM Items 
	LEFT JOIN OrderedItems ON Items.ItemID = OrderedItems.ItemID
	INNER JOIN Supplier ON Items.PrimarySupplier = Supplier.SupplierID

WHERE OrderedItems.ItemID IS NULL
ORDER BY Items.Stock DESC;





/*	Query 3 � Category Interest Summary 
	Write a query that concatenates information about categories and customer interests into a single column with an alias of �interest_level�, as pictured in the brief.  
	Ensure that category names are in uppercase, and that categories with nobody interested in them are included and correctly counted.  
	Order the results by the number of interested customers in descending order, followed by the category name in ascending order.
*/

SELECT CONCAT(COUNT(CustomerInterest.CustomerID), ' customer(s) interested in the ', Categories.CategoryName, ' category.') AS Interest_level
FROM CustomerInterest
	INNER JOIN Categories ON CustomerInterest.CategoryID = Categories.CategoryID

GROUP BY Categories.CategoryName

ORDER BY COUNT(CustomerInterest.CustomerID) DESC, Categories.CategoryName ASC;




/*	Query 4 � Order Timeline 
	Write a query that selects the number of orders, grouped per year and month.
	Each row of the results should include the year, the name of the month and the number of orders placed in that month of that year.
	Order the results chronologically by year then month, and ensure that you have orders across different years and months in your sample data.
*/

SELECT 
    DATEPART(YEAR, DT) AS Order_Year,
    DATENAME(MONTH, DT) AS Order_Month,
    COUNT(OrderID) AS Number_of_Orders
FROM 
    CustomerOrder
GROUP BY 
    DATEPART(YEAR, DT),
	DATENAME(MONTH, DT)
ORDER BY 
    Order_Year ASC, 
    Order_Month ASC;

	


/*	Query 5 � Top Referrers 
	Write a query that selects the customer ID and full name of the top three customers who have referred the most other customers to the store, 
	i.e. the customers whose customer ID appears the most in the referrer column.  Include the number of customers that they have referred in the results.
*/

SELECT 
    Referrer.CustomerID,
    CONCAT(Referrer.FirstName, ' ', Referrer.LastName) AS FullName,
    COUNT(Customer.CustomerID) AS ReferralCount
FROM 
    Customer AS Referrer LEFT JOIN Customer AS Customer ON Referrer.CustomerID = Customer.Referrer
GROUP BY 
    Referrer.CustomerID, Referrer.FirstName, Referrer.LastName
ORDER BY 
    ReferralCount DESC;



/*	Query 6 � Items Per Customer 
	Write a query that selects the customer ID, customer�s full name and the total number of items they have ordered across all of their orders, 
	taking the quantity of ordered items into account.  Customers who have never placed an order should appear in the results with 0 as their total.  
	Order the results by the total in descending order.
*/

SELECT	Customer.CustomerID, 
		CONCAT(FirstName, ' ', LastName), 
		COALESCE(SUM(Quantity), 0) AS Total_Items_Ordered

FROM Customer
	LEFT JOIN CustomerOrder ON Customer.CustomerID = CustomerOrder.CustomerID
	LEFT JOIN OrderedItems ON CustomerOrder.OrderID = OrderedItems.OrderID

GROUP BY Customer.CustomerID, Customer.FirstName, Customer.LastName

ORDER BY Total_Items_Ordered DESC;


/*	Query 7 � Category Statistics 
	Write a query that selects the following information about all categories (even those with no items):
	 � The category ID and category name
	 � The number of items in the category
	 � The cost (not the price) of the cheapest and most expensive items in the category
	 � The average profit (price minus cost) of all items in the category, rounded to 2 decimal places
	 � The number of customers interested in the category
*/

SELECT	Categories.CategoryID, 
		Categories.CategoryName, 
		COUNT(Items.ItemID) AS Number_Of_Items,
		MIN(Cost) AS Cheapest_Item_Cost,
		MAX(Cost) AS Most_Expensive_Item_Cost,
		ROUND(AVG(Price - Cost), 2) AS Average_Profit,
		COUNT(DISTINCT CustomerInterest.CustomerID) AS Number_Of_Customer_Interested

FROM Categories
	LEFT JOIN ItemCategory ON Categories.CategoryID = ItemCategory.CategoryID
	LEFT JOIN Items ON Items.ItemID = ItemCategory.ItemID
	LEFT JOIN CustomerInterest ON CustomerInterest.CategoryID = Categories.CategoryID

GROUP BY Categories.CategoryID, Categories.CategoryName;

/*	Query 8 � Customer Spending Summary
	Write a query that selects the ID and full name of all customers, as well as the number of orders they have placed and the total amount they have spent 
	(i.e. the sum of the price of each item in each of their orders, taking quantity into account), rounded to the nearest dollar.  
	Customers who have never placed an order should appear in the results with 0 in number of orders and total amount spent.  
	Order the results by the total amount spent in descending order.
*/

SELECT	Customer.CustomerID,
		CONCAT(FirstName, ' ', LastName) AS Full_Name,
		COUNT(CustomerOrder.OrderID)AS Number_Of_Orders,
		ROUND(SUM(OrderedItems.Quantity * Items.Price), 0) AS Total_Amount_Spent

FROM Customer
	LEFT JOIN CustomerOrder ON Customer.CustomerID = CustomerOrder.CustomerID
	LEFT JOIN OrderedItems ON CustomerOrder.OrderID = OrderedItems.OrderID
	LEFT JOIN Items ON OrderedItems.ItemID = Items.ItemID

GROUP BY Customer.CustomerID, Customer.FirstName, Customer.LastName

ORDER BY Total_Amount_Spent DESC;




/*	Query 9 � Bulky Orders 
	Write a query that selects the order ID, delivery address, order date (not including the time) and number of items of any orders containing more than the average number of items per order.    
	Remember to take the quantity of ordered items into account.  Part of this query will involve determining the average number of items per order.  
	Order the results by the number of items in the order in descending order.
*/

SELECT	CustomerOrder.OrderID,
		DeliveryAddress,
		DT,
		SUM(Quantity) AS Number_Of_Items
		
FROM CustomerOrder 
	INNER JOIN OrderedItems ON CustomerOrder.OrderID = OrderedItems.OrderID

GROUP BY CustomerOrder.OrderID, CustomerOrder.DeliveryAddress, CustomerOrder.DT

HAVING SUM(Quantity) > (
	SELECT AVG(Number_Of_Items) AS average 
	FROM (SELECT OrderID,
			SUM(Quantity) AS Number_Of_Items
			FROM OrderedItems
			GROUP BY OrderID) AS Average_Order_Quantity)

ORDER BY Number_Of_Items DESC;




USE ECommerce_AE_DB;
GO

-- 1. Total revenue and number of orders per sales channel (excluding cancelled orders)
SELECT 
	Sales_Channel,
	SUM(Total_Amount) AS Total_Amount,
	COUNT(*) AS No_of_Orders
FROM Orders
WHERE Order_Status <> 'Cancelled'
GROUP BY Sales_Channel
ORDER BY Total_Amount DESC;


-- 2. Total customers and revenue by city (completed or paid orders only)
SELECT
	c.City,
	COUNT(DISTINCT Full_Name) AS Total_Customers,
	SUM(o.Total_Amount) AS Total_Revenue
FROM Customers c 
INNER JOIN Orders o ON c.Customer_ID = o.Customer_ID 
INNER JOIN Payments p ON o.Order_ID = p.Order_ID
WHERE p.Payment_Status = 'Completed' OR p.Payment_Status = 'Paid'
GROUP BY c.City
ORDER BY Total_Revenue DESC;


-- 3. Top 5 best-selling products by quantity, with net revenue, cost, and profit
SELECT TOP 5
	p.Product_Name,
	SUM(oi.Quantity) AS Total_Qty,
	SUM((oi.Quantity * oi.Unit_Price) - oi.Discount_Amount) AS Total_Revenue_AfterDisc,
	SUM(p.Cost_Price * oi.Quantity) AS Total_Costs,
	(SUM((oi.Quantity * oi.Unit_Price) - oi.Discount_Amount) - SUM(p.Cost_Price * oi.Quantity)) AS Net_Profit
FROM Products p 
INNER JOIN Order_Items oi ON p.Product_ID = oi.Product_ID 
INNER JOIN Orders o ON oi.Order_ID = o.Order_ID
WHERE o.Order_Status <> 'Cancelled'
GROUP BY p.Product_Name
ORDER BY Total_Qty DESC;


-- 4. Payment methods summary: transaction count, total paid, and failed/refunded rate (%)
SELECT 
	Payment_Method,
	COUNT(*) AS Count_Trans,
	SUM(Amount_Paid) AS Total_Paid,
	SUM(CASE WHEN Payment_Status IN ('Failed', 'Refunded') THEN 1 ELSE 0 END) AS Failed_Or_Refunded_Count,
    CAST(
        SUM(CASE WHEN Payment_Status IN ('Failed', 'Refunded') THEN 1 ELSE 0 END) * 100.0 / COUNT(*) 
        AS DECIMAL(5,2)
    ) AS Fail_Refund_Pct
FROM Payments
GROUP BY Payment_Method
ORDER BY Total_Paid DESC;


-- 5. Repeat customers with more than 3 non-cancelled orders
SELECT 
	c.Customer_ID,
	c.Full_Name,
	c.Email,
	COUNT(o.Order_ID) AS Total_Orders,
	SUM(o.Total_Amount) AS Total_Revenue,
	MAX(o.Order_Date) AS Latest_Order
FROM Customers c 
INNER JOIN Orders o ON c.Customer_ID = o.Customer_ID
WHERE o.Order_Status <> 'Cancelled'
GROUP BY c.Full_Name, c.Email, c.Customer_ID
HAVING COUNT(o.Order_ID) > 3;


-- 6. VIP customers with total spending above 10,000
WITH VIP_CUSTOMER AS (
    SELECT 
        c.Customer_ID,
        Full_Name,
        SUM(o.Total_Amount) AS Total_Revenue
    FROM Customers c 
    INNER JOIN Orders o ON c.Customer_ID = o.Customer_ID
    WHERE o.Order_Status <> 'Cancelled'
    GROUP BY c.Customer_ID, Full_Name
) 
SELECT * FROM VIP_CUSTOMER
WHERE Total_Revenue > 10000
ORDER BY Total_Revenue DESC;


-- 7. Top products with net revenue above 5,000
WITH PRODUCTS_REV AS (
    SELECT 
        p.Product_Name,
        p.Category,
        SUM((oi.Quantity * oi.Unit_Price) - oi.Discount_Amount) AS Net_Revenue
    FROM Products p 
    INNER JOIN Order_Items oi ON p.Product_ID = oi.Product_ID 
    INNER JOIN Orders o ON oi.Order_ID = o.Order_ID 
    WHERE o.Order_Status <> 'Cancelled'
    GROUP BY p.Product_Name, p.Category
)
SELECT * FROM PRODUCTS_REV
WHERE Net_Revenue > 5000
ORDER BY Net_Revenue DESC;


-- 8. Cities performing above the overall average city revenue
WITH CitySales AS (
    SELECT 
        c.City,
        SUM(o.Total_Amount) AS Total_Revenue,
        AVG(o.Total_Amount) AS Avg_Order_Value
    FROM Customers c
    INNER JOIN Orders o ON c.Customer_ID = o.Customer_ID
    WHERE o.Order_Status <> 'Cancelled'
    GROUP BY c.City
)
SELECT 
    City,
    Total_Revenue,
    Avg_Order_Value,
    (SELECT AVG(Total_Revenue) FROM CitySales) AS Overall_City_Avg
FROM CitySales
WHERE Total_Revenue > (SELECT AVG(Total_Revenue) FROM CitySales)
ORDER BY Total_Revenue DESC;

-- Sales fact view (order-item level) for revenue, cost, and quantity analysis
CREATE VIEW vw_Fact_Sales AS 
SELECT 
    oi.Order_item_ID,
    o.Order_ID,
    o.Order_Date,
    o.Order_Status,
    o.Customer_ID,
    oi.Product_ID,
    oi.Quantity,
    oi.Unit_Price,
	oi.Discount_Amount,
    pct.Cost_Price
FROM Orders o 
INNER JOIN Order_Items oi ON o.Order_ID = oi.Order_ID 
INNER JOIN Products pct ON oi.Product_ID = pct.Product_ID;
GO

-- Payments fact view (order level) for payment methods and paid amounts
CREATE VIEW vw_Fact_Payments AS 
SELECT 
    p.Payment_ID,
    p.Payment_Date,
    p.Payment_Method,
    p.Payment_Status,
    p.Amount_Paid,
    o.Order_ID,
    o.Order_Status,
    o.Customer_ID
FROM Payments p 
INNER JOIN Orders o ON p.Order_ID = o.Order_ID;
GO

-- Customers dimension view (name, city, and gender)
CREATE VIEW vw_Dim_Customers AS 
SELECT 
	Customer_ID,
	Full_Name,
	City,
	Gender
FROM Customers;
GO

-- Products dimension view (product name and category)
CREATE VIEW vw_Dim_Products AS 
SELECT 
	Product_ID,
	Product_Name,
	Category
FROM Products;
GO


-- Add Sales_Channel to the sales fact view for channel slicing and filtering
ALTER VIEW dbo.vw_Fact_Sales AS
SELECT
    oi.Order_item_ID,
    oi.Order_ID,
    o.Order_Date,
    o.Order_Status,
    o.Sales_Channel,
    o.Customer_ID,
    oi.Product_ID,
    oi.Quantity,
    oi.Unit_Price,
    pct.Cost_Price,
    oi.Discount_Amount
FROM Order_Items oi
INNER JOIN Orders o ON oi.Order_ID = o.Order_ID
INNER JOIN Products pct ON oi.Product_ID = pct.Product_ID;
GO

-- Add Sub_Category to the products dimension view for sub-category profit vs. cost analysis
ALTER VIEW dbo.vw_Dim_Products AS
SELECT
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
FROM Products;
GO
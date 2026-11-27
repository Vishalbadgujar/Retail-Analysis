-- 1. Add a temporary unique row ID
ALTER TABLE `sales_transaction-1714027462` 
ADD COLUMN temp_id INT AUTO_INCREMENT PRIMARY KEY;

-- 2. Delete duplicate TransactionID rows (keeping the first occurrence)
DELETE t1 
FROM `sales_transaction-1714027462` t1
INNER JOIN `sales_transaction-1714027462` t2 
  ON t1.`ï»¿TransactionID` = t2.`ï»¿TransactionID`
 AND t1.temp_id > t2.temp_id;

-- 3. Remove the temporary column
ALTER TABLE `sales_transaction-1714027462` 
DROP COLUMN temp_id;

-- 2. Fix the decimal error on ProductID 51 by matching with product_inventory
UPDATE sales_transaction st
SET Price = pi.Price
FROM product_inventory pi
WHERE st.ProductID = pi.ProductID
  AND st.Price <> pi.Price;
  
-- 3. Remove the temporary column
ALTER TABLE `sales_transaction-1714027462` 
DROP COLUMN temp_id;

ALTER TABLE `sales_transaction-1714027462` 
CHANGE `ï»¿TransactionID` TransactionID INT;

ALTER TABLE `product_inventory-1-1714027438`
CHANGE `ï»¿ProductID` ProductID INT;


SELECT 
    pi.ProductID,
    pi.ProductName,
    pi.Category,
    pi.StockLevel,
    COALESCE(SUM(st.QuantityPurchased), 0) AS TotalUnitsSold,
    COALESCE(SUM(st.QuantityPurchased * st.Price), 0) AS TotalRevenue
FROM `product_inventory-1-1714027438` pi
LEFT JOIN `sales_transaction-1714027462` st 
    ON pi.ProductID = st.ProductID
GROUP BY pi.ProductID, pi.ProductName, pi.Category, pi.StockLevel
ORDER BY TotalUnitsSold DESC;

ALTER TABLE `customer_profiles-1-1714027410`
CHANGE `ï»¿CustomerID` CustomerID INT;


WITH CustomerTotals AS (
    SELECT 
        cp.CustomerID,
        COALESCE(SUM(st.QuantityPurchased), 0) AS TotalQuantity
      FROM `customer_profiles-1-1714027410` cp
    LEFT JOIN `sales_transaction-1714027462` st 
        ON cp.CustomerID = st.CustomerID
    GROUP BY cp.CustomerID
)
SELECT 
    CASE 
        WHEN TotalQuantity = 0 THEN 'No Orders'
        WHEN TotalQuantity BETWEEN 1 AND 10 THEN 'Low'
        WHEN TotalQuantity BETWEEN 11 AND 30 THEN 'Mid'
        WHEN TotalQuantity > 30 THEN 'High Value'
    END AS CustomerSegment,
    COUNT(CustomerID) AS CustomerCount
FROM CustomerTotals
GROUP BY CustomerSegment
ORDER BY CustomerCount DESC;

RENAME TABLE 
    `customer_profiles-1-1714027410` TO customer_profiles,
    `product_inventory-1-1714027438` TO product_inventory,
    `sales_transaction-1714027462` TO sales_transaction;
    
 SELECT 
    cp.Location,
    COUNT(DISTINCT st.TransactionID) AS TotalOrders,
    SUM(st.QuantityPurchased) AS TotalItemsPurchased,
    ROUND(SUM(st.QuantityPurchased * st.Price), 2) AS TotalSpend
FROM customer_profiles cp
LEFT JOIN sales_transaction st 
    ON cp.CustomerID = st.CustomerID
GROUP BY cp.Location
ORDER BY TotalOrders DESC;


select * from `sales_transaction` 


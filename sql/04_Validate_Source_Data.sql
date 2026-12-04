-- Wolf Analytics
-- Vendor Performance and Procurement Analytics
-- 04_Validate_Source_Data.sql

USE WolfAnalytics_Procurement;
GO

-- Check for duplicate purchase order IDs

SELECT order_id, COUNT(*) AS duplicate_count
FROM dbo.purchase_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Check for duplicate vendor IDs

SELECT vendor_id, COUNT(*) AS duplicate_count
FROM dbo.vendors
GROUP BY vendor_id
HAVING COUNT(*) > 1;

-- Check for orders without a valid vendor

SELECT p.order_id, p.vendor_id
FROM dbo.purchase_orders AS p
LEFT JOIN dbo.vendors AS v
    ON p.vendor_id = v.vendor_id
WHERE v.vendor_id IS NULL;

-- Check for invalid order quantities

SELECT *
FROM dbo.purchase_orders
WHERE units_ordered <= 0
   OR units_received < 0
   OR units_received > units_ordered;

-- Check for invalid chronological dates

SELECT *
FROM dbo.purchase_orders
WHERE promised_date < order_date
   OR delivered_date < order_date;

-- Check for delivery status inconsistencies

SELECT *
FROM dbo.purchase_orders
WHERE (status = 'Delivered' AND delivered_date IS NULL)
   OR (status <> 'Delivered' AND delivered_date IS NOT NULL);
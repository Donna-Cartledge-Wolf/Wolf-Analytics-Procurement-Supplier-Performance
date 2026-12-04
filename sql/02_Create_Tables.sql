-- Wolf Analytics
-- Vendor Performance and Procurement Analytics
-- 02_Create_Tables.sql

USE WolfAnalytics_Procurement;
GO

-- Create vendor master table

CREATE TABLE dbo.vendors (
    vendor_id INT PRIMARY KEY,
    vendor_name NVARCHAR(100) NOT NULL,
    category NVARCHAR(50) NOT NULL,
    on_time_target DECIMAL(5,4) NOT NULL,

    CHECK (on_time_target BETWEEN 0 AND 1)
);
GO

-- Create purchase order transaction table

CREATE TABLE dbo.purchase_orders (
    order_id INT PRIMARY KEY,
    vendor_id INT NOT NULL,
    order_date DATE NOT NULL,
    promised_date DATE NOT NULL,
    delivered_date DATE NULL,
    units_ordered INT NOT NULL,
    units_received INT NOT NULL,
    unit_cost_cents INT NOT NULL,
    status NVARCHAR(20) NOT NULL,
    issue_reason NVARCHAR(100) NULL,

    FOREIGN KEY (vendor_id)
        REFERENCES dbo.vendors(vendor_id),

    CHECK (units_ordered > 0),
    CHECK (units_received >= 0),
    CHECK (units_received <= units_ordered),
    CHECK (unit_cost_cents >= 0),
    CHECK (promised_date >= order_date),
    CHECK (delivered_date >= order_date),
    CHECK (status IN ('Delivered', 'Open', 'Cancelled'))
);
GO
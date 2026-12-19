-- MySQL 8.0.16+; create a NEW demo database before running the scripts.
CREATE DATABASE logistics_portfolio_demo;
USE logistics_portfolio_demo;
-- Run in a new SQLite database. Raw fact tables intentionally permit duplicate IDs
-- and invalid foreign keys so the data-quality views can expose them.
CREATE TABLE routes (
    Route_ID VARCHAR(20) PRIMARY KEY,
    Source_City VARCHAR(50) NOT NULL, Source_Country VARCHAR(50) NOT NULL,
    Destination_City VARCHAR(50) NOT NULL, Destination_Country VARCHAR(50) NOT NULL,
    Distance_KM INT NOT NULL CHECK (Distance_KM > 0),
    Avg_Transit_Time_Hours DECIMAL(10,2) NOT NULL CHECK (Avg_Transit_Time_Hours > 0)
);
CREATE TABLE warehouses (
    Warehouse_ID VARCHAR(20) PRIMARY KEY, City VARCHAR(50) NOT NULL,
    Country VARCHAR(50) NOT NULL, Capacity_per_day INT NOT NULL CHECK (Capacity_per_day > 0)
);
CREATE TABLE delivery_agents (
    Agent_ID VARCHAR(20) PRIMARY KEY, Zone VARCHAR(50) NOT NULL, Zone_Country VARCHAR(50) NOT NULL,
    Experience_Years INT NOT NULL CHECK (Experience_Years >= 0),
    Avg_Rating DECIMAL(3,2) NOT NULL CHECK (Avg_Rating BETWEEN 1 AND 5)
);
CREATE TABLE calendar_days (Day DATE PRIMARY KEY);
CREATE TABLE raw_orders (
    Ingest_ID INT PRIMARY KEY, Order_ID VARCHAR(20) NOT NULL, Customer_ID VARCHAR(20) NOT NULL,
    Order_Date DATETIME NOT NULL, Route_ID VARCHAR(20) NOT NULL, Warehouse_ID VARCHAR(20) NOT NULL,
    Order_Amount DECIMAL(10,2) NOT NULL, Delivery_Type VARCHAR(20) NOT NULL, Payment_Mode VARCHAR(20) NOT NULL
);
CREATE TABLE raw_shipments (
    Ingest_ID INT PRIMARY KEY, Shipment_ID VARCHAR(20) NOT NULL, Order_ID VARCHAR(20) NOT NULL,
    Agent_ID VARCHAR(20) NOT NULL, Route_ID VARCHAR(20) NOT NULL, Warehouse_ID VARCHAR(20) NOT NULL,
    Pickup_Date DATETIME NOT NULL, Delivery_Date DATETIME,
    Delivery_Status VARCHAR(30) NOT NULL, Delay_Hours DECIMAL(10,2),
    Delay_Reason VARCHAR(50)
);

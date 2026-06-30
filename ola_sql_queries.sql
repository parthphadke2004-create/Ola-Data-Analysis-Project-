
DROP TABLE IF EXISTS bookings;

-- 1. Retrieve all successful bookings
SELECT * 
FROM bookings
WHERE Booking_Status = 'Success';

-- Alternative: Count of successful bookings
SELECT COUNT(*) AS Total_Successful_Bookings
FROM bookings
WHERE Booking_Status = 'Success';


-- 2. Find the average ride distance for each vehicle type
SELECT 
    Vehicle_Type,
    ROUND(AVG(Ride_Distance), 2) AS Average_Ride_Distance,
    COUNT(*) AS Total_Rides
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY Vehicle_Type
ORDER BY Average_Ride_Distance DESC;


-- 3. Get the total number of canceled rides by customers
SELECT COUNT(*) AS Total_Canceled_By_Customers
FROM bookings
WHERE Booking_Status = 'Canceled by Customer';

-- With breakdown by cancellation reason
SELECT 
    Canceled_Rides_by_Customer AS Cancellation_Reason,
    COUNT(*) AS Total_Cancellations
FROM bookings
WHERE Booking_Status = 'Canceled by Customer'
GROUP BY Canceled_Rides_by_Customer
ORDER BY Total_Cancellations DESC;


-- 4. List the top 5 customers who booked the highest number of rides
SELECT 
    Customer_ID,
    COUNT(*) AS Total_Rides,
    SUM(CASE WHEN Booking_Status = 'Success' THEN 1 ELSE 0 END) AS Successful_Rides,
    ROUND(AVG(CASE WHEN Booking_Status = 'Success' THEN Booking_Value END), 2) AS Avg_Booking_Value
FROM bookings
GROUP BY Customer_ID
ORDER BY Total_Rides DESC
LIMIT 5;


-- 5. Get the number of rides canceled by drivers due to personal and car-related issues
SELECT COUNT(*) AS Rides_Canceled_By_Drivers_Personal_Car_Issues
FROM bookings
WHERE Booking_Status = 'Canceled by Driver'
AND Canceled_Rides_by_Driver = 'Personal & Car related issue';

-- Breakdown of all driver cancellation reasons
SELECT 
    Canceled_Rides_by_Driver AS Cancellation_Reason,
    COUNT(*) AS Total_Cancellations
FROM bookings
WHERE Booking_Status = 'Canceled by Driver'
GROUP BY Canceled_Rides_by_Driver
ORDER BY Total_Cancellations DESC;


-- 6. Find the maximum and minimum driver ratings for Prime Sedan bookings
SELECT 
    Vehicle_Type,
    MAX(Driver_Ratings) AS Maximum_Driver_Rating,
    MIN(Driver_Ratings) AS Minimum_Driver_Rating,
    ROUND(AVG(Driver_Ratings), 2) AS Average_Driver_Rating,
    COUNT(*) AS Total_Bookings
FROM bookings
WHERE Vehicle_Type = 'Prime Sedan'
AND Booking_Status = 'Success'
AND Driver_Ratings IS NOT NULL;


-- 7. Retrieve all rides where payment was made using UPI
SELECT *
FROM bookings
WHERE Payment_Method = 'UPI';

-- Count and total value of UPI payments
SELECT 
    Payment_Method,
    COUNT(*) AS Total_UPI_Rides,
    ROUND(SUM(Booking_Value), 2) AS Total_UPI_Revenue,
    ROUND(AVG(Booking_Value), 2) AS Average_UPI_Booking_Value
FROM bookings
WHERE Payment_Method = 'UPI'
GROUP BY Payment_Method;


-- 8. Find the average customer rating per vehicle type
SELECT 
    Vehicle_Type,
    ROUND(AVG(Customer_Rating), 2) AS Average_Customer_Rating,
    COUNT(*) AS Total_Rides,
    MAX(Customer_Rating) AS Max_Rating,
    MIN(Customer_Rating) AS Min_Rating
FROM bookings
WHERE Booking_Status = 'Success'
AND Customer_Rating IS NOT NULL
GROUP BY Vehicle_Type
ORDER BY Average_Customer_Rating DESC;


-- 9. Calculate the total booking value of rides completed successfully
SELECT 
    ROUND(SUM(Booking_Value), 2) AS Total_Booking_Value,
    COUNT(*) AS Total_Successful_Rides,
    ROUND(AVG(Booking_Value), 2) AS Average_Booking_Value
FROM bookings
WHERE Booking_Status = 'Success';

-- Breakdown by vehicle type
SELECT 
    Vehicle_Type,
    ROUND(SUM(Booking_Value), 2) AS Total_Revenue,
    COUNT(*) AS Total_Rides,
    ROUND(AVG(Booking_Value), 2) AS Average_Booking_Value
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY Vehicle_Type
ORDER BY Total_Revenue DESC;


-- 10. List all incomplete rides along with the reason
SELECT 
    Booking_ID,
    Customer_ID,
    Vehicle_Type,
    Pickup_Location,
    Drop_Location,
    Incomplete_Rides,
    Incomplete_Rides_Reason,
    Booking_Status,
    Date
FROM bookings
WHERE Incomplete_Rides = 'Yes' 
OR Incomplete_Rides_Reason IS NOT NULL
ORDER BY Date DESC;

-- Summary of incomplete rides by reason
SELECT 
    Incomplete_Rides_Reason,
    COUNT(*) AS Total_Incomplete_Rides
FROM bookings
WHERE Incomplete_Rides_Reason IS NOT NULL
GROUP BY Incomplete_Rides_Reason
ORDER BY Total_Incomplete_Rides DESC;


-- =====================================================
-- ADDITIONAL ANALYTICAL QUERIES
-- =====================================================

-- Booking Status Breakdown (for Power BI Dashboard)
SELECT 
    Booking_Status,
    COUNT(*) AS Total_Bookings,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM bookings), 2) AS Percentage
FROM bookings
GROUP BY Booking_Status
ORDER BY Total_Bookings DESC;


-- Ride Volume Over Time (Daily)
SELECT 
    DATE(Date) AS Booking_Date,
    COUNT(*) AS Total_Rides,
    SUM(CASE WHEN Booking_Status = 'Success' THEN 1 ELSE 0 END) AS Successful_Rides,
    SUM(CASE WHEN Booking_Status LIKE 'Canceled%' THEN 1 ELSE 0 END) AS Canceled_Rides
FROM bookings
GROUP BY DATE(Date)
ORDER BY Booking_Date;


-- Top 5 Vehicle Types by Revenue
SELECT 
    Vehicle_Type,
    COUNT(*) AS Total_Bookings,
    ROUND(SUM(Booking_Value), 2) AS Total_Revenue,
    ROUND(AVG(Booking_Value), 2) AS Average_Revenue,
    ROUND(AVG(Ride_Distance), 2) AS Average_Distance
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY Vehicle_Type
ORDER BY Total_Revenue DESC
LIMIT 5;


-- Average Customer vs Driver Ratings
SELECT 
    ROUND(AVG(Customer_Rating), 2) AS Average_Customer_Rating,
    ROUND(AVG(Driver_Ratings), 2) AS Average_Driver_Rating,
    COUNT(*) AS Total_Completed_Rides
FROM bookings
WHERE Booking_Status = 'Success'
AND Customer_Rating IS NOT NULL
AND Driver_Ratings IS NOT NULL;


-- Canceled Rides Analysis
SELECT 
    'By Customer' AS Canceled_By,
    COUNT(*) AS Total_Cancellations,
    ROUND(AVG(Booking_Value), 2) AS Avg_Lost_Revenue
FROM bookings
WHERE Booking_Status = 'Canceled by Customer'

UNION ALL

SELECT 
    'By Driver' AS Canceled_By,
    COUNT(*) AS Total_Cancellations,
    ROUND(AVG(Booking_Value), 2) AS Avg_Lost_Revenue
FROM bookings
WHERE Booking_Status = 'Canceled by Driver';


-- Revenue by Payment Method
SELECT 
    Payment_Method,
    COUNT(*) AS Total_Transactions,
    ROUND(SUM(Booking_Value), 2) AS Total_Revenue,
    ROUND(AVG(Booking_Value), 2) AS Average_Transaction_Value
FROM bookings
WHERE Booking_Status = 'Success'
AND Payment_Method IS NOT NULL
GROUP BY Payment_Method
ORDER BY Total_Revenue DESC;


-- Top 5 Customers by Revenue
SELECT 
    Customer_ID,
    COUNT(*) AS Total_Rides,
    ROUND(SUM(Booking_Value), 2) AS Total_Revenue,
    ROUND(AVG(Booking_Value), 2) AS Average_Booking_Value,
    ROUND(AVG(Customer_Rating), 2) AS Average_Customer_Rating
FROM bookings
WHERE Booking_Status = 'Success'
GROUP BY Customer_ID
ORDER BY Total_Revenue DESC
LIMIT 5;


-- Ride Distance Distribution by Vehicle Type
SELECT 
    Vehicle_Type,
    MIN(Ride_Distance) AS Min_Distance,
    MAX(Ride_Distance) AS Max_Distance,
    ROUND(AVG(Ride_Distance), 2) AS Avg_Distance,
    ROUND(STD(Ride_Distance), 2) AS Std_Deviation
FROM bookings
WHERE Booking_Status = 'Success'
AND Ride_Distance > 0
GROUP BY Vehicle_Type
ORDER BY Avg_Distance DESC;


-- Driver Ratings Distribution
SELECT 
    CASE 
        WHEN Driver_Ratings >= 4.5 THEN 'Excellent (4.5-5.0)'
        WHEN Driver_Ratings >= 4.0 THEN 'Good (4.0-4.4)'
        WHEN Driver_Ratings >= 3.5 THEN 'Average (3.5-3.9)'
        WHEN Driver_Ratings >= 3.0 THEN 'Below Average (3.0-3.4)'
        ELSE 'Poor (<3.0)'
    END AS Rating_Category,
    COUNT(*) AS Total_Rides,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM bookings WHERE Driver_Ratings IS NOT NULL), 2) AS Percentage
FROM bookings
WHERE Driver_Ratings IS NOT NULL
GROUP BY Rating_Category
ORDER BY MIN(Driver_Ratings) DESC;


-- Peak Hours Analysis
SELECT 
    HOUR(Time) AS Hour_of_Day,
    COUNT(*) AS Total_Bookings,
    SUM(CASE WHEN Booking_Status = 'Success' THEN 1 ELSE 0 END) AS Successful_Bookings,
    ROUND(AVG(Booking_Value), 2) AS Average_Booking_Value
FROM bookings
GROUP BY HOUR(Time)
ORDER BY Hour_of_Day;





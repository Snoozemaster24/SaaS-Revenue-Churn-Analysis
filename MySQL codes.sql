-- =============================
-- Total Customers
-- ================================

Select Count(customer_id) AS Total_Customers 
From subscriptions;



-- ===============================
-- Active Customers
-- ================================ 

Select SUM(Case When churned = 'No' THEN 1 ELSE 0 END ) as Active_customers
From subscriptions;




-- ================================
-- Overall Churned customers
-- =================================


Select SUM(Case When churned = 'Yes' THEN 1 ELSE 0 END ) as Churned_Customers
From subscriptions;


-- ================================
-- Overall Churn Rate 
-- =================================


WITH Churn_rate AS
(
SELECT COUNT(customer_id) AS total_customers ,COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers
FROM subscriptions
)

SELECT CONCAT(ROUND(Churned_customers*100/total_customers,1),'%') AS Overall_Churn_rate
FROM Churn_rate;



-- ==================================
-- Churn_rate_by_plan ----
-- ====================================



WITH Churn_rate_by_plan AS
(
SELECT plan, COUNT(customer_id) AS customers_per_plan, COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers
FROM subscriptions
GROUP BY plan
)

SELECT plan, CONCAT(ROUND(Churned_customers *100 / customers_per_plan,1),'%') AS Churn_rate
FROM Churn_rate_by_plan ;


-- ===================================
--  churn_rate_per_billing_cycle-----
-- ====================================

WITH churn_per_billing_cycle AS
(
 SELECT billing_cycle, COUNT(customer_id) total_customers_per_billing_cycle, COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers
FROM subscriptions
GROUP BY billing_cycle
)

SELECT billing_cycle, CONCAT(ROUND(Churned_customers*100/total_customers_per_billing_cycle,2), '%') AS  churn_rate_per_billing_cycle
FROM churn_per_billing_cycle;


-- =================================
-- Churn Rate by acquisition Channel 
-- =================================


WITH Churn_per_acquisition_channel AS 
( SELECT acquisition_channel, 
		 COUNT( customer_id) AS total_customers_per_acquisition_channel,
          COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers
FROM subscriptions
GROUP BY acquisition_channel
) 

SELECT acquisition_channel, 
CONCAT(ROUND(Churned_customers *100/total_customers_per_acquisition_channel,2), '%') AS Churn_rate_per_acquisition_channel
FROM Churn_per_acquisition_channel
ORDER BY Churn_rate_per_acquisition_channel DESC;


-- ==============================================
-- Churn_per_company_size-----
-- ===============================================


WITH Churn_per_company_size AS
(
SELECT company_size, count(customer_id) total_customers_per_company_size,
COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers
FROM subscriptions
GROUP BY company_size
)

SELECT company_size, CONCAT(ROUND(Churned_customers * 100/total_customers_per_company_size,2),'%') Churn_rate_per_company_size
FROM Churn_per_company_size;

SELECT acquisition_channel, COUNT(customer_id), COUNT(Case When churned = 'Yes' then 1 END ) AS Churned_customers 
FROM subscriptions
GROUP BY acquisition_channel
ORDER BY Churned_customers DESC;



-- ==================================
-- UNIT ECONOMICS 
-- ==================================

WITH CLV_per_plan AS 
(
SELECT  plan, ROUND(AVG(monthly_revenue),2) AS Avg_Mrr, AVG((timestampdiff(MONTH,signup_date,churn_date)) )AS Avg_lifespan,
ROUND((AVG(monthly_revenue)) * AVG((timestampdiff(MONTH,signup_date,churn_date)) ), 2) AS CLV
FROM subscriptions
GROUP BY plan
), 

AVG_CAC AS ( 
SELECT ROUND(AVG(customer_acquisition_cost),2) AS avg_CAC
FROM monthly_revenue
) 
SELECT *, ROUND((CLV/avg_CAC)) AS ratio 
FROM  CLV_per_plan, AVG_CAC;





-- ==================================
-- Top 3 Reasons For Churn
-- ==================================

Select churn_reason
From subscriptions
Group by churn_reason 
 Having churn_reason Is not null
 Order by Count(customer_id) DESC
 Limit 3 ;



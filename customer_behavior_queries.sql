SELECT * FROM public.customer_behavior

--Q1. How does the cumulative sales revenue compare between male and female ?
select gender, SUM(purchase_amount) as sales_revenue
from customer_behavior
group by gender

--Q2. Identify the customers who applied a discount yet ended up spending above the overall average transaction value.
select customer_id, purchase_amount
from customer_behavior
where discount_applied = 'Yes' and purchase_amount >= (select AVG(purchase_amount) from customer_behavior)

--Q3. What are the five highest-rated products based on their average customer review scores?
select item_purchased, round(avg(review_rating::numeric),2) as "Average Product Rating"
from customer_behavior
group by item_purchased 
order by avg(review_rating) desc
limit 5

--Q4. How do average order values differ for orders shipped via Standard versus Express delivery?
select shipping_type, ROUND(AVG(purchase_amount),2) as average_order_value
from customer_behavior
where shipping_type in ('Express','Standard')
group by shipping_type

--Q5. Is there a difference in spending habits between subscribers and non-subscribers? Evaluate both their average order value and combined revenue contribution.
select subscription_status,
         COUNT(customer_id) as total_customers,
		 ROUND(AVG(purchase_amount),2) as average_spend,
		 ROUND(SUM(purchase_amount),2) as total_revenue
from customer_behavior 
group by subscription_status
order by total_revenue,average_spend DESC;

--Q6.Which 5 products have the highest percentage of purchases with discounts applied?

SELECT item_purchased,
           ROUND(AVG(CASE WHEN discount_applied = 'Yes' THEN 100.0 ELSE 0.0 END), 2) AS discount_rate
FROM customer_behavior
GROUP BY item_purchased
ORDER BY discount_rate DESC
LIMIT 5;

--Q7. What are the top 3 most purchased products within each category? 
WITH item_counts AS (
    SELECT category,
           item_purchased,
           COUNT(customer_id) AS total_orders,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(customer_id) DESC) AS item_rank
    FROM customer_behavior
    GROUP BY category, item_purchased
)
SELECT item_rank,category, item_purchased, total_orders
FROM item_counts
WHERE item_rank <=3;

--Q8. Segment customers into New, Returning, and Loyal based on their total 
-- number of previous purchases, and show the count of each segment. 
with customer_type as (
SELECT customer_id, previous_purchases,
CASE 
    WHEN previous_purchases = 1 THEN 'New'
    WHEN previous_purchases BETWEEN 2 AND 10 THEN 'Returning'
    ELSE 'Loyal'
    END AS customer_segment
FROM customer_behavior)

select customer_segment,count(*) AS "Number of Customers" 
from customer_type 
group by customer_segment;

---Q9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
SELECT subscription_status,
       COUNT(customer_id) AS repeat_buyers
FROM customer_behavior
WHERE previous_purchases > 5
GROUP BY subscription_status;


--Q10. What is the revenue contribution of each age group? 
select age_group, SUM(purchase_amount)as total_revenue
from customer_behavior
group by age_group
order by total_revenue DESC;


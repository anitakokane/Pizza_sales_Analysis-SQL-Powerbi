SELECT * FROM order_details LIMIT 5;
SELECT * FROM orders LIMIT 5;
SELECT * FROM pizzas LIMIT 5;
SELECT * FROM pizza_types LIMIT 5;

SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM order_details;
SELECT COUNT(*) FROM pizzas;          
SELECT COUNT(*) FROM pizza_types;  


#Calculate the total revenue generated from pizza sales.
SELECT ROUND(SUM(od.quantity * p.price), 2) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id;

#What are the top 5 best-selling pizzas by revenue?

SELECT pt.name ,round(SUM(od.quantity*p.price),2) AS total_revenue
FROM order_details od
JOIN pizzas p ON od.pizza_id=p.pizza_id
JOIN pizza_types pt ON pt.pizza_type_id=p.pizza_type_id
group by pt.name
ORDER BY total_revenue desc
limit 5;

#Which pizza category generates most revenue?

SELECT pt.category, 
   ROUND(SUM(od.quantity*p.price),2) as Revenue,
   ROUND(SUM(od.quantity*p.price)*100 /
   SUM(SUM(od.quantity*p.price))OVER(),1) AS revenue_pct
FROM order_details od 
JOIN pizzas p ON od.pizza_id=p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id=pt.pizza_type_id
group by category
order by revenue desc;

#What is the monthly revenue trend?

describe orders;

SELECT 
    MONTH(date) AS month,
    MONTHNAME(date) AS month_name,
    ROUND(SUM(od.quantity * p.price), 2) AS monthly_revenue
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY MONTH(date), MONTHNAME(date)
ORDER BY month;

#What are the peak order hours?
SELECT HOUR(o.time) AS hour,
       COUNT(o.order_id) AS total_orders
FROM orders o
GROUP BY HOUR(o.time)
ORDER BY total_orders DESC;

#Which day of the week has the most orders?

SELECT dayname(o.date) as day_name,
        count(o.order_id) as total_orders,
		round(sum(od.quantity*p.price),2) as total_revenue
FROM orders o
join order_details od on o.order_id=od.order_id
join pizzas p on od.pizza_id=p.pizza_id
group by dayname(o.date)
order by count(o.order_id) desc;

#What is the average order value?

SELECT ROUND(AVG(order_total), 2) AS avg_order_value
FROM (
    SELECT od.order_id,
           SUM(od.quantity * p.price) AS order_total
    FROM order_details od
    JOIN pizzas p ON od.pizza_id = p.pizza_id
    GROUP BY od.order_id
) AS order_totals;

#Running total of daily revenu

SELECT o.date,
       ROUND(SUM(od.quantity * p.price), 2) AS daily_revenue,
       ROUND(SUM(SUM(od.quantity * p.price))
             OVER (ORDER BY o.date), 2) AS running_total
FROM orders o
JOIN order_details od ON o.order_id = od.order_id
JOIN pizzas p ON od.pizza_id = p.pizza_id
GROUP BY o.date
ORDER BY o.date;

#Which pizza size generates most revenue?

SELECT p.size , 
	   count(od.quantity) as quantity_sold,
       round(sum(od.quantity*p.price),2) as revenue
from order_details od
JOIN pizzas p ON od.pizza_id=p.pizza_id
group by p.size
order by revenue desc;

#Rank pizza types by revenue 

SELECT pt.name,
       pt.category,
       ROUND(SUM(od.quantity * p.price), 2) AS revenue,
       RANK() OVER (ORDER BY SUM(od.quantity * p.price) DESC) AS revenue_rank
FROM order_details od
JOIN pizzas p ON od.pizza_id = p.pizza_id
JOIN pizza_types pt ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name, pt.category
ORDER BY revenue_rank;

#Find the worst-performing pizzas (bottom 5)

SELECT pt.name,
	   count(od.quantity) as total_sold,
       round(sum(od.quantity*p.price),2) as revenue
from order_details od 
JOIN pizzas p on od.pizza_id=p.pizza_id
JOIN pizza_types pt on p.pizza_type_id=pt.pizza_type_id
group by pt.name
order by revenue asc
limit 5;

# Revenue contribution % per category 

WITH category_revenue as(
    select pt.category,
    round(sum(od.quantity*p.price),2) as revenue
    from order_details od 
    join pizzas p on od.pizza_id=p.pizza_id
    join pizza_types pt on p.pizza_type_id=pt.pizza_type_id
    group by pt.category
)
select category,revenue,
        round(revenue *100/ sum(revenue) over(),1) as pct_of_total
from category_revenue
order by revenue desc;
     



















   











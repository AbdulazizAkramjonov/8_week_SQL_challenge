-- A Pizza Metrics

/*
Question 1:
- How many pizzas were ordered?
*/

SELECT 
    COUNT(order_id) AS pizza_order_count
FROM customer_orders;

/*Question 2:
- How many unique customer orders were made?
*/

SELECT 
    COUNT(DISTINCT order_id) AS unique_order_count
FROM customer_orders;

/*
Question 3:
- How many successful orders were delivered by each runner?
*/

SELECT 
    runner_id,
    COUNT(order_id) AS successful_order_count
FROM runner_orders
WHERE cancellation IS NULL 
   OR cancellation IN ('', 'null')
GROUP BY runner_id
ORDER BY runner_id;

/*
Question 4:
- How many of each type of pizza was delivered?
*/

SELECT 
    p.pizza_name,
    COUNT(c.pizza_id) AS delivered_pizza_count
FROM customer_orders AS c
INNER JOIN runner_orders AS r
    ON c.order_id = r.order_id
INNER JOIN pizza_names AS p
    ON c.pizza_id = p.pizza_id
WHERE r.cancellation IS NULL 
   OR r.cancellation IN ('', 'null')
GROUP BY p.pizza_name
ORDER BY p.pizza_name;

/*
Question 5:
- How many Vegetarian and Meatlovers were ordered by each customer?
*/

SELECT 
    c.customer_id,
    p.pizza_name,
    COUNT(c.pizza_id) AS pizza_count
FROM customer_orders AS c
INNER JOIN pizza_names AS p
    ON p.pizza_id = c.pizza_id
GROUP BY c.customer_id, p.pizza_name
ORDER BY c.customer_id, p.pizza_name;

/*
Question 6:
- What was the maximum number of pizzas delivered in a single order?
*/

select 
c.order_id,
count(*) as number_of_order
from customer_orders as c
inner join 
        runner_orders as r
on 
       c.order_id = r.order_id
where 
       r.cancellation is null or
       r.cancellation in (' ', 'Nan')
group by 
       c.order_id
order by 
       number_of_order DESC
limit 1

/*
- For each customer, how many delivered pizzas had at least 1 change and how many had no changes?
*/

SELECT 
    c.customer_id,
    SUM(CASE 
        WHEN (c.exclusions IS NOT NULL AND c.exclusions NOT IN ('', 'null'))
          OR (c.extras IS NOT NULL AND c.extras NOT IN ('', 'null'))
        THEN 1 ELSE 0 
    END) AS pizzas_changed,
    SUM(CASE 
        WHEN (c.exclusions IS NULL OR c.exclusions IN ('', 'null'))
         AND (c.extras IS NULL OR c.extras IN ('', 'null'))
        THEN 1 ELSE 0 
    END) AS pizzas_not_changed
FROM customer_orders AS c
INNER JOIN runner_orders AS r
    ON c.order_id = r.order_id
WHERE r.cancellation IS NULL 
   OR r.cancellation IN ('', 'null')
GROUP BY c.customer_id
ORDER BY c.customer_id;

/*
Question 8:
- How many pizzas were delivered that had both exclusions and extras?
*/

SELECT 
    p.pizza_name,
    COUNT(c.order_id) AS pizza_count
FROM customer_orders AS c
INNER JOIN runner_orders AS r
    ON c.order_id = r.order_id
INNER JOIN pizza_names AS p
    ON c.pizza_id = p.pizza_id -- I have also added the name of the pizza
WHERE (r.cancellation IS NULL OR r.cancellation IN ('', 'null'))
  AND (c.exclusions IS NOT NULL AND c.exclusions NOT IN ('', 'null'))
  AND (c.extras IS NOT NULL AND c.extras NOT IN ('', 'null'))
GROUP BY p.pizza_name;

/* 
Question 9:
- What was the total volume of pizzas ordered for each hour of the day?
*/

select 
count (*) as orders_by_hours,
extract(hour from order_time) as hour_of_day
from customer_orders 
group by hour_of_day

/*
Question 10:
- What was the volume of orders for each day of the week?
*/


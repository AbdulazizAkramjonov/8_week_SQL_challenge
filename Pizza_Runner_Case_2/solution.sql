-- A.Pizza Metrics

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

SELECT 
    TO_CHAR(order_time, 'Day') AS day_of_week,
    COUNT(*) AS pizzas_ordered
FROM customer_orders
GROUP BY day_of_week
ORDER BY day_of_week;

-- B.Runner and Customer Experience

/*
Question 1:
- How many runners signed up for each 1 week period? (i.e. week starts 2021-01-01)
*/

SELECT 
    ('2021-01-01'::date + (FLOOR((registration_date - '2021-01-01'::date) / 7) * 7)::int) AS week_start,
    COUNT(runner_id) AS runner_count
FROM runners
GROUP BY week_start
ORDER BY week_start;

/*
Question 2:
- What was the average time in minutes it took for each runner to arrive at the Pizza Runner HQ to pickup the order?
*/

WITH pickup_times AS (
    SELECT DISTINCT
        c.order_id,
        r.runner_id,
        EXTRACT(EPOCH FROM (r.pickup_time::timestamp - c.order_time::timestamp)) / 60 AS pickup_minutes
    FROM runner_orders AS r
    INNER JOIN customer_orders AS c
        ON c.order_id = r.order_id
    WHERE (r.cancellation IS NULL OR r.cancellation IN ('', 'null'))
      AND r.pickup_time::timestamp >= c.order_time::timestamp
)
SELECT 
    runner_id,
    ROUND(AVG(pickup_minutes), 1) AS avg_pickup_minutes
FROM pickup_times
GROUP BY runner_id
ORDER BY runner_id;

/*
Question 3:
- Is there any relationship between the number of pizzas and how long the order takes to prepare?
*/

WITH pickup_times AS (
    SELECT 
        c.order_id,
        EXTRACT(EPOCH FROM (r.pickup_time::timestamp - c.order_time)) / 60 AS pickup_minutes,
        COUNT(*) AS number_of_pizza
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON r.order_id = c.order_id
    WHERE r.pickup_time::timestamp >= c.order_time::timestamp and
    (r.cancellation IS NULL OR r.cancellation IN ('', 'null'))
    GROUP BY r.pickup_time, c.order_id, c.order_time

)
SELECT 
    number_of_pizza,
    ROUND(AVG(pickup_minutes), 1) AS avg_pickup_time
FROM pickup_times
GROUP BY number_of_pizza
ORDER BY number_of_pizza;

/*
Question 4:
- What was the average distance travelled for each customer?
*/

WITH order_distances AS (
    SELECT DISTINCT
        c.order_id,
        c.customer_id,
        TRIM(REPLACE(LOWER(r.distance), 'km', ''))::numeric AS distance_km
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON r.order_id = c.order_id
    WHERE r.distance IS NOT NULL 
      AND r.distance NOT IN ('', 'null')
)
SELECT 
    customer_id,
    ROUND(AVG(distance_km), 1) AS avg_distance_km
FROM order_distances
GROUP BY customer_id
ORDER BY customer_id;

/*
Question 5:
- What was the difference between the longest and shortest delivery times for all orders?
*/

WITH order_duration AS (
    SELECT 
        order_id,
        REGEXP_REPLACE(duration, '[^0-9.]', '', 'g')::numeric AS duration_time
    FROM runner_orders
    WHERE duration IS NOT NULL 
      AND duration NOT IN ('', 'null')
)
SELECT 
    MAX(duration_time) - MIN(duration_time) AS duration_diff
FROM order_duration;

/*
Question 6:
- What was the average speed for each runner for each delivery and do you notice any trend for these values?
*/

WITH delivery_speed AS (
    SELECT 
        order_id,
        runner_id,
        TRIM(REPLACE(LOWER(distance), 'km', ''))::numeric AS distance_km,
        REGEXP_REPLACE(duration, '[^0-9.]', '', 'g')::numeric AS duration_min
    FROM runner_orders
    WHERE (distance IS NOT NULL AND distance NOT IN ('null', ''))
      AND (duration IS NOT NULL AND duration NOT IN ('null', ''))
      AND (cancellation IS NULL OR cancellation IN ('NaN', 'null', ''))
)
SELECT 
    runner_id,
    order_id,
    distance_km,
    duration_min,
    ROUND((distance_km * 60) / duration_min, 1) AS speed_km_per_hr
FROM delivery_speed
ORDER BY runner_id, order_id;

/*
Question 7:
- What is the successful delivery percentage for each runner?
*/

with delivery_total as
(
    select 
    runner_id,
    sum(case 
    
        when cancellation is null or cancellation in ('NaN', 'null', '') then 1
        else 0
        end
    ) as successfull_deliveries, 
    count(*) as total_deliveries
    from runner_orders
    group by runner_id
)

select 
runner_id,
Round(100.0 * successfull_deliveries / total_deliveries,1) as success_perc
from delivery_total

-- C.Ingredient optimization 

/*
Question 1:
- What are the standard ingredients for each pizza?
*/

WITH split_recipes AS (
    SELECT 
        pizza_id,
        UNNEST(STRING_TO_ARRAY(toppings, ','))::int AS topping_id
    FROM pizza_recipes
)
SELECT 
    n.pizza_name,
    STRING_AGG(t.topping_name, ', ' ORDER BY t.topping_id) AS standard_ingredients
FROM split_recipes AS s
INNER JOIN pizza_names AS n
    ON s.pizza_id = n.pizza_id
INNER JOIN pizza_toppings AS t
    ON s.topping_id = t.topping_id
GROUP BY n.pizza_name
ORDER BY n.pizza_name;

/*
Question 2:
- What was the most commonly added extra?
*/

WITH split_extras AS (
    SELECT 
        UNNEST(STRING_TO_ARRAY(extras, ','))::int AS topping_id
    FROM customer_orders
    WHERE extras IS NOT NULL 
      AND extras NOT IN ('', 'null')
)
SELECT 
    t.topping_name,
    COUNT(*) AS times_added
FROM split_extras AS s
INNER JOIN pizza_toppings AS t
    ON s.topping_id = t.topping_id
GROUP BY t.topping_name
ORDER BY times_added DESC
LIMIT 1;

/*
Question 3:
- What was the most common exclusion?
*/

with split_exclusions as 
(
    select 
    unnest(string_to_array(exclusions, ','))::int as topping_id
    from customer_orders
    where exclusions is not null and exclusions not in ('', 'null')
)

select 
t.topping_name,
count(*) as time_added
from split_exclusions as s
inner join pizza_toppings as t
on t.topping_id = s.topping_id
group by t.topping_name
order by time_added desc
limit 1

/*
Question 4:
- Generate an order item for each record in the customers_orders table in the format of one of the following:
Meat Lovers
Meat Lovers - Exclude Beef
Meat Lovers - Extra Bacon
Meat Lovers - Exclude Cheese, Bacon - Extra Mushroom, Peppers
*/

WITH numbered_orders AS (
    SELECT 
        ROW_NUMBER() OVER () AS row_id,
        order_id,
        pizza_id,
        exclusions,
        extras
    FROM customer_orders
),
exclusions_list AS (
    SELECT 
        row_id,
        STRING_AGG(t.topping_name, ', ' ORDER BY t.topping_id) AS excluded_toppings
    FROM (
        SELECT 
            row_id,
            UNNEST(STRING_TO_ARRAY(exclusions, ','))::int AS topping_id
        FROM numbered_orders
        WHERE exclusions IS NOT NULL 
          AND exclusions NOT IN ('', 'null')
    ) AS s
    INNER JOIN pizza_toppings AS t
        ON s.topping_id = t.topping_id
    GROUP BY row_id
),
extras_list AS (
    SELECT 
        row_id,
        STRING_AGG(t.topping_name, ', ' ORDER BY t.topping_id) AS extra_toppings
    FROM (
        SELECT 
            row_id,
            UNNEST(STRING_TO_ARRAY(extras, ','))::int AS topping_id
        FROM numbered_orders
        WHERE extras IS NOT NULL 
          AND extras NOT IN ('', 'null')
    ) AS s
    INNER JOIN pizza_toppings AS t
        ON s.topping_id = t.topping_id
    GROUP BY row_id
)
SELECT 
    n.order_id,
    CONCAT(
        p.pizza_name,
        CASE 
            WHEN ex.excluded_toppings IS NOT NULL 
            THEN ' - Exclude ' || ex.excluded_toppings 
            ELSE '' 
        END,
        CASE 
            WHEN xt.extra_toppings IS NOT NULL 
            THEN ' - Extra ' || xt.extra_toppings 
            ELSE '' 
        END
    ) AS order_item
FROM numbered_orders AS n
INNER JOIN pizza_names AS p
    ON n.pizza_id = p.pizza_id
LEFT JOIN exclusions_list AS ex
    ON n.row_id = ex.row_id
LEFT JOIN extras_list AS xt
    ON n.row_id = xt.row_id
ORDER BY n.order_id, n.row_id;

/*
Question 5:
- Generate an alphabetically ordered comma separated ingredient list for each pizza order from the customer_orders table and add a 2x in front of any relevant ingredients
For example: "Meat Lovers: 2xBacon, Beef, ... , Salami"?
*/

WITH numbered_orders AS (
    SELECT
        ROW_NUMBER() OVER () AS row_id,
        order_id,
        pizza_id,
        exclusions,
        extras
    FROM customer_orders
),
base_recipes AS (
    SELECT
        pizza_id,
        UNNEST(STRING_TO_ARRAY(toppings, ','))::int AS topping_id
    FROM pizza_recipes
),
exclusions_cte AS (
    SELECT
        row_id,
        UNNEST(STRING_TO_ARRAY(exclusions, ','))::int AS topping_id
    FROM numbered_orders
    WHERE exclusions IS NOT NULL
      AND exclusions NOT IN ('', 'null')
),
extras_cte AS (
    SELECT
        row_id,
        UNNEST(STRING_TO_ARRAY(extras, ','))::int AS topping_id
    FROM numbered_orders
    WHERE extras IS NOT NULL
      AND extras NOT IN ('', 'null')
),
all_order_toppings AS (
    -- 1. Base toppings minus exclusions for that specific pizza
    SELECT
        n.row_id,
        b.topping_id
    FROM numbered_orders AS n
    INNER JOIN base_recipes AS b
        ON n.pizza_id = b.pizza_id
    LEFT JOIN exclusions_cte AS ex
        ON n.row_id = ex.row_id
       AND b.topping_id = ex.topping_id
    WHERE ex.topping_id IS NULL

    UNION ALL

    -- 2. Stack extra toppings on top (keeping duplicates!)
    SELECT
        row_id,
        topping_id
    FROM extras_cte
),
ingredient_counts AS (
    SELECT
        a.row_id,
        t.topping_name,
        COUNT(*) AS topping_count
    FROM all_order_toppings AS a
    INNER JOIN pizza_toppings AS t
        ON a.topping_id = t.topping_id
    GROUP BY a.row_id, t.topping_name
)
SELECT
    n.order_id,
    p.pizza_name || ': ' ||
    STRING_AGG(
        CASE
            WHEN ic.topping_count > 1 THEN ic.topping_count || 'x' || ic.topping_name
            ELSE ic.topping_name
        END,
        ', '
        ORDER BY LOWER(ic.topping_name)
    ) AS ingredient_list
FROM ingredient_counts AS ic
INNER JOIN numbered_orders AS n
    ON ic.row_id = n.row_id
INNER JOIN pizza_names AS p
    ON n.pizza_id = p.pizza_id
GROUP BY n.order_id, n.row_id, p.pizza_name
ORDER BY n.order_id, n.row_id;

/*
Question 6:
- What is the total quantity of each ingredient used in all delivered pizzas sorted by most frequent first?
*/

WITH delivered_orders AS (
    SELECT
        ROW_NUMBER() OVER () AS row_id,
        c.order_id,
        c.pizza_id,
        c.exclusions,
        c.extras
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON c.order_id = r.order_id
    WHERE r.cancellation IS NULL
       OR r.cancellation IN ('', 'null', 'NaN')
),
base_recipes AS (
    SELECT
        pizza_id,
        UNNEST(STRING_TO_ARRAY(toppings, ','))::int AS topping_id
    FROM pizza_recipes
),
exclusions_cte AS (
    SELECT
        row_id,
        UNNEST(STRING_TO_ARRAY(exclusions, ','))::int AS topping_id
    FROM delivered_orders
    WHERE exclusions IS NOT NULL
      AND exclusions NOT IN ('', 'null', 'NaN')
),
extras_cte AS (
    SELECT
        row_id,
        UNNEST(STRING_TO_ARRAY(extras, ','))::int AS topping_id
    FROM delivered_orders
    WHERE extras IS NOT NULL
      AND extras NOT IN ('', 'null', 'NaN')
),
all_order_toppings AS (
    -- Base toppings minus exclusions for each delivered pizza
    SELECT
        d.row_id,
        b.topping_id
    FROM delivered_orders AS d
    INNER JOIN base_recipes AS b
        ON d.pizza_id = b.pizza_id
    LEFT JOIN exclusions_cte AS ex
        ON d.row_id = ex.row_id
       AND b.topping_id = ex.topping_id
    WHERE ex.topping_id IS NULL

    UNION ALL

    -- Stack extra toppings on top (keeping duplicates)
    SELECT
        row_id,
        topping_id
    FROM extras_cte
)
SELECT
    t.topping_name,
    COUNT(*) AS total_used
FROM all_order_toppings AS a
INNER JOIN pizza_toppings AS t
    ON a.topping_id = t.topping_id
GROUP BY t.topping_name
ORDER BY total_used DESC, t.topping_name;

-- D. Pricing and Ratings 

/*
Question 1:
- If a Meat Lovers pizza costs $12 and Vegetarian costs $10 and there were no charges for changes - how much money has Pizza Runner made so far if there are no delivery fees?
*/

select 
p.pizza_name as pizza_names,
sum (
    case 
    when c.pizza_id = 1 then 12 
    else 10 end
) as revenue_from_pizza
from customer_orders as c
inner join runner_orders as r
on r.order_id = c.order_id
inner join pizza_names as p
on p.pizza_id = c.pizza_id
where (r.cancellation is NULL) or (r.cancellation in ('null', '', 'NaN'))
group by pizza_names
order by revenue_from_pizza desc

/*
Question 2:
- What if there was an additional $1 charge for any pizza extras?
Add cheese is $1 extra
*/

WITH split_extras AS (
    SELECT
        UNNEST(STRING_TO_ARRAY(c.extras, ','))::int AS extra_id
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON r.order_id = c.order_id
    WHERE (r.cancellation IS NULL OR r.cancellation IN ('null', '', 'NaN'))
      AND c.extras IS NOT NULL
      AND c.extras NOT IN ('', 'null', 'NaN')
),
extras_revenue AS (
    SELECT
        'Extras' AS revenue_type,
        COUNT(*) AS amount
    FROM split_extras
),
pizza_revenue AS (
    SELECT
        p.pizza_name AS revenue_type,
        SUM(
            CASE
                WHEN c.pizza_id = 1 THEN 12
                ELSE 10
            END
        ) AS amount
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON r.order_id = c.order_id
    INNER JOIN pizza_names AS p
        ON p.pizza_id = c.pizza_id
    WHERE r.cancellation IS NULL
       OR r.cancellation IN ('null', '', 'NaN')
    GROUP BY p.pizza_name
)
SELECT revenue_type, amount
FROM pizza_revenue

UNION ALL

SELECT revenue_type, amount
FROM extras_revenue;

/*
Question 3:
- The Pizza Runner team now wants to add an additional ratings system that allows customers to rate their runner, how would you design an additional table for this new dataset - generate a schema for this new table and insert your own data for ratings for each successful customer order between 1 to 5.
*/

DROP TABLE IF EXISTS ratings;

CREATE TABLE ratings (
    order_id INTEGER PRIMARY KEY,
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5)
);

INSERT INTO ratings (order_id, rating)
VALUES
    (1, 4),
    (2, 4),
    (3, 5),
    (4, 2),
    (5, 5),
    (7, 4),
    (8, 3),
    (10, 5);

/*
Question 4:
- Using your newly generated table - can you join all of the information together to form a table which has the following information for successful deliveries?
customer_id
order_id
runner_id
rating
order_time
pickup_time
Time between order and pickup
Delivery duration
Average speed
Total number of pizzas?
*/

WITH clean_runner_orders AS (
    SELECT
        order_id,
        runner_id,
        CASE
            WHEN pickup_time IS NOT NULL
             AND pickup_time NOT IN ('', 'null', 'NaN')
            THEN pickup_time::timestamp
        END AS pickup_time,
        NULLIF(REGEXP_REPLACE(distance, '[^0-9.]', '', 'g'), '')::numeric AS distance_km,
        NULLIF(REGEXP_REPLACE(duration, '[^0-9.]', '', 'g'), '')::numeric AS duration_min
    FROM runner_orders
    WHERE cancellation IS NULL
       OR cancellation IN ('', 'null', 'NaN')
)
SELECT
    c.customer_id,
    c.order_id,
    r.runner_id,
    rt.rating,
    c.order_time,
    r.pickup_time,
    ROUND(
        (EXTRACT(EPOCH FROM (r.pickup_time - c.order_time)) / 60)::numeric,
        1
    ) AS time_to_pickup_min,
    r.duration_min AS delivery_duration_min,
    ROUND((r.distance_km / (r.duration_min / 60))::numeric, 1) AS avg_speed_kmh,
    COUNT(c.pizza_id) AS total_pizzas
FROM customer_orders AS c
INNER JOIN clean_runner_orders AS r
    ON c.order_id = r.order_id
LEFT JOIN ratings AS rt
    ON c.order_id = rt.order_id
GROUP BY
    c.customer_id,
    c.order_id,
    r.runner_id,
    rt.rating,
    c.order_time,
    r.pickup_time,
    r.distance_km,
    r.duration_min
ORDER BY c.order_id;

/*
Question 5:
If a Meat Lovers pizza was $12 and Vegetarian $10 fixed prices with no cost for extras and each runner is paid $0.30 per kilometre traveled - how much money does Pizza Runner have left over after these deliveries?
*/

WITH pizza_revenue AS (
    SELECT
        SUM(
            CASE
                WHEN c.pizza_id = 1 THEN 12
                ELSE 10
            END
        ) AS total_revenue
    FROM customer_orders AS c
    INNER JOIN runner_orders AS r
        ON c.order_id = r.order_id
    WHERE r.cancellation IS NULL
       OR r.cancellation IN ('', 'null', 'NaN')
),
delivery_costs AS (
    SELECT
        SUM(
            NULLIF(REGEXP_REPLACE(distance, '[^0-9.]', '', 'g'), '')::numeric
        ) AS total_distance_km,
        SUM(
            NULLIF(REGEXP_REPLACE(distance, '[^0-9.]', '', 'g'), '')::numeric * 0.30
        ) AS total_delivery_cost
    FROM runner_orders
    WHERE cancellation IS NULL
       OR cancellation IN ('', 'null', 'NaN')
)
SELECT
    p.total_revenue,
    ROUND(d.total_distance_km, 1) AS total_distance_km,
    ROUND(d.total_delivery_cost, 2) AS total_delivery_cost,
    ROUND(p.total_revenue - d.total_delivery_cost, 2) AS profit_left_over
FROM pizza_revenue AS p
CROSS JOIN delivery_costs AS d;


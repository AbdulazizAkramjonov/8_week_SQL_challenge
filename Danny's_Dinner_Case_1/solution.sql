/* 
Question 1: 

- What is the total amount each customer spent at the restaurant?

*/

SELECT 
    s.customer_id,
    SUM(m.price) AS spendings_of_customer
FROM sales_diner AS s
LEFT JOIN menu_at_diner AS m
    ON s.product_id = m.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id;

/* 
Question 2
- How many days has each customer visited the restaurant? 
*/

Select 
customer_id, 
count(distinct order_date) as the_number_of_days_visited
from sales_diner
group by customer_id
order by customer_id

/*
Question 3
- What was the first item from the menu purchased by each customer? 

*/


WITH ranked_orders AS (
    SELECT 
        s.customer_id, 
        s.order_date, 
        s.product_id,
        m.product_name,
        DENSE_RANK() OVER (
            PARTITION BY s.customer_id
            ORDER BY s.order_date ASC
        ) AS rank_num
    FROM sales_diner AS s
    LEFT JOIN menu_at_diner AS m
        ON m.product_id = s.product_id
)
SELECT DISTINCT
    customer_id,
    product_name
FROM ranked_orders
WHERE rank_num = 1
ORDER BY customer_id;

/*
 Question 4
- What is the most purchased item on the menu and how many times was it purchased by all customers?
*/

SELECT 
    m.product_name,
    COUNT(s.product_id) AS most_purchased_count
FROM sales_diner AS s
LEFT JOIN menu_at_diner AS m
    ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY most_purchased_count DESC
LIMIT 1;

/* 
Question 5
Which item was the most popular for each customer?
*/


WITH rank_sales AS (
    SELECT 
        s.customer_id,
        m.product_name,
        COUNT(s.product_id) AS order_count, -- I have also addedd the informaiton about the purchases of each product to make it more understandable
        DENSE_RANK() OVER (
            PARTITION BY s.customer_id
            ORDER BY COUNT(s.product_id) DESC
        ) AS rank_num
    FROM sales_diner AS s
    LEFT JOIN menu_at_diner AS m
        ON m.product_id = s.product_id
    GROUP BY s.customer_id, m.product_name
)
SELECT 
    customer_id,
    product_name,
    order_count
FROM rank_sales
WHERE rank_num = 1
ORDER BY customer_id;

/*

Question 6

- Which item was purchased first by the customer after they became a member?

*/

with first_purchase as 
(
    select 
    s.product_id,
    s.customer_id,
    me.joint_date,
    m.product_name,
    s.order_date,
    dense_rank () over(
    partition by s.customer_id
    order by s.order_date asc
    ) as purchase_date
    from sales_diner as s
    inner join menu_at_diner as m
    on m.product_id = s.product_id
    inner join members_of_diner as me
    on s.customer_id = me.customer_id
)

select distinct
joint_date, 
customer_id,
product_name 
from first_purchase
where purchase_date = 1 and joint_date >= order_date
order by customer_id

/* 
Question 7
- Which item was purchased just before the customer became a member?
*/


with first_purchase as 
(
    select 
    s.product_id,
    s.customer_id,
    me.joint_date,
    m.product_name,
    s.order_date,
    dense_rank () over(
    partition by s.customer_id
    order by s.order_date desc
    ) as purchase_date
    from sales_diner as s
    inner join menu_at_diner as m
    on m.product_id = s.product_id
    inner join members_of_diner as me
    on s.customer_id = me.customer_id
    where s.order_date > me.joint_date
)

select
joint_date, 
customer_id,
product_name 
from first_purchase
where purchase_date = 1
order by customer_id

/*
Question 8:
- What is the total items and amount spent for each member before they became a member?
*/

SELECT 
    s.customer_id,
    COUNT(s.product_id) AS total_items,
    SUM(m.price) AS total_spent
FROM sales_diner AS s
INNER JOIN menu_at_diner AS m
    ON s.product_id = m.product_id
INNER JOIN members_of_diner AS me
    ON s.customer_id = me.customer_id
WHERE s.order_date < me.joint_date
GROUP BY s.customer_id
ORDER BY s.customer_id;

/*
Question 9:
- If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
*/

SELECT 
    s.customer_id,
    COUNT(s.product_id) AS total_items,
    SUM(
        CASE 
            WHEN m.product_name = 'sushi' THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_points
FROM sales_diner AS s
INNER JOIN menu_at_diner AS m
    ON m.product_id = s.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id;

/* Question 10:
- In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?
*/


SELECT 
    s.customer_id,
    SUM(
        CASE 
            WHEN s.order_date BETWEEN me.joint_date AND me.joint_date + INTERVAL '6 days'
                 OR m.product_name = 'sushi'
                THEN m.price * 20
            ELSE m.price * 10
        END
    ) AS total_points
FROM sales_diner AS s
INNER JOIN menu_at_diner AS m
    ON s.product_id = m.product_id
INNER JOIN members_of_diner AS me
    ON s.customer_id = me.customer_id
WHERE s.order_date <= '2021-01-31'
GROUP BY s.customer_id
ORDER BY s.customer_id;
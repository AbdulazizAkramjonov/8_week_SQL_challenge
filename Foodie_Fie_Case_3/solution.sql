/*
Question 1:
- How many customers has Foodie-Fi ever had?
*/

select 
s.plan_id,
count(s.customer_id) as number_of_customers
from subscriptions as s
left join plans as p
on s.plan_id = p.plan_id
where s.plan_id <>4
group by s.plan_id 
order by number_of_customers desc

/*
Question 2:
- What is the monthly distribution of trial plan start_date values for 
our dataset - use the start of the month as the group by value?
*/

select 
count (*) as monthly_new_customers,
extract(month from s.subscription_start_date)::int as months
from subscriptions as s
where plan_id = 0
group by months
order by months

/*
Question 3:
What plan start_date values occur after the year 2020 for our dataset? 
Show the breakdown by count of events for each plan_name?
*/

select 
s.plan_id,
p.plan_name,
count(*) as number_of_customers
from subscriptions as s
left join plans as p
on p.plan_id = s.plan_id
where s.subscription_start_date > '2020-12-31'
group by s.plan_id, p.plan_name
order by number_of_customers asc

/*
Question 4:
- What is the customer count and 
percentage of customers who have churned rounded to 1 decimal place?
*/

SELECT
    SUM(CASE WHEN plan_id = 4 THEN 1 ELSE 0 END) AS churn_count,
    count(distinct customer_id) as total_count,
    ROUND(
        100.0 * SUM(CASE WHEN plan_id = 4 THEN 1 ELSE 0 END)
        / COUNT(DISTINCT customer_id),
        1
    ) AS percent_churned
FROM subscriptions;

/*
Question 5:
How many customers have churned straight 
after their initial free trial 
- what percentage is this rounded to the nearest whole number?
*/

with next_plans as 
(
    select
    customer_id,
    plan_id,
    lead(plan_id) over(
        partition by customer_id
        order by subscription_start_date
    ) as next_plan_id
    from subscriptions
)
select 
     count(*) as churn_after_trial,
     round(
        100.0 * count(*)/(select count(distinct customer_id) from subscriptions),
        0
     ) as percent_churn_after_trial
from next_plans
where plan_id = 0
and next_plan_id =4

/*
Question 6:
- What is the number and 
percentage of customer plans after their initial free trial?
*/

with second_subscription as
(
    select 
    customer_id,
    plan_id,
    lead (plan_id, 1) over(
    partition by customer_id
    order by subscription_start_date) as next_plan_id
    from subscriptions
)

select 
next_plan_id,
count(*) as after_subscription_number,
round
(
    100.0 * count(*) / (select count(distinct customer_id) from subscriptions), 1)
 as percent_to_total
from second_subscription
where plan_id = 0 
group by next_plan_id 
order by next_plan_id asc

/*
Question 7:
- What is the customer count and 
percentage breakdown of all 5 plan_name values at 2020-12-31?
*/

select 
count(*) as customer_count,
p.plan_id
from subscriptions as s
left join plans as p
on p.plan_id = s.plan_id
where s.subscription_start_date < '2020-12-31'
group by p.plan_id
order by customer_count 

/*
Question 8:
- How many customers have upgraded to an annual plan in 2020?
*/

select
count(distinct customer_id) number_of_customer
from subscriptions as s
where subscription_start_date < '2021-01-01' and s.plan_id = 3
group by s.plan_id

/*
Question 9:
- How many days on average does it take 
for a customer to an annual plan from the day they join Foodie-Fi?
*/

WITH trial_date AS (
    SELECT
        customer_id,
        subscription_start_date AS join_date
    FROM subscriptions
    WHERE plan_id = 0
),
annual_date AS (
    SELECT
        customer_id,
        subscription_start_date AS pro_annual_date
    FROM subscriptions
    WHERE plan_id = 3
)
SELECT
    ROUND(AVG(a.pro_annual_date - t.join_date), 0) AS avg_days_to_annual
FROM trial_date AS t
INNER JOIN annual_date AS a
    ON t.customer_id = a.customer_id;

/*
Question 10:
- Can you further breakdown this average value into 30 day periods (i.e. 0-30 days, 31-60 days etc)
*/

WITH trial_date AS (
    SELECT
        customer_id,
        subscription_start_date AS join_date
    FROM subscriptions
    WHERE plan_id = 0
),
annual_date AS (
    SELECT
        customer_id,
        subscription_start_date AS pro_annual_date
    FROM subscriptions
    WHERE plan_id = 3
),
days_to_annual AS (
    SELECT
        t.customer_id,
        (a.pro_annual_date - t.join_date) AS days_diff,
        WIDTH_BUCKET(a.pro_annual_date - t.join_date, 0, 360, 12) AS bucket
    FROM trial_date AS t
    INNER JOIN annual_date AS a
        ON t.customer_id = a.customer_id
)
SELECT
    ((bucket - 1) * 30 + 1) || ' - ' || (bucket * 30) || ' days' AS breakdown,
    COUNT(*) AS customers
FROM days_to_annual
GROUP BY bucket
ORDER BY bucket;

/*
Question 11:
- How many customers downgraded from a pro monthly to a basic monthly plan in 2020?
*/

WITH next_plans AS (
    SELECT
        customer_id,
        plan_id,
        LEAD(plan_id) OVER (
            PARTITION BY customer_id
            ORDER BY subscription_start_date
        ) AS next_plan_id,
        LEAD(subscription_start_date) OVER (
            PARTITION BY customer_id
            ORDER BY subscription_start_date
        ) AS next_plan_date
    FROM subscriptions
)
SELECT
    COUNT(DISTINCT customer_id) AS downgraded_customers
FROM next_plans
WHERE plan_id = 2
  AND next_plan_id = 1
  AND next_plan_date BETWEEN '2020-01-01' AND '2020-12-31';


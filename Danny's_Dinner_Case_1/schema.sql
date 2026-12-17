Create table Sales_Diner(
    customer_id Varchar (50),
    order_date date,
    product_id int
);

INSERT INTO sales_diner (customer_id, order_date, product_id)
VALUES
    ('A', '2021-01-01', 1),
    ('A', '2021-01-01', 2),
    ('A', '2021-01-07', 2),
    ('A', '2021-01-10', 3),
    ('A', '2021-01-11', 3),
    ('A', '2021-01-11', 3),
    ('B', '2021-01-01', 2),
    ('B', '2021-01-02', 2),
    ('B', '2021-01-04', 1),
    ('B', '2021-01-11', 1),
    ('B', '2021-01-16', 3),
    ('B', '2021-02-01', 3),
    ('C', '2021-01-01', 3),
    ('C', '2021-01-01', 3),
    ('C', '2021-01-07', 3);

create table Menu_at_Diner 
(
    product_id INT,
    product_name Varchar (50),
    price numeric
);

insert into Menu_at_Diner

    (product_id,
    product_name,
    price )
values 
    (1, 'sushi', 10),
    (2, 'curry', 15),
    (3, 'ramen', 12);

create table Members_of_Diner
(
    customer_id varchar(50),
    joint_date date
);

insert into Members_of_Diner
(
    customer_id,
    joint_date
)
values 
    ('A', '2021-01-07'),
    ('B', '2021-01-09');

-- Table creation of the case 1
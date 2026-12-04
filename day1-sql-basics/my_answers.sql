-- Day 1 – my answers
-- Written by: Phil
-- For each question: the query, then the result as a comment, then (optionally) a note on what I learned.

-- Q1. Customer count / customers with no email
dialer=# SELECT count(*) FROM customers WHERE email IS NULL;
 count 
-------
    33
(1 row)

dialer=# SELECT count(*) FROM customers;
 count 
-------
   315
(1 row)

dialer=# 



-- Q2. Active campaigns


-- Q3. Calls per campaign (by name, busiest first)


-- Q4. Per agent: total connected calls and average duration


-- Q5. NULL dispositions on calls that reached an agent, by agent


-- Q6. Customers never called


-- Q7. Duplicate phone numbers after normalising


-- Q8. Contact vs No contact per campaign (CASE)


-- Q9. Agents with more than 35 sales


-- Q10. Calls per UK day; quietest day and why

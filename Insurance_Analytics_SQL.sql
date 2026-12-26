# KPIs
#Q2 & Q3 : customers and policies (expected 5,000 each)

SELECT COUNT(DISTINCT customer_id) AS total_customers FROM customers;

SELECT COUNT(DISTINCT policy_id) AS total_policies FROM policies;

#Q4: total claim amount (251,378,846)
SELECT SUM(claim_amount) AS total_claims FROM claims;

# Q5, Q6: average coverage and premium
SELECT ROUND(AVG(coverage_amount),2) AS avg_coverage,
       ROUND(AVG(premium_amount),2)  AS avg_premium
FROM policies;

#Q7: percentage of active policies (33.64%)
SELECT ROUND(100 * SUM(status = 'Active') / COUNT(*), 2) AS active_pct
FROM policies;

#Q8, Q9: counts by status, highest first 
SELECT status, COUNT(*) AS policies
FROM policies GROUP BY status 
ORDER BY policies DESC;

#Q10: active to inactive ratio 

SELECT
    ROUND(
        SUM(CASE WHEN status = 'Active'
            THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN status <> 'Active'
            OR status IS NULL
            THEN 1 ELSE 0 END), 0),
        3
    ) AS active_inactive_ratio
FROM policies;


#Q11: group customers by age and count their policies
SELECT
    age_group,
    COUNT(policy_id) AS policy_count
FROM (
    SELECT
        p.policy_id,
        CASE
            WHEN c.age BETWEEN 18 AND 29 THEN '18-29'
            WHEN c.age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.age BETWEEN 50 AND 59 THEN '50-59'
            WHEN c.age BETWEEN 60 AND 69 THEN '60-69'
            WHEN c.age BETWEEN 70 AND 79 THEN '70-79'
            WHEN c.age BETWEEN 80 AND 89 THEN '80-89'
            ELSE 'Other'
        END AS age_group
    FROM customers c
    JOIN policies p
        ON c.customer_id = p.customer_id
) AS age_groups
GROUP BY age_group
ORDER BY policy_count DESC
LIMIT 1;

#Q12: Which are the Top 3 Age Groups with the Highest Number of Policies?

SELECT
    age_group,
    COUNT(policy_id) AS policy_count
FROM (
    SELECT
        p.policy_id,
        CASE
            WHEN c.age BETWEEN 18 AND 29 THEN '18-29'
            WHEN c.age BETWEEN 30 AND 39 THEN '30-39'
            WHEN c.age BETWEEN 40 AND 49 THEN '40-49'
            WHEN c.age BETWEEN 50 AND 59 THEN '50-59'
            WHEN c.age BETWEEN 60 AND 69 THEN '60-69'
            WHEN c.age BETWEEN 70 AND 79 THEN '70-79'
            WHEN c.age BETWEEN 80 AND 89 THEN '80-89'
            ELSE 'Other'
        END AS age_group
    FROM customers c
    JOIN policies p
        ON c.customer_id = p.customer_id
) AS age_groups
GROUP BY age_group
ORDER BY policy_count DESC
LIMIT 3;

#Q13: Which gender has the highest policy participation?
SELECT
    c.gender,
    COUNT(p.policy_id) AS policy_count
FROM customers c
JOIN policies p
    ON c.customer_id = p.customer_id
GROUP BY c.gender
ORDER BY policy_count DESC;

#Q14: What is the difference between male and female policy counts?
SELECT
    SUM(CASE WHEN c.gender = 'Male' THEN 1 ELSE 0 END) AS male_count,
    SUM(CASE WHEN c.gender = 'Female' THEN 1 ELSE 0 END) AS female_count,
    ABS(
        SUM(CASE WHEN c.gender = 'Male' THEN 1 ELSE 0 END)
        -
        SUM(CASE WHEN c.gender = 'Female' THEN 1 ELSE 0 END)
    ) AS difference
FROM customers c
JOIN policies p
    ON c.customer_id = p.customer_id;

#Q15: Which policy type has the maximum number of policies?
SELECT
    policy_type,
    COUNT(policy_id) AS policy_count
FROM policies
GROUP BY policy_type
ORDER BY policy_count DESC;

#Q16: Which policy type has the minimum number of policies?

SELECT
    policy_type,
    COUNT(policy_id) AS policy_count
FROM policies
GROUP BY policy_type
HAVING COUNT(policy_id) = (
    SELECT MIN(policy_count)
    FROM (
        SELECT COUNT(policy_id) AS policy_count
        FROM policies
        GROUP BY policy_type
    ) AS policy_counts
);

#Q17: Compare Auto and Health policy counts
SELECT
    policy_type,
    COUNT(policy_id) AS policy_count
FROM policies
WHERE policy_type IN ('Auto', 'Health')
GROUP BY policy_type;

#Q18: What is the total number of policies across all policy types?

SELECT
    COUNT(policy_id) AS total_policies
FROM policies;


#Q19: What is the average premium growth rate over all years?


WITH yearly_premium AS (
    SELECT
        YEAR(policy_start_date) AS policy_year,
        SUM(premium_amount) AS total_premium
    FROM policies
    GROUP BY YEAR(policy_start_date)
),

premium_growth AS (
    SELECT
        policy_year,
        total_premium,
        LAG(total_premium) OVER (
            ORDER BY policy_year
        ) AS previous_year_premium
    FROM yearly_premium
),

growth_rates AS (
    SELECT
        policy_year,
        total_premium,
        previous_year_premium,
        ROUND(
            (
                (total_premium - previous_year_premium)
                / NULLIF(previous_year_premium, 0)
            ) * 100,
            2
        ) AS growth_rate
    FROM premium_growth
)

SELECT
    ROUND(AVG(growth_rate), 2)
        AS average_premium_growth_rate
FROM growth_rates;


#Q20: Is the premium growth trend increasing or decreasing over time?

WITH yearly_premium AS (
    SELECT
        YEAR(policy_start_date) AS policy_year,
        SUM(premium_amount) AS total_premium
    FROM policies
    GROUP BY YEAR(policy_start_date)
),
premium_growth AS (
    SELECT
        policy_year,
        total_premium,
        LAG(total_premium) OVER (
            ORDER BY policy_year
        ) AS previous_year_premium
    FROM yearly_premium
)
SELECT
    policy_year,
    ROUND(
        ((total_premium - previous_year_premium)
        / NULLIF(previous_year_premium, 0)) * 100,
        2
    ) AS growth_rate_percentage,
    CASE
        WHEN previous_year_premium IS NULL THEN 'Base Year'
        WHEN total_premium > previous_year_premium
            THEN 'Increasing'
        WHEN total_premium < previous_year_premium
            THEN 'Decreasing'
        ELSE 'No Change'
    END AS growth_trend
FROM premium_growth
ORDER BY policy_year;


#Q21: Calculate the difference between the highest and lowest premium growth rates.
WITH yearly_premium AS (
    SELECT
        YEAR(policy_start_date) AS policy_year,
        SUM(premium_amount) AS total_premium
    FROM policies
    GROUP BY YEAR(policy_start_date)
),

premium_growth AS (
    SELECT
        policy_year,
        total_premium,
        LAG(total_premium) OVER (
            ORDER BY policy_year
        ) AS previous_year_premium
    FROM yearly_premium
),

growth_rates AS (
    SELECT
        policy_year,
        ROUND(
            ((total_premium - previous_year_premium)
            / NULLIF(previous_year_premium, 0)) * 100,
            2
        ) AS growth_rate
    FROM premium_growth
)

SELECT
    MAX(growth_rate) AS highest_growth_rate,
    MIN(growth_rate) AS lowest_growth_rate,
    ROUND(MAX(growth_rate) - MIN(growth_rate), 2)
        AS growth_rate_difference
FROM growth_rates;

#Q22: What is the yearly trend of policies ending from 2016 to 2034?

WITH RECURSIVE years AS (
    SELECT 2016 AS ending_year

    UNION ALL

    SELECT ending_year + 1
    FROM years
    WHERE ending_year < 2034
)
SELECT
    y.ending_year,
    COUNT(p.policy_id) AS policies_ending
FROM years y
LEFT JOIN policies p
    ON YEAR(p.policy_end_date) = y.ending_year
GROUP BY y.ending_year
ORDER BY y.ending_year;












































































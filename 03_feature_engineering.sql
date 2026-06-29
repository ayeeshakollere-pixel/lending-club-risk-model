-- =====================================================================
-- 03_feature_engineering.sql — Step 3 of 4: FEATURE ENGINEERING
-- clean_loans -> loan_features (ratios, bands, composite risk score)
-- =====================================================================
CREATE OR REPLACE TABLE `lending_club.loan_features` AS
WITH base AS (
    SELECT *,
        DATE_DIFF(issue_dt, earliest_cr_dt, DAY) / 365.25 AS credit_history_yrs,
        SAFE_DIVIDE(loan_amnt, annual_inc)                AS loan_to_income,
        SAFE_DIVIDE(installment * 12, annual_inc)         AS installment_to_income
    FROM `lending_club.clean_loans`
)
SELECT *,
    EXTRACT(YEAR    FROM issue_dt) AS issue_year,
    EXTRACT(QUARTER FROM issue_dt) AS issue_quarter,
    CASE
        WHEN emp_length_yrs IS NULL THEN 0 WHEN emp_length_yrs < 1 THEN 1
        WHEN emp_length_yrs < 3 THEN 2 WHEN emp_length_yrs < 7 THEN 3 ELSE 4
    END AS emp_stability_score,
    CASE
        WHEN loan_to_income < 0.10 THEN '1. <0.10'
        WHEN loan_to_income < 0.25 THEN '2. 0.10-0.25'
        WHEN loan_to_income < 0.50 THEN '3. 0.25-0.50' ELSE '4. 0.50+' END AS lti_band,
    CASE
        WHEN dti < 10 THEN '1. <10' WHEN dti < 20 THEN '2. 10-20'
        WHEN dti < 30 THEN '3. 20-30' ELSE '4. 30+' END AS dti_band,
    CASE
        WHEN annual_inc < 40000 THEN '1. <40k' WHEN annual_inc < 75000 THEN '2. 40-75k'
        WHEN annual_inc < 120000 THEN '3. 75-120k' ELSE '4. 120k+' END AS income_band,
    ROUND(100 * (
          0.30 * LEAST(GREATEST(dti / 40, 0), 1)
        + 0.25 * LEAST(GREATEST(loan_to_income / 0.5, 0), 1)
        + 0.20 * LEAST(GREATEST(COALESCE(revol_util,50) / 100, 0), 1)
        + 0.10 * LEAST(GREATEST(inq_last_6mths / 5, 0), 1)
        + 0.10 * LEAST(GREATEST(delinq_2yrs / 3, 0), 1)
        + 0.05 * (1 - LEAST(GREATEST(credit_history_yrs / 20, 0), 1))
    ), 1) AS risk_composite_score
FROM base;

-- Validation: risk-score deciles should show a rising default rate.
SELECT
    NTILE(10) OVER (ORDER BY risk_composite_score) AS risk_decile,
    COUNT(*)                                       AS loans,
    ROUND(AVG(risk_composite_score), 1)            AS avg_score,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_default = 1),
                            COUNTIF(is_completed)), 2) AS default_rate_pct
FROM `lending_club.loan_features`
GROUP BY risk_decile
ORDER BY risk_decile;

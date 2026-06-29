-- =====================================================================
-- 04_cohort_analysis.sql — Step 4 of 4: COHORT ANALYSIS
-- loan_features -> cohort_default_rates (vintage: year x quarter x grade)
-- This is the table connected to the dashboard's vintage trend.
-- =====================================================================
CREATE OR REPLACE TABLE `lending_club.cohort_default_rates` AS
SELECT
    issue_year,
    issue_quarter,
    grade,
    COUNT(*)                AS loans_issued,
    COUNTIF(is_completed)   AS loans_matured,
    SUM(loan_amnt)          AS total_funded,
    COUNTIF(is_default = 1) AS defaults,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_default = 1),
                            COUNTIF(is_completed)), 2) AS default_rate_pct,
    ROUND(AVG(int_rate), 2)             AS avg_int_rate,
    ROUND(AVG(dti), 2)                  AS avg_dti,
    ROUND(AVG(loan_to_income), 3)       AS avg_loan_to_income,
    ROUND(AVG(annual_inc), 0)           AS avg_annual_inc,
    ROUND(AVG(risk_composite_score), 1) AS avg_risk_score
FROM `lending_club.loan_features`
GROUP BY issue_year, issue_quarter, grade
HAVING COUNTIF(is_completed) >= 25   -- suppress thin cohorts
ORDER BY issue_year, issue_quarter, grade;

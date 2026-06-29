-- =====================================================================
-- 05_validation.sql — data-quality & model-sanity checks
-- =====================================================================
-- 1. Headline integrity (expect ~99K loans, ~57K matured, ~19.9%, 2007-2018).
SELECT
    COUNT(*)              AS loans,
    COUNTIF(is_completed) AS matured,
    ROUND(100 * COUNTIF(is_default = 1) / COUNTIF(is_completed), 2) AS true_default_rate_pct,
    MIN(issue_year)       AS first_year,
    MAX(issue_year)       AS last_year
FROM `lending_club.loan_features`;

-- 2. Risk-score separation: decile 10 should default far more than decile 1.
SELECT
    NTILE(10) OVER (ORDER BY risk_composite_score) AS risk_decile,
    COUNT(*)                                       AS loans,
    ROUND(AVG(risk_composite_score), 1)            AS avg_score,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_default = 1),
                            COUNTIF(is_completed)), 2) AS default_rate_pct
FROM `lending_club.loan_features`
GROUP BY risk_decile
ORDER BY risk_decile;

-- 3. Grade gradient: default rate should rise monotonically A -> G.
SELECT
    grade,
    COUNT(*)                                       AS loans,
    ROUND(100 * SAFE_DIVIDE(COUNTIF(is_default = 1),
                            COUNTIF(is_completed)), 2) AS default_rate_pct
FROM `lending_club.loan_features`
GROUP BY grade
ORDER BY grade;

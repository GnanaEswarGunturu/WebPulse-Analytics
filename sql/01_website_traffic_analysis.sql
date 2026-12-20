
-- WebPulse Analytics
-- Analysis 1: Channel Performance

SELECT
    channel,
    SUM(users) AS total_users,
    SUM(sessions) AS total_sessions,
    SUM(page_views) AS total_page_views,
    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate,

    ROUND(
        SUM(page_views)::NUMERIC
        / NULLIF(SUM(sessions), 0),
        2
    ) AS pages_per_session

FROM fact_website_traffic

GROUP BY channel

ORDER BY total_sessions DESC;

-- ==========================================
-- ANALYSIS 2: MONTHLY WEBSITE TRAFFIC TRENDS
-- ==========================================

SELECT
    DATE_TRUNC('month', report_date)::DATE AS month,

    SUM(users) AS total_users,

    SUM(sessions) AS total_sessions,

    SUM(page_views) AS total_page_views,

    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate

FROM fact_website_traffic

GROUP BY DATE_TRUNC('month', report_date)

ORDER BY month;


-- ==========================================
-- ANALYSIS 3: COUNTRY-WISE PERFORMANCE
-- ==========================================

SELECT
    country,

    SUM(users) AS total_users,

    SUM(sessions) AS total_sessions,

    SUM(page_views) AS total_page_views,

    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate

FROM fact_website_traffic

GROUP BY country

ORDER BY total_sessions DESC

LIMIT 15;

-- ==========================================
-- ANALYSIS 4: DEVICE-WISE PERFORMANCE
-- ==========================================

SELECT
    device,

    SUM(users) AS total_users,

    SUM(sessions) AS total_sessions,

    SUM(page_views) AS total_page_views,

    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate,

    ROUND(
        SUM(page_views)::NUMERIC
        / NULLIF(SUM(sessions), 0),
        2
    ) AS pages_per_session

FROM fact_website_traffic

GROUP BY device

ORDER BY total_sessions DESC;

-- ==========================================
-- ANALYSIS 5: CHANNEL AND DEVICE CONVERSION
-- ==========================================

SELECT
    channel,
    device,

    SUM(sessions) AS total_sessions,

    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate,

    ROUND(
        SUM(page_views)::NUMERIC
        / NULLIF(SUM(sessions), 0),
        2
    ) AS pages_per_session

FROM fact_website_traffic

GROUP BY
    channel,
    device

ORDER BY conversion_rate DESC;

-- ==========================================
-- ANALYSIS 6: DAILY TRAFFIC TRENDS
-- ==========================================

SELECT
    report_date,

    SUM(sessions) AS total_sessions,

    SUM(page_views) AS total_page_views,

    SUM(conversions) AS total_conversions,

    ROUND(
        SUM(conversions)::NUMERIC
        / NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate

FROM fact_website_traffic

GROUP BY report_date

ORDER BY total_sessions DESC

LIMIT 15;

-- ==========================================
-- ANALYSIS 7: CHANNEL CONTRIBUTION & RANKING
-- ==========================================

WITH channel_summary AS (

    SELECT
        channel,
        SUM(sessions) AS total_sessions,
        SUM(conversions) AS total_conversions

    FROM fact_website_traffic

    GROUP BY channel

),

channel_metrics AS (

    SELECT
        channel,
        total_sessions,
        total_conversions,

        ROUND(
            total_sessions::NUMERIC
            / SUM(total_sessions) OVER () * 100,
            2
        ) AS traffic_contribution,

        RANK() OVER (
            ORDER BY total_sessions DESC
        ) AS traffic_rank

    FROM channel_summary

)

SELECT
    channel,
    total_sessions,
    total_conversions,
    traffic_contribution,
    traffic_rank,

    ROUND(
        SUM(traffic_contribution) OVER (
            ORDER BY total_sessions DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ),
        2
    ) AS cumulative_contribution

FROM channel_metrics

ORDER BY traffic_rank;

-- ==========================================
-- ANALYSIS 8: MONTHLY PURCHASE GROWTH
-- ==========================================

WITH monthly_data AS (

    SELECT
        DATE_TRUNC('month', report_date)::DATE AS month,

        SUM(sessions) AS total_sessions,

        SUM(conversions) AS total_purchases

    FROM fact_website_traffic

    GROUP BY DATE_TRUNC('month', report_date)

),

growth_analysis AS (

    SELECT
        month,
        total_sessions,
        total_purchases,

        LAG(total_sessions) OVER (
            ORDER BY month
        ) AS previous_sessions,

        LAG(total_purchases) OVER (
            ORDER BY month
        ) AS previous_purchases

    FROM monthly_data

)

SELECT
    month,
    total_sessions,
    total_purchases,
    previous_sessions,
    previous_purchases,

    ROUND(
        (total_purchases - previous_purchases)::NUMERIC
        / NULLIF(previous_purchases, 0) * 100,
        2
    ) AS purchase_growth_percentage,

    ROUND(
        (total_sessions - previous_sessions)::NUMERIC
        / NULLIF(previous_sessions, 0) * 100,
        2
    ) AS session_growth_percentage

FROM growth_analysis

ORDER BY month;

-- ==========================================
-- ANALYSIS 9: COUNTRY PERFORMANCE RANKING
-- ==========================================

WITH country_summary AS (

    SELECT
        country,
        SUM(sessions) AS total_sessions,
        SUM(page_views) AS total_page_views,
        SUM(conversions) AS total_purchases

    FROM fact_website_traffic

    GROUP BY country

),

country_metrics AS (

    SELECT
        country,
        total_sessions,
        total_page_views,
        total_purchases,

        ROUND(
            total_purchases::NUMERIC /
            NULLIF(total_sessions, 0) * 100,
            2
        ) AS conversion_rate,

        RANK() OVER (
            ORDER BY total_purchases DESC
        ) AS purchase_rank

    FROM country_summary

)

SELECT *
FROM country_metrics
ORDER BY purchase_rank
LIMIT 15;

-- ==========================================
-- ANALYSIS 10: HIGH-PERFORMING SEGMENTS
-- ==========================================

SELECT
    channel,
    device,
    country,

    SUM(sessions) AS total_sessions,

    SUM(conversions) AS total_purchases,

    ROUND(
        SUM(conversions)::NUMERIC /
        NULLIF(SUM(sessions), 0) * 100,
        2
    ) AS conversion_rate,

    ROUND(
        SUM(page_views)::NUMERIC /
        NULLIF(SUM(sessions), 0),
        2
    ) AS pages_per_session

FROM fact_website_traffic

GROUP BY
    channel,
    device,
    country

HAVING SUM(sessions) >= 500

ORDER BY
    total_purchases DESC

LIMIT 20;

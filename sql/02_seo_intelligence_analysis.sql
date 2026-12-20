
-- ============================================================
-- PROJECT: WebPulse - SEO Intelligence & Digital Marketing
-- MODULE: SEO & Keyword Intelligence
-- DATABASE: webpulse_analytics
-- TABLE: fact_seo_audit
-- RECORDS: 85,872
-- ANALYSIS: 20 SQL ANALYSES
-- ============================================================


-- ============================================================
-- ANALYSIS 01: OVERALL SEO DATASET SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS total_pages,
    COUNT(DISTINCT keyword) AS unique_keywords,
    COUNT(DISTINCT search_engine) AS search_engines,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(MIN(seo_score), 2) AS minimum_seo_score,
    ROUND(MAX(seo_score), 2) AS maximum_seo_score,
    ROUND(AVG(loading_time), 2) AS average_loading_time
FROM fact_seo_audit;


-- ============================================================
-- ANALYSIS 02: SEARCH ENGINE PERFORMANCE COMPARISON
-- ============================================================

SELECT
    search_engine,
    COUNT(*) AS total_results,
    COUNT(DISTINCT keyword) AS unique_keywords,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position,
    ROUND(AVG(keyword_optimization_score), 2)
        AS avg_keyword_optimization,
    ROUND(AVG(loading_time), 2) AS avg_loading_time
FROM fact_seo_audit
GROUP BY search_engine
ORDER BY total_results DESC;


-- ============================================================
-- ANALYSIS 03: SEO CLASSIFICATION DISTRIBUTION
-- ============================================================

SELECT
    seo_classification,
    COUNT(*) AS total_pages,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage,
    ROUND(AVG(seo_score), 2) AS average_seo_score
FROM fact_seo_audit
GROUP BY seo_classification
ORDER BY total_pages DESC;


-- ============================================================
-- ANALYSIS 04: SEO CATEGORY SCORE COMPARISON
-- ============================================================

SELECT
    'Content Quality' AS seo_category,
    ROUND(AVG(content_quality_score), 2) AS average_score
FROM fact_seo_audit

UNION ALL

SELECT
    'Meta Elements',
    ROUND(AVG(meta_elements_score), 2)
FROM fact_seo_audit

UNION ALL

SELECT
    'Technical SEO',
    ROUND(AVG(technical_seo_score), 2)
FROM fact_seo_audit

UNION ALL

SELECT
    'User Experience',
    ROUND(AVG(user_experience_score), 2)
FROM fact_seo_audit

UNION ALL

SELECT
    'Keyword Optimization',
    ROUND(AVG(keyword_optimization_score), 2)
FROM fact_seo_audit

ORDER BY average_score DESC;


-- ============================================================
-- ANALYSIS 05: TOP 15 PERFORMING KEYWORDS
-- Minimum 10 results per keyword
-- ============================================================

SELECT
    keyword,
    COUNT(*) AS total_results,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position,
    ROUND(AVG(keyword_optimization_score), 2)
        AS keyword_optimization_score
FROM fact_seo_audit
GROUP BY keyword
HAVING COUNT(*) >= 10
ORDER BY average_seo_score DESC
LIMIT 15;


-- ============================================================
-- ANALYSIS 06: LOWEST 15 PERFORMING KEYWORDS
-- Minimum 10 results per keyword
-- ============================================================

SELECT
    keyword,
    COUNT(*) AS total_results,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position,
    ROUND(AVG(keyword_optimization_score), 2)
        AS keyword_optimization_score
FROM fact_seo_audit
GROUP BY keyword
HAVING COUNT(*) >= 10
ORDER BY average_seo_score ASC
LIMIT 15;


-- ============================================================
-- ANALYSIS 07: SEARCH RANKING POSITION DISTRIBUTION
-- ============================================================

SELECT
    CASE
        WHEN position BETWEEN 1 AND 3 THEN '1-3'
        WHEN position BETWEEN 4 AND 10 THEN '4-10'
        WHEN position BETWEEN 11 AND 20 THEN '11-20'
        WHEN position BETWEEN 21 AND 50 THEN '21-50'
        ELSE '51+'
    END AS ranking_range,

    COUNT(*) AS total_results,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage

FROM fact_seo_audit

GROUP BY
    CASE
        WHEN position BETWEEN 1 AND 3 THEN '1-3'
        WHEN position BETWEEN 4 AND 10 THEN '4-10'
        WHEN position BETWEEN 11 AND 20 THEN '11-20'
        WHEN position BETWEEN 21 AND 50 THEN '21-50'
        ELSE '51+'
    END

ORDER BY MIN(position);


-- ============================================================
-- ANALYSIS 08: SEO CLASSIFICATION BY SEARCH ENGINE
-- ============================================================

SELECT
    search_engine,
    seo_classification,
    COUNT(*) AS total_results,
    ROUND(AVG(seo_score), 2) AS average_seo_score
FROM fact_seo_audit
GROUP BY
    search_engine,
    seo_classification
ORDER BY
    search_engine,
    total_results DESC;


-- ============================================================
-- ANALYSIS 09: TECHNICAL SEO HEALTH BY SEARCH ENGINE
-- ============================================================

SELECT
    search_engine,
    COUNT(*) AS total_results,

    COUNT(*) FILTER (WHERE https = TRUE)
        AS https_enabled,

    COUNT(*) FILTER (WHERE robots_txt = 1)
        AS robots_txt_available,

    COUNT(*) FILTER (WHERE sitemap = 1)
        AS sitemap_available,

    COUNT(*) FILTER (WHERE viewport = 1)
        AS viewport_available,

    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score

FROM fact_seo_audit
GROUP BY search_engine
ORDER BY average_technical_score DESC;


-- ============================================================
-- ANALYSIS 10: LOADING PERFORMANCE BY SEO CLASSIFICATION
-- ============================================================

SELECT
    seo_classification,
    COUNT(loading_time) AS valid_loading_records,

    ROUND(AVG(loading_time), 2)
        AS average_loading_time,

    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY loading_time)::NUMERIC,
        2
    ) AS median_loading_time,

    ROUND(AVG(user_experience_score), 2)
        AS average_user_experience_score

FROM fact_seo_audit
GROUP BY seo_classification
ORDER BY average_loading_time;


-- ============================================================
-- ANALYSIS 11: TOP 15 PERFORMING DOMAINS
-- Minimum 50 results per domain
-- ============================================================

SELECT
    main_domain,
    COUNT(*) AS total_results,
    COUNT(DISTINCT keyword) AS unique_keywords,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position,
    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score
FROM fact_seo_audit
WHERE main_domain IS NOT NULL
GROUP BY main_domain
HAVING COUNT(*) >= 50
ORDER BY average_seo_score DESC
LIMIT 15;


-- ============================================================
-- ANALYSIS 12: LOWEST 15 PERFORMING DOMAINS
-- Minimum 50 results per domain
-- ============================================================

SELECT
    main_domain,
    COUNT(*) AS total_results,
    COUNT(DISTINCT keyword) AS unique_keywords,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position,
    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score
FROM fact_seo_audit
WHERE main_domain IS NOT NULL
GROUP BY main_domain
HAVING COUNT(*) >= 50
ORDER BY average_seo_score ASC
LIMIT 15;


-- ============================================================
-- ANALYSIS 13: DAILY SEO PERFORMANCE TRENDS
-- ============================================================

SELECT
    DATE(created_at) AS analysis_date,
    search_engine,
    COUNT(*) AS total_results,
    ROUND(AVG(seo_score), 2) AS average_seo_score,
    ROUND(AVG(position), 2) AS average_position
FROM fact_seo_audit
GROUP BY
    DATE(created_at),
    search_engine
ORDER BY
    analysis_date,
    search_engine;


-- ============================================================
-- ANALYSIS 14: KEYWORD, CONTENT AND META PERFORMANCE
-- BY SEARCH ENGINE AND SEO CLASSIFICATION
-- ============================================================

SELECT
    search_engine,
    seo_classification,
    COUNT(*) AS total_results,

    ROUND(AVG(keyword_optimization_score), 2)
        AS avg_keyword_score,

    ROUND(AVG(content_quality_score), 2)
        AS avg_content_score,

    ROUND(AVG(meta_elements_score), 2)
        AS avg_meta_score

FROM fact_seo_audit
GROUP BY
    search_engine,
    seo_classification
ORDER BY
    search_engine,
    avg_keyword_score DESC;


-- ============================================================
-- ANALYSIS 15: WORDPRESS VS NON-WORDPRESS PERFORMANCE
-- ============================================================

SELECT
    CASE
        WHEN wordpress = 1 THEN 'WordPress'
        WHEN wordpress = 0 THEN 'Non-WordPress'
        ELSE 'Unknown'
    END AS website_platform,

    COUNT(*) AS total_results,

    ROUND(AVG(seo_score), 2)
        AS average_seo_score,

    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score,

    ROUND(AVG(user_experience_score), 2)
        AS average_user_experience,

    ROUND(AVG(keyword_optimization_score), 2)
        AS average_keyword_score,

    ROUND(AVG(loading_time), 2)
        AS average_loading_time

FROM fact_seo_audit

GROUP BY
    CASE
        WHEN wordpress = 1 THEN 'WordPress'
        WHEN wordpress = 0 THEN 'Non-WordPress'
        ELSE 'Unknown'
    END

ORDER BY average_seo_score DESC;


-- ============================================================
-- ANALYSIS 16: HTTPS SECURITY AND SEO PERFORMANCE
-- ============================================================

SELECT
    CASE
        WHEN https = TRUE THEN 'HTTPS Enabled'
        WHEN https = FALSE THEN 'HTTPS Disabled'
        ELSE 'Unknown'
    END AS security_status,

    COUNT(*) AS total_results,

    ROUND(AVG(seo_score), 2)
        AS average_seo_score,

    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score,

    ROUND(AVG(user_experience_score), 2)
        AS average_user_experience,

    ROUND(AVG(loading_time), 2)
        AS average_loading_time

FROM fact_seo_audit

GROUP BY
    CASE
        WHEN https = TRUE THEN 'HTTPS Enabled'
        WHEN https = FALSE THEN 'HTTPS Disabled'
        ELSE 'Unknown'
    END

ORDER BY total_results DESC;


-- ============================================================
-- ANALYSIS 17: INTERNAL AND EXTERNAL LINK ANALYSIS
-- ============================================================

SELECT
    CASE
        WHEN internal_link_count = 0
            THEN 'No Internal Links'
        WHEN internal_link_count BETWEEN 1 AND 10
            THEN '1-10'
        WHEN internal_link_count BETWEEN 11 AND 50
            THEN '11-50'
        WHEN internal_link_count BETWEEN 51 AND 100
            THEN '51-100'
        ELSE '100+'
    END AS internal_link_range,

    COUNT(*) AS total_results,

    ROUND(AVG(seo_score), 2)
        AS average_seo_score,

    ROUND(AVG(internal_link_count), 2)
        AS average_internal_links,

    ROUND(AVG(external_link_count), 2)
        AS average_external_links

FROM fact_seo_audit

GROUP BY
    CASE
        WHEN internal_link_count = 0
            THEN 'No Internal Links'
        WHEN internal_link_count BETWEEN 1 AND 10
            THEN '1-10'
        WHEN internal_link_count BETWEEN 11 AND 50
            THEN '11-50'
        WHEN internal_link_count BETWEEN 51 AND 100
            THEN '51-100'
        ELSE '100+'
    END

ORDER BY MIN(internal_link_count);


-- ============================================================
-- ANALYSIS 18: TITLE AND META DESCRIPTION QUALITY
-- ============================================================

SELECT
    seo_classification,
    COUNT(*) AS total_results,

    ROUND(AVG(title_score), 2)
        AS average_title_score,

    ROUND(AVG(description_score), 2)
        AS average_description_score,

    ROUND(AVG(meta_elements_score), 2)
        AS average_meta_score

FROM fact_seo_audit
GROUP BY seo_classification
ORDER BY average_meta_score DESC;


-- ============================================================
-- ANALYSIS 19: SEO PERFORMANCE BY PAGE LOADING SPEED
-- ============================================================

SELECT
    CASE
        WHEN loading_time <= 1 THEN '0-1 Seconds'
        WHEN loading_time <= 2 THEN '1-2 Seconds'
        WHEN loading_time <= 3 THEN '2-3 Seconds'
        ELSE 'Above 3 Seconds'
    END AS loading_speed_range,

    COUNT(*) AS total_results,

    ROUND(AVG(seo_score), 2)
        AS average_seo_score,

    ROUND(AVG(user_experience_score), 2)
        AS average_user_experience

FROM fact_seo_audit

WHERE loading_time IS NOT NULL

GROUP BY
    CASE
        WHEN loading_time <= 1 THEN '0-1 Seconds'
        WHEN loading_time <= 2 THEN '1-2 Seconds'
        WHEN loading_time <= 3 THEN '2-3 Seconds'
        ELSE 'Above 3 Seconds'
    END

ORDER BY MIN(loading_time);


-- ============================================================
-- ANALYSIS 20: FINAL SEO OPPORTUNITY SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS total_results,

    COUNT(DISTINCT keyword) AS unique_keywords,

    COUNT(DISTINCT main_domain) AS unique_domains,

    ROUND(AVG(seo_score), 2) AS average_seo_score,

    ROUND(AVG(keyword_optimization_score), 2)
        AS average_keyword_score,

    ROUND(AVG(technical_seo_score), 2)
        AS average_technical_score,

    ROUND(AVG(content_quality_score), 2)
        AS average_content_score,

    ROUND(AVG(meta_elements_score), 2)
        AS average_meta_score,

    ROUND(AVG(user_experience_score), 2)
        AS average_ux_score,

    COUNT(*) FILTER (
        WHERE seo_classification IN (
            'probably_not_optimized',
            'most_probably_not_optimized'
        )
    ) AS improvement_opportunity_records

FROM fact_seo_audit;


-- ============================================================
-- END OF SEO INTELLIGENCE ANALYSIS
-- TOTAL ANALYSES: 20
-- ============================================================

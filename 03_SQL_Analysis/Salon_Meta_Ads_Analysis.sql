/*
Zoloto Salon – Meta Ads Performance Analytics
SQL Analysis Portfolio Project

Project note:
This project uses simulated Meta Ads-style data for portfolio and learning purposes.
It is not actual client or Meta Ads Manager performance data.

Tables:
- raw_campaign_daily
- raw_adset_daily
- raw_ad_daily

Analysis objectives:
1. Identify campaign performance using CTR.
2. Identify ads with lower CTR for review.
3. Compare placement engagement rates.
4. Compare campaign cost per result within each result type/objective.
5. Identify placement and creative optimisation opportunities.

Important interpretation:
- Awareness, Engagement, and Traffic have different result types.
  Do not compare their cost-per-result values directly across objectives.
- The placement comparison in Objective 3 is an overall view. Objective 5
  ranks placements using the KPI relevant to each campaign objective.
*/


-- =========================================================
-- OBJECTIVE 1: Which campaign is performing best?
-- KPI: Click-through rate (CTR)
-- =========================================================

SELECT
    campaign_id,
    campaign_name,
    objective,
    SUM(amount_spent) AS total_amount_spent,
    SUM(impressions) AS total_impressions,
    SUM(link_clicks) AS total_link_clicks,
    ROUND(
        SUM(link_clicks) * 100.0 / NULLIF(SUM(impressions), 0),
        2
    ) AS overall_ctr
FROM raw_campaign_daily
GROUP BY
    campaign_id,
    campaign_name,
    objective
ORDER BY overall_ctr DESC;


-- =========================================================
-- OBJECTIVE 2: Which ads are underperforming?
-- KPI: Lower CTR; results are candidates for creative review,
-- not automatic proof that an ad has failed.
-- =========================================================

SELECT
    campaign_id,
    campaign_name,
    placement,
    ad_name,
    SUM(amount_spent) AS total_amount_spent,
    SUM(impressions) AS total_impressions,
    SUM(link_clicks) AS total_clicks,
    SUM(post_engagements) AS total_post_engagements,
    ROUND(
        SUM(link_clicks) * 100.0 / NULLIF(SUM(impressions), 0),
        2
    ) AS overall_ctr
FROM raw_ad_daily
GROUP BY
    campaign_id,
    campaign_name,
    placement,
    ad_name
ORDER BY overall_ctr ASC;


-- =========================================================
-- OBJECTIVE 3: Which placement generates better engagement?
-- KPI: Engagement rate
-- This is an overall placement comparison across objectives.
-- Use Objective 5 for objective-specific placement decisions.
-- =========================================================

SELECT
    placement,
    SUM(amount_spent) AS total_amount_spent,
    SUM(impressions) AS total_impressions,
    SUM(post_engagements) AS total_post_engagements,
    SUM(link_clicks) AS total_link_clicks,
    ROUND(
        SUM(post_engagements) * 100.0 / NULLIF(SUM(impressions), 0),
        2
    ) AS engagement_rate
FROM raw_adset_daily
GROUP BY placement
ORDER BY engagement_rate DESC;


-- =========================================================
-- OBJECTIVE 4: Which campaigns have a higher cost per result?
-- Compare cost per result within the same objective/result type.
-- =========================================================

SELECT
    campaign_id,
    campaign_name,
    objective,
    result_type,
    SUM(amount_spent) AS total_amount_spent,
    SUM(results) AS total_results,
    ROUND(
        SUM(amount_spent) * 1.0 / NULLIF(SUM(results), 0),
        2
    ) AS cost_per_result
FROM raw_campaign_daily
GROUP BY
    campaign_id,
    campaign_name,
    objective,
    result_type
ORDER BY cost_per_result DESC;


-- =========================================================
-- OBJECTIVE 5: Where should the marketing team optimise its budget?
-- Rank placements using the KPI relevant to each objective:
-- Awareness  = lower CPM is better
-- Engagement = higher engagement rate is better
-- Traffic    = higher CTR is better
-- Also identify the lowest-CTR ad in each campaign placement.
-- =========================================================

WITH campaign_summary AS (

    -- STEP 1: Summarise campaign-level performance.
    SELECT
        campaign_id,
        campaign_name,
        objective,
        SUM(amount_spent) AS campaign_spend,
        SUM(results) AS total_results,
        ROUND(
            SUM(amount_spent) * 1.0 / NULLIF(SUM(results), 0),
            2
        ) AS cost_per_result
    FROM raw_campaign_daily
    GROUP BY
        campaign_id,
        campaign_name,
        objective
),

placement_summary AS (

    -- STEP 2: Summarise performance for each campaign placement.
    SELECT
        campaign_id,
        placement,
        SUM(amount_spent) AS placement_spend,
        SUM(impressions) AS total_impressions,
        SUM(post_engagements) AS total_engagements,
        SUM(link_clicks) AS total_clicks,
        ROUND(
            SUM(post_engagements) * 100.0 /
            NULLIF(SUM(impressions), 0),
            2
        ) AS engagement_rate,
        ROUND(
            SUM(link_clicks) * 100.0 /
            NULLIF(SUM(impressions), 0),
            2
        ) AS ctr,
        ROUND(
            SUM(amount_spent) * 1000.0 /
            NULLIF(SUM(impressions), 0),
            2
        ) AS cpm
    FROM raw_adset_daily
    GROUP BY
        campaign_id,
        placement
),

ad_summary AS (

    -- STEP 3: Summarise each ad within its campaign and placement.
    SELECT
        campaign_id,
        placement,
        ad_name,
        SUM(impressions) AS ad_impressions,
        SUM(link_clicks) AS ad_clicks,
        ROUND(
            SUM(link_clicks) * 100.0 /
            NULLIF(SUM(impressions), 0),
            2
        ) AS ad_ctr
    FROM raw_ad_daily
    GROUP BY
        campaign_id,
        placement,
        ad_name
),

ranked_placements AS (

    -- STEP 4: Rank placements using the KPI for that campaign objective.
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.objective,
        c.campaign_spend,
        c.total_results,
        c.cost_per_result,
        p.placement,
        p.placement_spend,
        p.engagement_rate,
        p.ctr,
        p.cpm,
        RANK() OVER (
            PARTITION BY c.campaign_id
            ORDER BY
                CASE
                    WHEN c.objective = 'Awareness' THEN p.cpm
                END ASC,
                CASE
                    WHEN c.objective = 'Engagement' THEN p.engagement_rate
                END DESC,
                CASE
                    WHEN c.objective = 'Traffic' THEN p.ctr
                END DESC
        ) AS placement_rank
    FROM campaign_summary c
    LEFT JOIN placement_summary p
        ON c.campaign_id = p.campaign_id
),

ranked_ads AS (

    -- STEP 5: Rank ads from lowest to highest CTR in each placement.
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY campaign_id, placement
            ORDER BY ad_ctr ASC, ad_name
        ) AS ad_rank
    FROM ad_summary
)

-- STEP 6: Combine campaign, placement, and ad-level findings.
SELECT
    p.campaign_name,
    p.objective,
    p.campaign_spend,
    p.total_results,
    p.cost_per_result,
    p.placement,
    p.placement_spend,
    p.engagement_rate,
    p.ctr,
    p.cpm,
    p.placement_rank,
    a.ad_name AS lowest_ctr_ad,
    a.ad_ctr AS lowest_ad_ctr,

    -- STEP 7: Suggest a cautious budget and creative action.
    CASE
        WHEN p.placement_rank = 1
            THEN 'Test gradual budget increase'
        ELSE 'Review placement before reducing budget'
    END AS budget_recommendation,

    CASE
        WHEN a.ad_ctr < 0.30
            THEN 'Review creative and messaging'
        ELSE 'Continue monitoring ad performance'
    END AS creative_recommendation

FROM ranked_placements p
LEFT JOIN ranked_ads a
    ON p.campaign_id = a.campaign_id
    AND p.placement = a.placement
    AND a.ad_rank = 1
ORDER BY
    p.campaign_name,
    p.placement_rank;

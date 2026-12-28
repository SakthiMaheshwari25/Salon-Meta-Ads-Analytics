# Zoloto Salon – Meta Ads Performance Analytics

## 1. Project Overview

This project focuses on analysing Instagram advertising performance for Zoloto Salon, a salon business based in Dubai, UAE.

The objective is to evaluate campaign performance, identify underperforming advertisements, compare placement effectiveness and recommend opportunities for advertising budget optimisation.

**Project Type:** Simulated portfolio project using sample advertising data.

**Tools Used:** Excel, SQL, Power BI and DAX.

## 2. Business Objectives

The analysis addresses five key business questions:

1. Which campaign is performing best?
2. Which advertisements are underperforming?
3. Which Instagram placement generates better engagement?
4. Which campaigns have a higher cost per result?
5. Where should the marketing team optimise its advertising budget?

## 3. Dataset Description

Three datasets were used:

- Campaign Daily – campaign-level performance.
- Ad Set Daily – placement and ad set-level performance.
- Ad Daily – individual advertisement performance.

The datasets contain 60 days of simulated advertising data, covering September 1 to October 30, 2026.

Key metrics include advertising spend, impressions, reach, clicks, post engagements, results, CTR, CPM and cost per result.

## 4. Data Cleaning and Preparation

Excel was used to prepare the datasets before analysis.

Key cleaning activities included:

- Standardising date formats.
- Correcting inconsistent placement and creative labels.
- Replacing blank audience values with "Unknown".
- Removing exact duplicate records.
- Removing unnecessary columns and repeated header rows.
- Checking missing values and validating data consistency.

The cleaned datasets were reviewed to ensure that campaign, ad set and ad-level totals were consistent.

## 5. SQL Analysis

SQL was used to analyse advertising performance across the three datasets.

The analysis involved:

- Aggregate functions such as SUM and ROUND.
- GROUP BY and ORDER BY.
- Common Table Expressions (CTEs).
- Joins between aggregated datasets.
- Window functions such as RANK and ROW_NUMBER.
- Performance calculations including CTR, engagement rate, CPM and cost per result.

The analysis also considered the different KPIs associated with each campaign objective.

## 6. Key Findings

### Campaign Performance

| Campaign | Spend (AED) | Results | Cost per Result |
|---|---:|---:|---:|
| Website Traffic | 5,164.46 | 1,752 landing page views | 2.95 |
| Instagram Engagement | 4,460.63 | 4,942 post engagements | 0.90 |
| Brand Awareness | 3,750.27 | 105,373 reach | 0.04 |

Website Traffic recorded the highest CTR at approximately 1.40%.

These cost-per-result figures represent different result types and should not be directly compared across campaign objectives.

### Placement Performance

| Placement | Engagement Rate |
|---|---:|
| Reels | 2.46% |
| Stories | 2.25% |
| Feed | 1.33% |

Reels recorded the highest overall engagement rate.

Placement performance should also be evaluated within each campaign objective before making budget decisions.

### Advertising Optimisation

The analysis identified advertisements with relatively low CTR for further creative review.

Placement rankings were based on the relevant campaign KPI:

- Awareness – lower CPM.
- Engagement – higher engagement rate.
- Traffic – higher CTR.

## 7. Recommendations

Based on the analysis:

- Test gradual budget increases in placements performing well against their campaign objectives.
- Review advertisements with relatively low CTR.
- Evaluate creative formats and messaging to identify improvement opportunities.
- Monitor campaign performance regularly before making budget changes.
- Avoid comparing cost per result across different campaign objectives.

## 8. Power BI Dashboard

Power BI was used to present campaign performance through interactive visualisations.

The dashboard includes key performance indicators and comparisons covering advertising spend, impressions, clicks, CTR and placement performance.

It provides a consolidated view of advertising performance to support data-driven marketing decisions.

## 9. Project Conclusion

This project demonstrates an end-to-end advertising analytics workflow, from dataset preparation and SQL-based analysis to Power BI dashboard development.

It highlights how campaign data can be transformed into meaningful performance insights and practical optimisation recommendations.

**Note:** This is a simulated portfolio project created for analytical practice and demonstration. The dataset does not represent actual Zoloto Salon advertising results.

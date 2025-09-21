-- ==========================
-- 6. Quarterly Business Trends
-- ==========================

-- 1. Overall sessions and orders, trended by quarter
select year(ws.created_at) as year,
       quarter(ws.created_at) as quarter,
       count(distinct ws.website_session_id) as sessions,
       count(distinct o.order_id) as orders
from mavenfuzzyfactory.website_sessions ws
left join orders o
  on o.website_session_id = ws.website_session_id
group by year, quarter;

-- 2. Quarterly figures for:
--    - session to order conversion rate
--    - revenue per order
--    - revenue per session
select year(ws.created_at) as year,
       quarter(ws.created_at) as quarter,
       count(distinct o.order_id) / count(distinct ws.website_session_id) as session_to_order_conv_rate,
       round(sum(o.price_usd) / count(distinct o.order_id),2) as rev_per_order,
       round(sum(o.price_usd) / count(distinct ws.website_session_id),2) as rev_per_session
from mavenfuzzyfactory.website_sessions ws
left join orders o
  on o.website_session_id = ws.website_session_id
group by year, quarter;

-- 3. Quarterly view of orders by channel
--    (gsearch nonbrand, bsearch nonbrand, brand, organic, direct)
select year(ws.created_at) as year,
       quarter(ws.created_at) as quarter,
       count(distinct case when ws.utm_source = 'gsearch' and ws.utm_campaign = 'nonbrand' then o.order_id end) as gsearch_nonbrand,
       count(distinct case when ws.utm_source = 'bsearch' and ws.utm_campaign = 'nonbrand' then o.order_id end) as bsearch_nonbrand,
       count(distinct case when ws.utm_source in ('gsearch','bsearch') and ws.utm_campaign = 'brand' then o.order_id end) as brand_search,
       count(distinct case when ws.utm_source is null and ws.http_referer in ('https://www.gsearch.com','https://www.bsearch.com') then o.order_id end) as organic_search,
       count(distinct case when ws.utm_source is null and ws.http_referer is null then o.order_id end) as direct_search
from mavenfuzzyfactory.website_sessions ws
left join orders o
  on o.website_session_id = ws.website_session_id
group by year, quarter;

-- 4. Quarterly conversion rates by channel
select year(ws.created_at) as year,
       quarter(ws.created_at) as quarter,
       count(distinct case when ws.utm_source = 'gsearch' and ws.utm_campaign = 'nonbrand' then o.order_id end) /
         count(distinct case when ws.utm_source = 'gsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id end) as gsearch_nonbrand_conv_rate,
       count(distinct case when ws.utm_source = 'bsearch' and ws.utm_campaign = 'nonbrand' then o.order_id end) /
         count(distinct case when ws.utm_source = 'bsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id end) as bsearch_nonbrand_conv_rate,
       count(distinct case when ws.utm_source in ('gsearch','bsearch') and ws.utm_campaign = 'brand' then o.order_id end) /
         count(distinct case when ws.utm_source in ('gsearch','bsearch') and ws.utm_campaign = 'brand' then ws.website_session_id end) as brand_search_conv_rate,
       count(distinct case when ws.utm_source is null and ws.http_referer in ('https://www.gsearch.com','https://www.bsearch.com') then o.order_id end) /
         count(distinct case when ws.utm_source is null and ws.http_referer in ('https://www.gsearch.com','https://www.bsearch.com') then ws.website_session_id end) as organic_search_conv_rate,
       count(distinct case when ws.utm_source is null and ws.http_referer is null then o.order_id end) /
         count(distinct case when ws.utm_source is null and ws.http_referer is null then ws.website_session_id end) as direct_search_conv_rate
from mavenfuzzyfactory.website_sessions ws
left join orders o
  on o.website_session_id = ws.website_session_id
group by year, quarter;

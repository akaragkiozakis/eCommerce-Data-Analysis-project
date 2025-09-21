-- ==========================
-- 2. Traffic Sources & Campaign Analysis
-- ==========================

-- 1. Gsearch sessions & orders per month
select date(ws.created_at) as month, ws.utm_source, 
       count(ws.website_session_id) as total_sessions, 
       count(o.order_id) as orders
from mavenfuzzyfactory.website_sessions ws
left join orders o
  on o.website_session_id = ws.website_session_id
where ws.utm_source = 'gsearch'
group by utm_source, month 
order by month;

-- 2. Nonbrand vs Brand sessions/orders
with nonbrand as (
  select date_format(ws.created_at, '%Y-%m-01') as month, 
         count(ws.website_session_id) as nonbrandsessions, 
         count(o.order_id) as orders
  from mavenfuzzyfactory.website_sessions ws
  left join orders o
    on o.website_session_id = ws.website_session_id
  where ws.utm_campaign ='nonbrand' and ws.utm_source = 'gsearch'
  group by month 
),
brand as (
  select date_format(ws.created_at, '%Y-%m-01') as month, 
         count(ws.website_session_id) as brandsessions, 
         count(o.order_id) as orders
  from mavenfuzzyfactory.website_sessions ws
  left join orders o
    on o.website_session_id = ws.website_session_id
  where ws.utm_campaign ='brand' and ws.utm_source = 'gsearch'
  group by month 
)
select nb.month, nb.nonbrandsessions, nb.orders, b.brandsessions, b.orders
from nonbrand nb
join brand b on nb.month = b.month;

-- 3. Desktop vs Mobile (nonbrand, gsearch)
with pc as (
  select date_format(ws.created_at, '%Y-%m_01') as month, utm_campaign,
         count(ws.website_session_id) as pc_sessions, 
         count(o.order_id) as pc_orders
  from mavenfuzzyfactory.website_sessions ws
  left join orders o
    on o.website_session_id = ws.website_session_id
  where utm_campaign = 'nonbrand' and device_type = 'desktop' and utm_source = 'gsearch'
  group by utm_campaign, month, device_type
),
mob as (
  select date_format(ws.created_at, '%Y-%m_01') as month, utm_campaign,
         count(ws.website_session_id) as mob_sessions, 
         count(o.order_id) as mob_orders
  from mavenfuzzyfactory.website_sessions ws
  left join orders o
    on o.website_session_id = ws.website_session_id
  where utm_campaign = 'nonbrand' and device_type = 'mobile' and utm_source = 'gsearch'
  group by utm_campaign, month, device_type
)
select desk.month, desk.pc_sessions, desk.pc_orders, m.mob_sessions, m.mob_orders
from pc desk
join mob m on desk.month = m.month;

-- 4. Google vs Bing vs Null sessions
with google as (
  select date_format(created_at, '%Y-%m-01') as month, utm_source, 
         count(website_session_id) as google_sessions
  from mavenfuzzyfactory.website_sessions 
  where utm_source = 'gsearch' 
  group by utm_source, month
),
nall as (
  select date_format(created_at, '%Y-%m-01') as month, utm_source,
         count(website_session_id) as nall_sessions,
         sum(case when http_referer in ('https://www.bsearch.com', 'https://www.gsearch.com') then 1 else 0 end) as internal_sessions,
         sum(case when http_referer is null then 1 else 0 end) as external_sessions
  from mavenfuzzyfactory.website_sessions 
  where utm_source is null
  group by utm_source, month
),
bing as (
  select date_format(created_at, '%Y-%m-01') as month, utm_source, 
         count(website_session_id) as bing_sessions
  from mavenfuzzyfactory.website_sessions 
  where utm_source = 'bsearch'
  group by utm_source, month
)
select g.month, g.google_sessions, n.nall_sessions, n.internal_sessions, n.external_sessions, b.bing_sessions
from google g
join nall n on g.month = n.month
join bing b on n.month = b.month;

-- 5. Sessions, orders, conversion rate (first 8 months)
select date_format(ws.created_at, '%Y-%m-01') as month,
       count(ws.website_session_id) as sessions,
       count(o.order_id) as orders,
       round(count(o.order_id) / count(ws.website_session_id), 2) as conversion_rate
from mavenfuzzyfactory.website_sessions ws
left join orders o on o.website_session_id = ws.website_session_id
where ws.created_at < '2012-11-01'
group by month
order by month;

-- 6. Home vs Lander-1 A/B test (sessions, orders, conversion rate)
SELECT
  website_pageviews.pageview_url AS landing_page,
  COUNT(DISTINCT website_sessions.website_session_id) AS sessions,
  COUNT(DISTINCT orders.order_id) AS orders,
  ROUND(COUNT(DISTINCT orders.order_id) /
        COUNT(DISTINCT website_sessions.website_session_id) * 100.0,2) AS conversion_rate
FROM website_sessions
INNER JOIN website_pageviews
  ON website_sessions.website_session_id = website_pageviews.website_session_id
LEFT JOIN orders
  ON website_sessions.website_session_id = orders.website_session_id
WHERE website_pageviews.website_pageview_id >= 23504
  AND website_sessions.created_at < '2012-07-28'
  AND website_sessions.utm_source = 'gsearch'
  AND website_sessions.utm_campaign = 'nonbrand'
  AND website_pageviews.pageview_url IN ('/home', '/lander-1')
GROUP BY website_pageviews.pageview_url;

-- Identify when home last appeared
SELECT MAX(website_sessions.website_session_id) AS max_home_pageview
FROM website_sessions
LEFT JOIN website_pageviews
  ON website_sessions.website_session_id = website_pageviews.website_session_id
WHERE utm_source = 'gsearch'
  AND utm_campaign = 'nonbrand'
  AND pageview_url = '/home';

-- Count lander-1 sessions after home was removed
SELECT COUNT(website_session_id) AS total_land_sessions
FROM website_sessions
WHERE created_at < '2012-11-27'
  AND website_session_id >= 17145 
  AND utm_source = 'gsearch'
  AND utm_campaign = 'nonbrand';

-- 7. Identify when lander-1 first appeared
select min(website_pageview_id) as min_pageview
from mavenfuzzyfactory.website_pageviews
where pageview_url = '/lander-1';

-- Funnel progression (home vs lander-1 sessions)
-- (sessions_to_order temporary table creation + progression counts)

-- 8. Billing vs Billing-2: Revenue per session
select pageview,
  count(distinct(website_session_id)) as sessions,
  round(sum(price_usd) / count(distinct(website_session_id)), 2) as usd_per_session
from (
  select p.website_session_id,
         p.pageview_url as pageview,
         o.order_id,
         o.price_usd
  from website_pageviews p
  left join orders o
    on p.website_session_id = o.website_session_id
  where p.created_at between '2012-09-10' and '2012-11-10'
    and p.pageview_url in ('/billing', '/billing-2')
) as billpage
group by 1;

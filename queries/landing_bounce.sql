-- ==========================
-- 1. Landing Page & Bounce Analysis
-- ==========================

-- Sessions, bounced sessions & bounce rate for /home
drop table if exists f_p;
create temporary table f_p
select website_session_id, min(website_pageview_id) as min_pageview_id
from mavenfuzzyfactory.website_pageviews 
group by website_session_id;

drop table if exists s_w_l_p;
create temporary table s_w_l_p
select f_p.website_session_id, website_pageviews.pageview_url as landing_page
from f_p
join website_pageviews
  on f_p.min_pageview_id = website_pageviews.website_pageview_id
where website_pageviews.pageview_url = '/home';

drop table if exists bounced_sessions;
create temporary table bounced_sessions
select s_w_l_p.website_session_id,
  s_w_l_p.landing_page,
  count(website_pageviews.website_pageview_id) as count_of_pages_viewed
from s_w_l_p
join website_pageviews
  on website_pageviews.website_session_id = s_w_l_p.website_session_id
group by s_w_l_p.website_session_id, s_w_l_p.landing_page
having count(website_pageviews.website_pageview_id) = 1;

select 
  count(s_w_l_p.website_session_id) as sessions,
  count(bounced_sessions.website_session_id) as bounced_sessions,
  count(bounced_sessions.website_session_id) / count(s_w_l_p.website_session_id) as bounced_rate
from s_w_l_p
left join bounced_sessions
  on s_w_l_p.website_session_id = bounced_sessions.website_session_id;

-- Show all pageviews
select *
from mavenfuzzyfactory.website_pageviews
order by website_session_id;

-- Pages visited by each session (pivot style)
select website_session_id, max(billing) as billing, max(billing_2) as billing_2, max(cart) as cart, max(home) as home, 
max(lander1) as lander1, max(lander2) as lander2, max(lander3) as lander3, max(lander4) as lander4, max(lander5) as lander5,  
max(products) as products, max(shipping) as shipping,
max(the_birthday_sugar_panda) as the_birthday_sugar_panda, max(the_forever_love_bea) as the_forever_love_bea, 
max(the_hudson_river_mini_bear) as the_hudson_river_mini_bear, max(the_original_mr_fuzzy) as the_original_mr_fuzzy
from (
  select website_session_id, 
    max(case when pageview_url = '/billing' then 1 else 0 end) as billing,
    max(case when pageview_url = '/billing-2' then 1 else 0 end) as billing_2,
    max(case when pageview_url = '/cart' then 1 else 0 end) as cart,
    max(case when pageview_url = '/home' then 1 else 0 end) as home,
    max(case when pageview_url = '/lander-1' then 1 else 0 end) as lander1,
    max(case when pageview_url = '/lander-2' then 1 else 0 end) as lander2,
    max(case when pageview_url = '/lander-3' then 1 else 0 end) as lander3,
    max(case when pageview_url = '/lander-4' then 1 else 0 end) as lander4,
    max(case when pageview_url = '/lander-5' then 1 else 0 end) as lander5,
    max(case when pageview_url = '/products' then 1 else 0 end) as products,
    max(case when pageview_url = '/shipping' then 1 else 0 end) as shipping,
    max(case when pageview_url = '/the-birthday-sugar-panda' then 1 else 0 end) as the_birthday_sugar_panda,
    max(case when pageview_url = '/the-forever-love-bear' then 1 else 0 end) as the_forever_love_bea,
    max(case when pageview_url = '/the-hudson-river-mini-bear' then 1 else 0 end) as the_hudson_river_mini_bear,
    max(case when pageview_url = '/the-original-mr-fuzzy' then 1 else 0 end) as the_original_mr_fuzzy
  from mavenfuzzyfactory.website_pageviews
  group by website_session_id
) as p 
group by website_session_id;

-- Count how many pages each user visited + list them
SELECT
  website_session_id,
  (billing + billing_2 + cart + home + lander1 + lander2 + lander3 + lander4 + lander5 +
  products + shipping + the_birthday_sugar_panda + the_forever_love_bea +
  the_hudson_river_mini_bear + the_original_mr_fuzzy) AS pages_visited_count,
  CONCAT(
    IF(billing=1, '/billing, ', ''),
    IF(billing_2=1, '/billing-2, ', ''),
    IF(cart=1, '/cart, ', ''),
    IF(home=1, '/home, ', ''),
    IF(lander1=1, '/lander-1, ', ''),
    IF(lander2=1, '/lander-2, ', ''),
    IF(lander3=1, '/lander-3, ', ''),
    IF(lander4=1, '/lander-4, ', ''),
    IF(lander5=1, '/lander-5, ', ''),
    IF(products=1, '/products, ', ''),
    IF(shipping=1, '/shipping, ', ''),
    IF(the_birthday_sugar_panda=1, '/the-birthday-sugar-panda, ', ''),
    IF(the_forever_love_bea=1, '/the-forever-love-bear, ', ''),
    IF(the_hudson_river_mini_bear=1, '/the-hudson-river-mini-bear, ', ''),
    IF(the_original_mr_fuzzy=1, '/the-original-mr-fuzzy', '')
  ) AS visited_pages_list
FROM (
  SELECT
    website_session_id,
    MAX(CASE WHEN pageview_url = '/billing' THEN 1 ELSE 0 END) AS billing,
    MAX(CASE WHEN pageview_url = '/billing-2' THEN 1 ELSE 0 END) AS billing_2,
    MAX(CASE WHEN pageview_url = '/cart' THEN 1 ELSE 0 END) AS cart,
    MAX(CASE WHEN pageview_url = '/home' THEN 1 ELSE 0 END) AS home,
    MAX(CASE WHEN pageview_url = '/lander-1' THEN 1 ELSE 0 END) AS lander1,
    MAX(CASE WHEN pageview_url = '/lander-2' THEN 1 ELSE 0 END) AS lander2,
    MAX(CASE WHEN pageview_url = '/lander-3' THEN 1 ELSE 0 END) AS lander3,
    MAX(CASE WHEN pageview_url = '/lander-4' THEN 1 ELSE 0 END) AS lander4,
    MAX(CASE WHEN pageview_url = '/lander-5' THEN 1 ELSE 0 END) AS lander5,
    MAX(CASE WHEN pageview_url = '/products' THEN 1 ELSE 0 END) AS products,
    MAX(CASE WHEN pageview_url = '/shipping' THEN 1 ELSE 0 END) AS shipping,
    MAX(CASE WHEN pageview_url = '/the-birthday-sugar-panda' THEN 1 ELSE 0 END) AS the_birthday_sugar_panda,
    MAX(CASE WHEN pageview_url = '/the-forever-love-bear' THEN 1 ELSE 0 END) AS the_forever_love_bea,
    MAX(CASE WHEN pageview_url = '/the-hudson-river-mini-bear' THEN 1 ELSE 0 END) AS the_hudson_river_mini_bear,
    MAX(CASE WHEN pageview_url = '/the-original-mr-fuzzy' THEN 1 ELSE 0 END) AS the_original_mr_fuzzy
  FROM mavenfuzzyfactory.website_pageviews
  GROUP BY website_session_id
) AS p;

-- Percentage of sessions reaching each page
select count(*) as total_sessions, 
  round(sum(billing) * 100 / count(*), 2) as billing_perc,
  round(sum(billing_2) * 100 / count(*), 2) as billing2_perc,
  round(sum(cart) * 100 / count(*), 2) as cart_perc,
  round(sum(home) * 100 / count(*), 2) as home_perc,
  round(sum(lander1) * 100 / count(*), 2) as lander1_perc,
  round(sum(lander2) * 100 / count(*), 2) as lander2_perc,
  round(sum(lander3) * 100 / count(*), 2) as lander3_perc,
  round(sum(lander4) * 100 / count(*), 2) as lander4_perc,
  round(sum(lander5) * 100 / count(*), 2) as lander5_perc,
  round(sum(products) * 100 / count(*), 2) as products_perc,
  round(sum(shipping) * 100 / count(*), 2) as shipping_perc,
  round(sum(the_birthday_sugar_panda) * 100 / count(*), 2) as birthday_sugar_perc,
  round(sum(the_forever_love_bea) * 100 / count(*), 2) as for_love_perc,
  round(sum(the_hudson_river_mini_bear) * 100 / count(*), 2) as hudson_bear_perc,
  round(sum(the_original_mr_fuzzy) * 100 / count(*), 2) as orig_mr_fuzzy_perc
from (
  SELECT
    website_session_id,
    MAX(CASE WHEN pageview_url = '/billing' THEN 1 ELSE 0 END) AS billing,
    MAX(CASE WHEN pageview_url = '/billing-2' THEN 1 ELSE 0 END) AS billing_2,
    MAX(CASE WHEN pageview_url = '/cart' THEN 1 ELSE 0 END) AS cart,
    MAX(CASE WHEN pageview_url = '/home' THEN 1 ELSE 0 END) AS home,
    MAX(CASE WHEN pageview_url = '/lander-1' THEN 1 ELSE 0 END) AS lander1,
    MAX(CASE WHEN pageview_url = '/lander-2' THEN 1 ELSE 0 END) AS lander2,
    MAX(CASE WHEN pageview_url = '/lander-3' THEN 1 ELSE 0 END) AS lander3,
    MAX(CASE WHEN pageview_url = '/lander-4' THEN 1 ELSE 0 END) AS lander4,
    MAX(CASE WHEN pageview_url = '/lander-5' THEN 1 ELSE 0 END) AS lander5,
    MAX(CASE WHEN pageview_url = '/products' THEN 1 ELSE 0 END) AS products,
    MAX(CASE WHEN pageview_url = '/shipping' THEN 1 ELSE 0 END) AS shipping,
    MAX(CASE WHEN pageview_url = '/the-birthday-sugar-panda' THEN 1 ELSE 0 END) AS the_birthday_sugar_panda,
    MAX(CASE WHEN pageview_url = '/the-forever-love-bear' THEN 1 ELSE 0 END) AS the_forever_love_bea,
    MAX(CASE WHEN pageview_url = '/the-hudson-river-mini-bear' THEN 1 ELSE 0 END) AS the_hudson_river_mini_bear,
    MAX(CASE WHEN pageview_url = '/the-original-mr-fuzzy' THEN 1 ELSE 0 END) AS the_original_mr_fuzzy
  FROM mavenfuzzyfactory.website_pageviews
  GROUP BY website_session_id
) as p;

-- Visits per page
select count(distinct(website_session_id)) as total_sessions, pageview_url
from mavenfuzzyfactory.website_pageviews
group by pageview_url
order by total_sessions;

-- Billing vs Billing-2 conversion
WITH billing1 AS (
  SELECT pageview_url, COUNT(*) AS total_pageviews_bil1
  FROM mavenfuzzyfactory.website_pageviews
  WHERE pageview_url = '/billing'
  GROUP BY pageview_url
),
billing2 AS (
  SELECT pageview_url, COUNT(*) AS total_pageviews_bil2
  FROM mavenfuzzyfactory.website_pageviews
  WHERE pageview_url = '/billing-2'
  GROUP BY pageview_url
),
billing1_orders AS (
  SELECT w.pageview_url, COUNT(*) AS successful_orders_bil1
  FROM mavenfuzzyfactory.website_pageviews w
  JOIN mavenfuzzyfactory.orders o
    ON o.website_session_id = w.website_session_id
  WHERE w.pageview_url = '/billing' 
  GROUP BY w.pageview_url
),
billing2_orders AS (
  SELECT w.pageview_url, COUNT(*) AS successful_orders_bil2
  FROM mavenfuzzyfactory.website_pageviews w
  JOIN mavenfuzzyfactory.orders o
    ON o.website_session_id = w.website_session_id
  WHERE w.pageview_url = '/billing-2' 
  GROUP BY w.pageview_url
)
SELECT
  'billing' AS billing_page,
  b1.total_pageviews_bil1,
  bo1.successful_orders_bil1,
  (b1.total_pageviews_bil1 - bo1.successful_orders_bil1) AS no_order_views,
  ROUND(100.0 * bo1.successful_orders_bil1 / b1.total_pageviews_bil1, 2) AS conversion_rate_percentage
FROM billing1 b1
JOIN billing1_orders bo1 ON b1.pageview_url = bo1.pageview_url
UNION ALL
SELECT
  'billing-2' AS billing_page,
  b2.total_pageviews_bil2,
  bo2.successful_orders_bil2,
  (b2.total_pageviews_bil2 - bo2.successful_orders_bil2) AS no_order_views,
  ROUND(100.0 * bo2.successful_orders_bil2 / b2.total_pageviews_bil2, 2) AS conversion_rate_percentage
FROM billing2 b2
JOIN billing2_orders bo2 ON b2.pageview_url = bo2.pageview_url;

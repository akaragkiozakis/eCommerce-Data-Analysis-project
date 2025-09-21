-- ==========================
-- 4. Product & Clickthrough Analysis
-- ==========================

-- 1. Product page analysis: sessions hitting /products and where they went next
-- Time period: 2012-10-06 to 2013-04-06 (pre/post new product launch on 2013-01-06)

-- Step 1: Identify sessions landing on /products
drop table if exists product_pageviews;
create temporary table product_pageviews
SELECT website_session_id, website_pageview_id, pageview_url, created_at, 
case 
  when created_at <= '2013-01-06' then 'A.Pre_Product_2'
  when created_at >= '2013-01-06' then 'B.Post_Product_2'
  else 'Check logic' 
end as time_period
FROM website_pageviews
WHERE created_at <= '2013-04-06' 
  AND created_at >= '2012-10-06' 
  AND pageview_url = '/products'
ORDER BY website_session_id;

-- Step 2: Find next page after product page
drop table if exists sessions_w_next_page;
create temporary table sessions_w_next_page
SELECT 
    product_pageviews.time_period,
    product_pageviews.website_session_id, 
    MIN(website_pageviews.website_pageview_id) AS next_pageview_id
FROM product_pageviews
LEFT JOIN website_pageviews
    ON website_pageviews.website_session_id = product_pageviews.website_session_id
   AND website_pageviews.website_pageview_id > product_pageviews.website_pageview_id
GROUP BY product_pageviews.time_period, product_pageviews.website_session_id;

-- Step 3: Map next pageview_id to pageview_url
drop table if exists sessions_w_next_URL; 
create temporary table sessions_w_next_URL    
SELECT 
  sessions_w_next_page.time_period,
  sessions_w_next_page.website_session_id as sessions_id, 
  website_pageviews.pageview_url as pageurl
FROM sessions_w_next_page
LEFT JOIN website_pageviews
  ON website_pageviews.website_pageview_id = sessions_w_next_page.next_pageview_id;

-- Step 4: Calculate clickthroughs & rates
select time_period, 
       count(distinct sessions_id) as sessions,
       COUNT(DISTINCT CASE WHEN pageurl IS NOT NULL THEN sessions_id ELSE NULL END) AS to_next_page,
       COUNT(DISTINCT CASE WHEN pageurl IS NOT NULL THEN sessions_id ELSE NULL END)/count(distinct sessions_id) AS click_rate_next_page,
       COUNT(DISTINCT CASE WHEN pageurl = '/the-original-mr-fuzzy' THEN sessions_id else null end) as to_mrfuzzy,
       COUNT(DISTINCT CASE WHEN pageurl = '/the-original-mr-fuzzy' THEN sessions_id else null end) / count(distinct sessions_id) as click_rate_to_mrfuzzy,
       COUNT(DISTINCT CASE WHEN pageurl = '/the-forever-love-bear' THEN sessions_id else null end) as to_lovebear,
       COUNT(DISTINCT CASE WHEN pageurl = '/the-forever-love-bear' THEN sessions_id else null end) / count(distinct sessions_id) as click_rate_to_lovebear
from sessions_w_next_URL
group by time_period;

-- ==========================
-- 2. Cart Cross-Sell Test
-- Date: Before vs After Sept 25, 2013
-- ==========================

-- Step 1: Identify sessions on /cart
drop table if exists view_cart_page;
create temporary table view_cart_page
SELECT
case 
  when created_at < '2013-09-25' then 'A.Pre_Cross_sell'
  when created_at >= '2013-09-25' then 'B.Post_Cross_Sell'
  else 'Check logic' 
end as time_period,
website_session_id as cart_sessions_id,
website_pageview_id as cart_pageview_id
FROM mavenfuzzyfactory.website_pageviews
WHERE created_at between '2013-08-25' AND '2013-10-25' 
  and pageview_url = '/cart'
ORDER BY website_session_id;

-- Step 2: Identify which cart sessions continued to another page
drop table if exists cart_sessions_visiting_anaother_page;
create temporary table cart_sessions_visiting_anaother_page
SELECT 
    view_cart_page.time_period,
    view_cart_page.cart_sessions_id, 
    MIN(website_pageviews.website_pageview_id) AS next_pageview_id_after_cart
FROM view_cart_page 
LEFT JOIN website_pageviews
    ON website_pageviews.website_session_id = view_cart_page.cart_sessions_id
   AND website_pageviews.website_pageview_id > view_cart_page.cart_pageview_id
GROUP BY view_cart_page.time_period, view_cart_page.cart_sessions_id
having min(website_pageviews.website_pageview_id) is not null;

-- Step 3: Match sessions with orders
drop table if exists pre_post_session_orders;
create temporary table pre_post_session_orders
select vc.time_period,
       vc.cart_sessions_id,
       o.order_id,
       o.items_purchased,
       o.price_usd
from view_cart_page vc
inner join orders o
  on o.website_session_id = vc.cart_sessions_id;

-- Step 4: Session-level detail (CTR + orders + revenue)
select view_cart_page.time_period,
       view_cart_page.cart_sessions_id,
       case when cart_sessions_visiting_anaother_page.cart_sessions_id is null then 0 else 1 end as visiting_another_page,
       case when pre_post_session_orders.order_id is null then 0 else 1 end as purchasing_an_item,
       pre_post_session_orders.items_purchased,
       pre_post_session_orders.price_usd
from view_cart_page 
left join cart_sessions_visiting_anaother_page 
  on cart_sessions_visiting_anaother_page.cart_sessions_id = view_cart_page.cart_sessions_id
left join pre_post_session_orders
  on pre_post_session_orders.cart_sessions_id = view_cart_page.cart_sessions_id
order by cart_sessions_id;

-- Step 5: Aggregate metrics (CTR, AOV, revenue per session)
select time_period,
       count(distinct cart_sessions_id) as cart_sessions,
       sum(visiting_another_page) as clickthroughs,
       sum(visiting_another_page) / count(distinct cart_sessions_id) as cart_ctr,
       sum(items_purchased) / sum(purchasing_an_item) as products_per_order,
       sum(price_usd) / sum(purchasing_an_item) as AOV,
       sum(price_usd) / count(distinct cart_sessions_id) as rev_per_cart_session
from (
  select view_cart_page.time_period,
         view_cart_page.cart_sessions_id,
         case when cart_sessions_visiting_anaother_page.cart_sessions_id is null then 0 else 1 end as visiting_another_page,
         case when pre_post_session_orders.order_id is null then 0 else 1 end as purchasing_an_item,
         pre_post_session_orders.items_purchased,
         pre_post_session_orders.price_usd
  from view_cart_page 
  left join cart_sessions_visiting_anaother_page 
    on cart_sessions_visiting_anaother_page.cart_sessions_id = view_cart_page.cart_sessions_id
  left join pre_post_session_orders
    on pre_post_session_orders.cart_sessions_id = view_cart_page.cart_sessions_id
) as data_list
group by time_period;

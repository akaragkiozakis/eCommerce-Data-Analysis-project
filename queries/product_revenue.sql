-- ==========================
-- 7. Product & Revenue Trends
-- ==========================

-- 1. Monthly revenue & margin by product
select year(created_at) as year,
       month(created_at) as month,
       sum(case when product_id = 1 then price_usd else null end) as mrfuzzy_rev,
       sum(case when product_id = 1 then price_usd - cogs_usd else null end) as mrfuzzy_marg,
       sum(case when product_id = 2 then price_usd else null end) as lovebear_rev,
       sum(case when product_id = 2 then price_usd - cogs_usd else null end) as lovebear_marg,
       sum(case when product_id = 3 then price_usd else null end) as birthday_panda_rev,
       sum(case when product_id = 3 then price_usd - cogs_usd else null end) as birthday_panda_marg,
       sum(case when product_id = 4 then price_usd else null end) as mini_bear_rev,
       sum(case when product_id = 4 then price_usd - cogs_usd else null end) as mini_bear_marg
from mavenfuzzyfactory.order_items
group by year, month
order by year, month;

-- 2. Monthly sessions to /products and clickthrough/order conversion
drop table if exists sessions_to_prod_page;
create temporary table sessions_to_prod_page
select year(created_at) as year,
       month(created_at) as month,
       website_session_id,
       website_pageview_id
from website_pageviews
where pageview_url = '/products';

select sessions_to_prod_page.year,
       sessions_to_prod_page.month,
       count(distinct sessions_to_prod_page.website_session_id) as sessions_to_product_page,
       count(distinct website_pageviews.website_session_id) as click_to_another_page,
       round(count(distinct website_pageviews.website_session_id) / count(distinct sessions_to_prod_page.website_session_id),2) as click_rate,
       count(distinct orders.order_id) as orders,
       round(count(distinct orders.order_id) / count(distinct sessions_to_prod_page.website_session_id),2) as order_rate
from sessions_to_prod_page
left join website_pageviews
  on website_pageviews.website_session_id = sessions_to_prod_page.website_session_id
 and website_pageviews.website_pageview_id > sessions_to_prod_page.website_pageview_id
left join orders 
  on orders.website_session_id = sessions_to_prod_page.website_session_id
group by year, month;

-- 3. Cross-sell performance by primary product
-- Since Dec 05, 2014
drop table if exists primary_products;
create temporary table primary_products
select order_id as orders,
       primary_product_id,
       created_at
from orders
where created_at >= '2014-12-05';

select primary_product_id,
       count(distinct orders) as total_orders,
       count(distinct case when cross_sell_prod = 1 then orders else null end) as sold_1,
       count(distinct case when cross_sell_prod = 2 then orders else null end) as sold_2,
       count(distinct case when cross_sell_prod = 3 then orders else null end) as sold_3,
       count(distinct case when cross_sell_prod = 4 then orders else null end) as sold_4
from (
  select primary_products.*,
         order_items.product_id as cross_sell_prod
  from primary_products
  left join order_items
    on order_items.order_id = primary_products.orders
   and order_items.is_primary_item = 0
) as primary_cross_sell
group by 1;

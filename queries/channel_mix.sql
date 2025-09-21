-- ==========================
-- 3. Channel Mix & Market Share
-- ==========================

-- 1. Monthly sessions by channel
select
  date_format(ws.created_at, '%Y-%m-01') as month,
  count(distinct case when ws.utm_source = 'gsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id end) as search_g_nonbrand,
  count(distinct case when ws.utm_source = 'bsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id end) as search_b_nonbrand,
  count(distinct case when ws.utm_source in ('gsearch', 'bsearch') and ws.utm_campaign = 'brand' then ws.website_session_id end) as brand_search,
  count(distinct case when ws.utm_source is null and ws.http_referer in ('https://www.gsearch.com', 'https://www.bsearch.com') then ws.website_session_id end) as organic_search,
  count(distinct case when ws.utm_source is null and ws.http_referer is null then ws.website_session_id end) as direct_search
from website_sessions ws
left join orders o 
  on ws.website_session_id = o.website_session_id
group by month;

-- 2. Channel share (%) relative to nonbrand sessions
select
  date_format(ws.created_at, '%Y-%m-01') as month,
  count(distinct case when ws.utm_source = 'gsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) / 
    count(distinct case when ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) as gsearch_rate,
  count(distinct case when ws.utm_source = 'bsearch' and ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) / 
    count(distinct case when ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) as bsearch_rate,
  count(distinct case when ws.utm_source in ('gsearch', 'bsearch') and ws.utm_campaign = 'brand' then ws.website_session_id else null end) / 
    count(distinct case when ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) as brand_rate,
  count(distinct case when ws.utm_source is null and ws.http_referer in ('https://www.gsearch.com', 'https://www.bsearch.com') then ws.website_session_id else null end) / 
    count(distinct case when ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) as organic_rate,
  count(distinct case when ws.utm_source is null and ws.http_referer is null then ws.website_session_id else null end) / 
    count(distinct case when ws.utm_campaign = 'nonbrand' then ws.website_session_id else null end) as direct_rate
from website_sessions ws 
left join orders o 
  on ws.website_session_id = o.website_session_id
group by month;

-- 3. Average session volume by hour of day and weekday
-- For the period 2012-09-15 to 2012-11-15
select hours, 
  round(avg(sessions), 1) as avg_sessions,
  round(avg(case when week_day = 0 then sessions else null end),1) as Mon,
  round(avg(case when week_day = 1 then sessions else null end),1) as Tue,
  round(avg(case when week_day = 2 then sessions else null end),1) as Wed,
  round(avg(case when week_day = 3 then sessions else null end),1) as Thu,
  round(avg(case when week_day = 4 then sessions else null end),1) as Fri,
  round(avg(case when week_day = 5 then sessions else null end),1) as Sat,
  round(avg(case when week_day = 6 then sessions else null end),1) as Sun
from (
  select date(created_at) as created_date,
         weekday(created_at) as week_day,
         hour(created_at) as hours,
         count(distinct(website_session_id)) as sessions
  from website_sessions
  where created_at between '2012-09-15' and '2012-11-15'
  group by created_date, week_day, hours
) as daily_sessions
group by hours
order by hours;

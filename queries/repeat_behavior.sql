-- ==========================
-- 5. Customer Repeat Behavior
-- ==========================

-- 1. Identify repeat sessions in 2014
select * 
from mavenfuzzyfactory.website_sessions;

select user_id, is_repeat_session, sum(is_repeat_session) as repeat_session
from mavenfuzzyfactory.website_sessions
where created_at between '2014-01-01' and '2014-12-01'
group by user_id, is_repeat_session
order by user_id;

-- 2. Distribution of users by repeat sessions
select repeat_session, count(distinct user_id) as users
from (
  select user_id, is_repeat_session, sum(is_repeat_session) as repeat_session
  from mavenfuzzyfactory.website_sessions
  where created_at between '2014-01-01' and '2014-12-01'
  group by user_id, is_repeat_session
) as sessions
group by 1
order by 1;

-- ==========================
-- 3. Time between first and second session
-- ==========================

-- Step 1: Join new sessions with repeat sessions
CREATE TEMPORARY TABLE sessions_w_repeats
SELECT
  new_sessions.user_id,
  new_sessions.website_session_id AS new_session_id,
  new_sessions.created_at AS new_session_created_at,
  website_sessions.website_session_id AS repeated_session_id,
  website_sessions.created_at AS repeated_created_at
FROM (
  SELECT user_id, website_session_id, created_at
  FROM website_sessions
  WHERE created_at BETWEEN '2014-01-01' AND '2014-11-03'
    AND is_repeat_session = 0
) AS new_sessions
LEFT JOIN website_sessions
  ON website_sessions.user_id = new_sessions.user_id
 AND website_sessions.created_at BETWEEN '2014-01-01' AND '2014-11-03'
 AND website_sessions.is_repeat_session = 1
 AND website_sessions.website_session_id > new_sessions.website_session_id;

-- Step 2: Find first → second session pairs
CREATE TEMPORARY TABLE users_first_to_second
SELECT
  user_id,
  DATEDIFF(second_session_created_at, new_session_created_at) AS days_first_to_second
FROM (
  SELECT user_id,
         new_session_id,
         new_session_created_at,
         MIN(repeated_session_id) AS second_session_id,
         MIN(repeated_created_at) AS second_session_created_at
  FROM sessions_w_repeats
  WHERE repeated_session_id IS NOT NULL
  GROUP BY 1,2,3
) AS first_second;

-- Step 3: Aggregate min/max/avg days between sessions
SELECT
  AVG(days_first_to_second) as avg_days,
  MIN(days_first_to_second) as min_days,
  MAX(days_first_to_second) as max_days
FROM users_first_to_second;

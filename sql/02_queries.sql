-- 8 analysis queries with findings.

-- Q1: How fast is AI adoption growing among EU companies? (EU-27, all sizes, by year)
-- Share of EU-27 enterprises (10+ staff) using at least one AI technology, by year.
SELECT year, value_pct AS adoption_pct
FROM eu_adoption
WHERE geo = 'European Union - 27 countries (from 2020)'
  AND indicator = 'using_ai'
  AND size_emp = '10 persons employed or more'
ORDER BY year;
-- Finding: AI adoption among EU companies grew from 7.7% (2021) to 20.0% (2025), about 2.6x.
-- Most of the growth happened recently: adoption more than doubled between 2023 and 2025 (8.1% -> 20.0%),
-- which lines up with the arrival of generative AI tools. Still, 4 in 5 EU companies do not use AI yet,
-- so most firms are still deciding where to start.
-- Note: Eurostat did not run this survey in 2022.


-- Q2: Which EU countries lead and which lag in AI adoption? (ranked, latest year)
SELECT geo, value_pct, DENSE_RANK() OVER (ORDER BY value_pct DESC) AS rank
FROM eu_adoption
WHERE year = (SELECT MAX(year) FROM eu_adoption)
  AND indicator = 'using_ai'
  AND size_emp = '10 persons employed or more'
  AND geo <> 'European Union - 27 countries (from 2020)'
ORDER BY rank;
-- Finding: In 2025, AI adoption ranges from 42.0% in Denmark to 5.2% in Romania, an 8x gap.
-- The Nordic and Benelux countries lead (Denmark, Finland, Sweden, Belgium, Luxembourg, Netherlands: all above 33%).
-- Southern and Eastern Europe lag behind (Greece, Bulgaria, Poland, Romania: all below 9%).
-- 13 of the 27 countries are above the EU average of 20.0%.
-- Takeaway for HR: in the leading countries, AI skills are becoming a hiring baseline.
-- In the lagging ones, early adopters can still gain an advantage.


-- Q3: Does company size affect AI adoption? (small vs medium vs large, by year)
SELECT year,
       MAX(CASE WHEN size_emp = 'From 10 to 49 persons employed' THEN value_pct END) AS small,
       MAX(CASE WHEN size_emp = 'From 50 to 249 persons employed' THEN value_pct END) AS medium,
       MAX(CASE WHEN size_emp = '250 persons employed or more' THEN value_pct END) AS large
FROM eu_adoption
WHERE geo = 'European Union - 27 countries (from 2020)'
  AND indicator = 'using_ai'
GROUP BY year
ORDER BY year;
-- Finding: Company size strongly shapes AI adoption. In 2025, 55.0% of large firms (250+ staff)
-- use AI, compared with 30.4% of medium and 17.0% of small firms, so large firms are 3x more likely.
-- The gap is widening: large firms gained 26.6 points since 2021, small firms only 10.9.
-- Takeaway for HR: small and medium companies risk falling behind. They need low-cost,
-- people-first starting points, which is what the task analysis in Q4-Q6 points to.


-- Q4: Which job groups use AI the most? (top 10 by share of AI usage)
SELECT major_title, ROUND(usage_pct, 2) AS usage_pct
FROM job_groups
ORDER BY usage_pct DESC
LIMIT 10;
-- Finding: AI use is concentrated in a few job groups. Computer and Mathematical occupations
-- account for 39.5% of all AI usage, 3.6x more than the next group (Education, 11.0%).
-- Creative/media (9.4%) and Office & Admin Support (7.0%) follow.
-- The top 10 groups make up 90% of usage, so hands-on jobs (construction, transport,
-- food service) barely use AI yet.
-- Takeaway for HR: beyond tech teams, education, creative and admin roles are natural
-- next places to start, because their work is mostly text and information.
-- Note: usage_pct = share of Claude conversations (Anthropic Economic Index), not the share of workers.


-- Q5: Does each job group use AI to augment people or to automate tasks?
SELECT major_title,
       ROUND(augmentation, 2) AS augmentation,
       ROUND(automation, 2) AS automation,
       ROUND(augmentation - automation, 2) AS gap,
       CASE WHEN augmentation > automation THEN 'Augment' ELSE 'Automate' END AS ai_mode
FROM job_groups
ORDER BY usage_pct DESC;
-- Finding: AI is mostly used to augment people, not replace them. 20 of 22 job groups lean
-- toward augmentation (validation, iteration, learning together with AI).
-- The strongest augmenters are people-focused roles: Community & Social Service (+0.40),
-- Healthcare Practitioners (+0.39), Life Sciences (+0.31), Sales (+0.30).
-- Only Production and Protective Service lean toward automation (-0.09 each).
-- Tech (Computer & Math) and Creative/Media are nearly balanced (+0.01), using AI both as a
-- partner and to hand off work.
-- Takeaway for HR: for most roles, AI works as a co-pilot. Train people to work with it
-- rather than planning to replace them.


-- Q6: Where should companies start? (start-here tasks per job group, with top 3 examples)
WITH ranked AS (
    SELECT major_title, task_name, usage_pct, start_here,
           ROW_NUMBER() OVER (PARTITION BY major_code ORDER BY usage_pct DESC) AS rn
    FROM tasks
    WHERE start_here
)
SELECT major_title,
       COUNT(*) AS start_tasks,
       STRING_AGG(task_name, ' | ') FILTER (WHERE rn <= 3) AS top_examples
FROM ranked
GROUP BY major_title
ORDER BY start_tasks DESC;
-- Finding: 1,227 of 3,374 tasks (36%) are good places to start: high AI usage,
-- high augmentation, and more augmentation than automation.
-- They're spread across almost every job group, not just tech:
--   Computer & Math (198), Life Sciences (168), Business & Finance (115),
--   Healthcare Practitioners (109), Education (106).
-- The common thread: analysing data, writing and editing, explaining and advising.
-- These are tasks where AI helps people think faster without taking over the judgement.
-- Takeaway for HR: start with analysis, writing and advisory tasks within existing roles,
-- and train staff to use AI as a co-pilot there first.
-- Caveat: some examples land in unexpected groups (e.g. "data mining" under Office & Admin)
-- because O*NET mixes 2010 and 2019 SOC codes. That's listed as a next step (crosswalk).


-- Q7: How many companies are considering AI but have not started yet? (EU-27, by year)
SELECT year,
       MAX(CASE WHEN indicator = 'considered' THEN value_pct END) AS considered,
       MAX(CASE WHEN indicator = 'using_ai' THEN value_pct END) AS using_ai
FROM eu_adoption
WHERE geo = 'European Union - 27 countries (from 2020)'
  AND size_emp = '10 persons employed or more'
GROUP BY year
ORDER BY year;
-- Finding: In 2025, 20.0% of EU companies use AI and another 11.1% have considered it but not started.
-- The considering group almost doubled since 2023 (6.5% -> 11.1%).
-- So about 1 in 3 companies is now engaged with AI, while about 2 in 3 haven't considered it yet.
-- Takeaway for HR: there's a growing group of "ready but not started" companies,
-- which is exactly who needs a clear "where to start" guide.
-- Note: Eurostat only asked non-users about considering AI (no 2021 data).


-- Q8: Do companies build AI with their own staff? (in-house AI by company size, latest EU year)
SELECT size_emp, value_pct AS own_staff_pct
FROM eu_adoption
WHERE indicator = 'own_employees'
  AND geo = 'European Union - 27 countries (from 2020)'
  AND size_emp <> 'From 10 to 249 persons employed'
  AND year = (SELECT MAX(year) FROM eu_adoption
              WHERE indicator = 'own_employees'
                AND geo = 'European Union - 27 countries (from 2020)')
ORDER BY value_pct DESC;
-- Finding: In 2024, only 2.8% of EU companies built AI with their own employees.
-- Large firms (250+) are far ahead at 13.9%, compared with 4.8% of medium and 2.0% of small firms, a 7x gap.
-- Most companies buy or adapt ready-made AI tools rather than building in-house.
-- Takeaway for HR: smaller firms will rely on upskilling staff to use existing tools,
-- not on hiring AI developers. That makes "augment your people" the realistic path.
-- Note: the EU-27 total for this indicator exists only for 2021 and 2024.

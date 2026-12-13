-- View 1: EU adoption, clean and ready for charts and the map (dashboard page 1)
CREATE OR REPLACE VIEW v_eu_adoption AS
SELECT geo AS country, year, indicator, value_pct,
       CASE size_emp
            WHEN 'From 10 to 49 persons employed' THEN 'Small'
            WHEN 'From 50 to 249 persons employed' THEN 'Medium'
            WHEN '250 persons employed or more' THEN 'Large'
            ELSE 'All' END AS company_size
FROM eu_adoption
WHERE size_emp <> 'From 10 to 249 persons employed';

-- View 2: job groups with usage and AI mode (dashboard page 2)
CREATE OR REPLACE VIEW v_job_groups AS
SELECT major_code, major_title, usage_pct, augmentation, automation,
       augmentation - automation AS gap,
       CASE WHEN augmentation > automation THEN 'Augment' ELSE 'Automate' END AS ai_mode
FROM job_groups;

-- View 3: start-here tasks for the "where to start" table (dashboard page 2)
CREATE OR REPLACE VIEW v_start_here AS
SELECT t.major_title, t.task_name, t.usage_pct, t.augmentation, t.automation
FROM tasks t
WHERE t.start_here;

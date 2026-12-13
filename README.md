# Where Should Companies Start with AI?

**An analysis of EU AI adoption and AI use by job and task, built for HR and hiring managers.**

AI adoption is speeding up, but most companies still don't know where to begin. This project combines official EU business statistics with real-world AI usage data to answer one practical question: **which jobs and tasks are the best places to start using AI, so that it helps employees instead of replacing them?**

![Page 1: EU AI adoption](dashboard/page1_eu_adoption.png)
![Page 2: Where to start](dashboard/page2_where_to_start.png)

---

## Key findings

| # | Question | Finding |
|---|----------|---------|
| 1 | How fast is AI adoption growing in the EU? | Adoption grew from **7.7% (2021) to 20.0% (2025)**, and more than doubled after 2023 alongside generative AI. 4 in 5 companies still don't use AI. |
| 2 | Which countries lead and which lag? | **Denmark leads with 42.0% and Romania lags with 5.2%**, an 8x gap. The Nordic and Benelux countries lead, while Southern and Eastern Europe trail. |
| 3 | Does company size matter? | **55% of large firms use AI vs 17% of small firms**, and the gap is widening. |
| 4 | Which job groups use AI the most? | **Computer & Mathematical jobs account for 39.5% of AI conversations** in the Anthropic data, followed by Education (11.0%), Creative/Media (9.4%) and Office & Admin (7.0%). |
| 5 | Augment or automate? | **20 of 22 job groups use AI mainly to augment people.** Only Production and Protective Service lean towards automation. |
| 6 | Where should companies start? | **1,227 of 3,374 tasks (36%)** are high-usage, high-augmentation "start here" tasks, mostly analysing data, writing and editing, and explaining and advising. |
| 7 | How many companies are considering AI? | **11.1% of EU enterprises considered using AI but haven't started** (up from 6.5% in 2023). |
| 8 | Do companies build AI in-house? | **2.8% of EU enterprises develop AI with their own employees** (large firms 13.9%, small firms 2.0%). |
| 9 | Are heavily used tasks also augmentation tasks? | **Yes: AI usage and augmentation are strongly correlated (Spearman ρ = 0.70).** The more a task is done with AI, the more AI works *with* people rather than instead of them. That explains why 36% of tasks qualify as "start here", well above the ~25% expected if the two were unrelated. |

**Recommendation for HR:** start where AI works as a co-pilot. That means analysis, writing and advisory tasks inside existing roles. Train people to work *with* AI rather than planning to replace them, especially in small and medium firms, which are falling behind. Since very few firms build AI in-house, upskilling staff to use existing tools is the realistic path.

---

## Data

| Source | What it gives | Link |
|--------|---------------|------|
| Eurostat `isoc_eb_ai` | % of EU enterprises using AI, by country, year and company size (2021–2025) | [Eurostat](https://ec.europa.eu/eurostat/databrowser/view/isoc_eb_ai/default/table) |
| Anthropic Economic Index (release 2025-03-27) | Share of AI conversations per O*NET task, and how much each task is augmentation vs automation | [Hugging Face](https://huggingface.co/datasets/Anthropic/EconomicIndex) |
| O*NET task statements + SOC structure | Maps tasks to occupations and job groups | Included in the Economic Index release |

**Definitions**
- **Augmentation** = validation + task iteration + learning (the person stays in control and works with AI)
- **Automation** = directive + feedback loop (AI does the task for the person)
- **Start-here task** = above-median AI usage **and** above-median augmentation **and** augmentation > automation

---

## Method

1. **Explore** (Python, Kaggle notebook): profiled all 7 source files, checked nulls, duplicates and join keys.
2. **Clean** (Python): reshaped the Eurostat data, joined AI usage to O*NET tasks, rolled tasks up to the 22 SOC major job groups, and flagged start-here tasks. Exported 3 clean tables.
3. **Store** (PostgreSQL): loaded the tables into an `ai_workplace` database and shortened the indicator labels.
4. **Analyse** (SQL): 8 queries using filters, CASE pivots, window functions (`RANK`, `ROW_NUMBER`), CTEs, subqueries and `STRING_AGG`.
5. **Serve** (SQL views): 3 views built as a clean layer for the dashboard.
6. **Visualise** (Power BI): a 2-page dashboard covering EU adoption trends, then the job group quadrant and a task explorer with a job group slicer.

**Tools:** Python (pandas), PostgreSQL, pgAdmin, Power BI Desktop, Git

---

## Repository structure

```
data/         cleaned CSVs (eu_adoption, job_groups, tasks)
notebooks/    exploration and cleaning notebook
sql/
  01_schema.sql    tables + indicator cleanup
  02_queries.sql   8 analysis queries with findings
  03_views.sql     views for Power BI
dashboard/    Power BI file (.pbix), PDF export, screenshots
```

## How to run

1. **Python (optional, to rebuild the CSVs):** Python 3.10+ with pandas. Run the notebook in `notebooks/`; it writes the 3 clean CSVs to `data/`.
2. **PostgreSQL:** create a database `ai_workplace` and run the CREATE TABLE part of `sql/01_schema.sql`.
3. **Load the CSVs:** in pgAdmin, right-click each table → Import/Export Data → choose the CSV from `data/`, Header on (for `eu_adoption`, remove `id` on the Columns tab). Or use `\copy` in psql.
4. Run the UPDATE at the end of `01_schema.sql`, then `sql/02_queries.sql` and `sql/03_views.sql`.
5. **Power BI:** open `dashboard/ai_workplace_dashboard.pbix`, go to Transform data → Data source settings, and point it to your `localhost` / `ai_workplace`.

---

## Limitations

- **One assistant's usage, not company deployment.** The task data shows how people use a general-purpose AI assistant, not how companies deploy AI, so it is paired with Eurostat's company-level survey for the adoption side.
- **AI usage ≠ workforce share.** Usage comes from Claude conversations, so it shows where people *use* AI, not how many workers are in each job.
- **SOC code mismatch.** O*NET uses SOC 2010 codes for some occupations and SOC 2019 for others, so a few tasks land in unexpected job groups.
- **Survey gaps.** Eurostat skipped 2022, the "considered AI" question is asked only of non-users, and the EU total for in-house AI exists only for 2021 and 2024.

## Next steps

- Add a SOC 2010 → 2019 crosswalk for exact occupation-level results
- Add Eurostat `isoc_eb_ain2` to break adoption down by AI technology and purpose
- Use the task thinking-fraction data to separate tasks by how much reasoning they need

---

*Built by Manal as a data analytics portfolio project.*

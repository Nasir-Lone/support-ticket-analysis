-- Support Ticket Analysis: SQL queries
-- Database: SQLite, table: tickets

-- 1. Total number of tickets
SELECT COUNT(*) AS total_tickets FROM tickets;

-- 2. Tickets by topic (biggest first)
SELECT topic, COUNT(*) AS ticket_count
FROM tickets
GROUP BY topic
ORDER BY ticket_count DESC;

-- 3. Tickets by deadline result (SLA)
SELECT sla_for_resolution, COUNT(*) AS ticket_count
FROM tickets
GROUP BY sla_for_resolution
ORDER BY ticket_count DESC;

-- 4. Deadline results for finished tickets only (Closed or Resolved)
SELECT sla_for_resolution, COUNT(*) AS ticket_count
FROM tickets
WHERE status IN ('Closed', 'Resolved')
GROUP BY sla_for_resolution;

-- 5. Average satisfaction score by deadline result (NULL scores are skipped)
SELECT sla_for_resolution,
       ROUND(AVG(survey_results), 2) AS avg_score,
       COUNT(survey_results) AS answers
FROM tickets
GROUP BY sla_for_resolution;

-- 6. Percentage of late tickets by priority (finished tickets only)
SELECT priority,
       COUNT(*) AS finished_tickets,
       SUM(CASE WHEN sla_for_resolution = 'SLA Violated' THEN 1 ELSE 0 END) AS late_tickets,
       ROUND(100.0 * SUM(CASE WHEN sla_for_resolution = 'SLA Violated' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late
FROM tickets
WHERE status IN ('Closed', 'Resolved')
GROUP BY priority
ORDER BY pct_late DESC;

-- 7. Percentage of late tickets by topic (finished tickets only)
SELECT topic,
       COUNT(*) AS finished_tickets,
       SUM(CASE WHEN sla_for_resolution = 'SLA Violated' THEN 1 ELSE 0 END) AS late_tickets,
       ROUND(100.0 * SUM(CASE WHEN sla_for_resolution = 'SLA Violated' THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late
FROM tickets
WHERE status IN ('Closed', 'Resolved')
GROUP BY topic
ORDER BY pct_late DESC;

-- 8. Rank topics by number of tickets (window function)
SELECT topic,
       COUNT(*) AS ticket_count,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS topic_rank
FROM tickets
GROUP BY topic
ORDER BY topic_rank;
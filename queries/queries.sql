SELECT DISTINCT channel AS байланыс_арнасы
FROM tickets
ORDER BY channel;

SELECT ticket_id, subject, status, priority_id, created_at
FROM tickets
WHERE priority_id IN (4, 5)
  AND status IN ('Open', 'In Progress', 'Escalated', 'Pending Customer')
ORDER BY priority_id DESC, created_at;

SELECT ticket_id, subject, channel, created_at
FROM tickets
WHERE created_at BETWEEN '2026-10-01' AND '2026-10-31 23:59:59'
  AND subject LIKE '%API%'
ORDER BY created_at;

SELECT company_name, industry, city, tier
FROM companies
WHERE city IN ('Алматы', 'Астана')
  AND tier = 'Enterprise'
ORDER BY company_name;

SELECT full_name, role_level, department_id, hired_at
FROM agents
WHERE is_active = TRUE
  AND role_level NOT IN ('L1')
ORDER BY role_level, hired_at;

SELECT ticket_id, channel, status, created_at
FROM tickets
WHERE (channel = 'Email' OR channel = 'Web Portal')
  AND NOT status IN ('Resolved', 'Closed')
  AND created_at < '2026-11-20'
ORDER BY created_at;

SELECT ticket_id, rating, comment, submitted_at
FROM feedback
WHERE rating BETWEEN 1 AND 2
  AND comment IS NOT NULL
ORDER BY submitted_at DESC;

SELECT ticket_id, subject, channel, created_at
FROM tickets
WHERE first_response_at IS NULL
ORDER BY created_at;

SELECT ticket_id AS тикет, subject AS тақырып, status AS статус, created_at AS құрылған_уақыты
FROM tickets
ORDER BY created_at DESC
LIMIT 10;

SELECT COUNT(*)                                             AS барлық_тикет,
       COUNT(*) FILTER (WHERE status IN ('Resolved', 'Closed')) AS шешілген,
       COUNT(*) FILTER (WHERE status NOT IN ('Resolved', 'Closed')) AS шешілмеген
FROM tickets;

SELECT ROUND(AVG(EXTRACT(EPOCH FROM (first_response_at - created_at)) / 60), 1) AS орташа_frt_мин,
       ROUND(MIN(EXTRACT(EPOCH FROM (first_response_at - created_at)) / 60), 1) AS ең_жылдам_мин,
       ROUND(MAX(EXTRACT(EPOCH FROM (first_response_at - created_at)) / 60), 1) AS ең_баяу_мин
FROM tickets
WHERE first_response_at IS NOT NULL;

SELECT COUNT(*) AS шешілген_тикет,
       ROUND(AVG(EXTRACT(EPOCH FROM (r.resolved_at - t.created_at)) / 3600), 1) AS орташа_шешу_сағат
FROM tickets t
JOIN ticket_resolutions r ON r.ticket_id = t.ticket_id;

SELECT COUNT(*)              AS бағалар_саны,
       ROUND(AVG(rating), 2) AS орташа_баға,
       MIN(rating)           AS ең_төмен,
       MAX(rating)           AS ең_жоғары
FROM feedback;

SELECT COUNT(DISTINCT ticket_id) AS эскалацияланған_тикет,
       ROUND(100.0 * COUNT(DISTINCT ticket_id) / (SELECT COUNT(*) FROM tickets), 1) AS үлесі_пайыз
FROM escalation_history;

SELECT SUM(s.first_response_target_min)            AS жоспарлы_frt_минут_барлығы,
       ROUND(SUM(s.first_response_target_min) / 60.0) AS жоспарлы_frt_сағат
FROM tickets t
JOIN service_level_agreements s ON s.sla_id = t.sla_id;

SELECT c.category_name, COUNT(*) AS тикет_саны
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
WHERE t.created_at >= '2026-09-01'
GROUP BY c.category_name
HAVING COUNT(*) > 30
ORDER BY тикет_саны DESC;

SELECT d.department_name,
       COUNT(*) AS тикет,
       ROUND(AVG(EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60)) AS орташа_frt_мин
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
JOIN departments d       ON d.department_id = c.department_id
WHERE t.first_response_at IS NOT NULL
GROUP BY d.department_name
HAVING AVG(EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60) > 240
ORDER BY орташа_frt_мин DESC;

SELECT co.company_name, co.tier, COUNT(t.ticket_id) AS тикет_саны
FROM companies co
JOIN customers cu ON cu.company_id = co.company_id
JOIN tickets t    ON t.customer_id = cu.customer_id
WHERE co.tier IN ('Enterprise', 'Standard')
GROUP BY co.company_name, co.tier
HAVING COUNT(t.ticket_id) > 40
ORDER BY тикет_саны DESC;

SELECT a.full_name, a.role_level, COUNT(f.feedback_id) AS бағалар, ROUND(AVG(f.rating), 2) AS орташа_баға
FROM agents a
JOIN ticket_resolutions r ON r.resolved_by_agent_id = a.agent_id
JOIN feedback f           ON f.ticket_id = r.ticket_id
WHERE a.is_active = TRUE
GROUP BY a.full_name, a.role_level
HAVING COUNT(f.feedback_id) >= 3 AND AVG(f.rating) < 3.5
ORDER BY орташа_баға;

SELECT t.channel,
       COUNT(*) AS тикет,
       ROUND(100.0 * SUM(CASE WHEN t.first_response_at - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
                              THEN 1 ELSE 0 END) / COUNT(*), 1) AS frt_бұзылу_пайыз
FROM tickets t
JOIN service_level_agreements s ON s.sla_id = t.sla_id
WHERE t.first_response_at IS NOT NULL
GROUP BY t.channel
HAVING 100.0 * SUM(CASE WHEN t.first_response_at - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
                        THEN 1 ELSE 0 END) / COUNT(*) > 30
ORDER BY frt_бұзылу_пайыз DESC;

SELECT cu.full_name, co.company_name, COUNT(*) AS тикет_саны
FROM tickets t
JOIN customers cu ON cu.customer_id = t.customer_id
JOIN companies co ON co.company_id = cu.company_id
WHERE t.created_at >= '2026-09-15'
GROUP BY cu.full_name, co.company_name
HAVING COUNT(*) >= 8
ORDER BY тикет_саны DESC;

SELECT t.ticket_id, t.subject, cu.full_name AS клиент, co.company_name AS компания,
       co.tier AS тариф, p.priority_name AS басымдық
FROM tickets t
INNER JOIN customers cu  ON cu.customer_id = t.customer_id
INNER JOIN companies co  ON co.company_id = cu.company_id
INNER JOIN priorities p  ON p.priority_id = t.priority_id
WHERE t.status = 'Escalated'
ORDER BY p.severity_rank DESC, t.created_at;

SELECT t.ticket_id, t.status, a.full_name AS оператор, a.role_level, d.department_name AS бөлім,
       c.category_name AS санат
FROM tickets t
INNER JOIN ticket_assignments ta ON ta.ticket_id = t.ticket_id AND ta.is_primary AND ta.unassigned_at IS NULL
INNER JOIN agents a              ON a.agent_id = ta.agent_id
INNER JOIN departments d         ON d.department_id = a.department_id
INNER JOIN ticket_categories c   ON c.category_id = t.category_id
WHERE t.status IN ('In Progress', 'Pending Customer')
ORDER BY d.department_name, t.ticket_id;

SELECT a.full_name, a.role_level, a.is_active, COUNT(r.resolution_id) AS шешкен_тикет
FROM agents a
LEFT JOIN ticket_resolutions r ON r.resolved_by_agent_id = a.agent_id
GROUP BY a.agent_id, a.full_name, a.role_level, a.is_active
ORDER BY шешкен_тикет;

SELECT t.ticket_id, t.subject, r.resolved_at
FROM tickets t
JOIN ticket_resolutions r ON r.ticket_id = t.ticket_id
LEFT JOIN feedback f      ON f.ticket_id = t.ticket_id
WHERE f.feedback_id IS NULL
ORDER BY r.resolved_at DESC
LIMIT 20;

SELECT c.category_name, COUNT(t.ticket_id) AS қарашадағы_тикет
FROM tickets t
RIGHT JOIN ticket_categories c
       ON c.category_id = t.category_id AND t.created_at >= '2026-11-01'
GROUP BY c.category_name
ORDER BY қарашадағы_тикет DESC;

SELECT d.department_name AS бөлім, c.category_name AS санат
FROM departments d
FULL OUTER JOIN ticket_categories c ON c.department_id = d.department_id
ORDER BY d.department_name, c.category_name;

SELECT e.ticket_id, fa.full_name AS кімнен, fa.role_level AS кімнен_деңгей,
       ta.full_name AS кімге, ta.role_level AS кімге_деңгей, e.reason AS себебі, e.escalated_at
FROM escalation_history e
JOIN agents fa ON fa.agent_id = e.from_agent_id
JOIN agents ta ON ta.agent_id = e.to_agent_id
ORDER BY e.escalated_at DESC;

SELECT h.changed_at AS уақыты, 'Статус' AS оқиға_түрі,
       COALESCE(h.old_status, '—') || ' → ' || h.new_status AS мазмұны
FROM ticket_status_history h
WHERE h.ticket_id = 25
UNION ALL
SELECT m.sent_at, 'Хабарлама (' || m.sender_type || ')', m.message_body
FROM ticket_messages m
WHERE m.ticket_id = 25
ORDER BY уақыты;

SELECT cu.full_name, cu.phone FROM customers cu JOIN tickets t ON t.customer_id = cu.customer_id WHERE t.channel = 'Phone'
UNION
SELECT cu.full_name, cu.phone FROM customers cu JOIN tickets t ON t.customer_id = cu.customer_id WHERE t.channel = 'Chat'
ORDER BY full_name;

SELECT CASE
           WHEN first_response_at IS NULL                       THEN '4. Жауап жоқ'
           WHEN first_response_at - created_at <= INTERVAL '1 hour'  THEN '1. Жылдам (≤1 сағ)'
           WHEN first_response_at - created_at <= INTERVAL '8 hours' THEN '2. Қалыпты (1–8 сағ)'
           ELSE '3. Кеш (>8 сағ)'
       END AS frt_сегменті,
       COUNT(*) AS тикет_саны
FROM tickets
GROUP BY 1
ORDER BY 1;

SELECT t.ticket_id, p.priority_name, t.status,
       CASE
           WHEN t.first_response_at IS NULL AND TIMESTAMP '2026-11-26' - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
                THEN 'Мерзімі өтті (жауап жоқ)'
           WHEN t.first_response_at IS NULL THEN 'Күтуде'
           WHEN t.first_response_at - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
                THEN 'Бұзылды'
           ELSE 'Сақталды'
       END AS frt_sla,
       CASE
           WHEN r.resolved_at IS NULL AND TIMESTAMP '2026-11-26' - t.created_at > s.resolution_target_min * INTERVAL '1 minute'
                THEN 'Мерзімі өтті (шешілмеген)'
           WHEN r.resolved_at IS NULL THEN 'Жұмыста'
           WHEN r.resolved_at - t.created_at > s.resolution_target_min * INTERVAL '1 minute'
                THEN 'Бұзылды'
           ELSE 'Сақталды'
       END AS шешу_sla
FROM tickets t
JOIN service_level_agreements s ON s.sla_id = t.sla_id
JOIN priorities p               ON p.priority_id = t.priority_id
LEFT JOIN ticket_resolutions r  ON r.ticket_id = t.ticket_id
ORDER BY t.ticket_id;

SELECT co.company_name, co.tier, COUNT(t.ticket_id) AS тикет_саны,
       CASE
           WHEN COUNT(t.ticket_id) >= 50 THEN 'Өте белсенді'
           WHEN COUNT(t.ticket_id) >= 20 THEN 'Белсенді'
           ELSE 'Сирек жүгінеді'
       END AS сегмент
FROM companies co
LEFT JOIN customers cu ON cu.company_id = co.company_id
LEFT JOIN tickets t    ON t.customer_id = cu.customer_id
GROUP BY co.company_name, co.tier
ORDER BY тикет_саны DESC;

SELECT a.full_name, a.role_level,
       COALESCE(k.шешкені, 0)   AS шешкені,
       k.орташа_баға,
       CASE
           WHEN k.шешкені >= 20 AND k.орташа_баға >= 4.2 THEN 'A — жоғары бонус'
           WHEN k.шешкені >= 15 AND k.орташа_баға >= 3.8 THEN 'B — стандартты бонус'
           WHEN k.орташа_баға < 3 THEN 'D — оқыту жоспары'
           ELSE 'C — бонуссыз'
       END AS бонус_санаты
FROM agents a
LEFT JOIN (
    SELECT r.resolved_by_agent_id AS agent_id,
           COUNT(*)               AS шешкені,
           ROUND(AVG(f.rating), 2) AS орташа_баға
    FROM ticket_resolutions r
    LEFT JOIN feedback f ON f.ticket_id = r.ticket_id
    GROUP BY r.resolved_by_agent_id
) k ON k.agent_id = a.agent_id
WHERE a.is_active
ORDER BY бонус_санаты, шешкені DESC;

SELECT CASE
           WHEN EXTRACT(ISODOW FROM created_at) IN (6, 7) THEN 'Демалыс күні'
           WHEN EXTRACT(HOUR FROM created_at) < 9 OR EXTRACT(HOUR FROM created_at) >= 18 THEN 'Жұмыс күні, жұмыстан тыс'
           ELSE 'Жұмыс уақыты'
       END AS түскен_уақыты,
       COUNT(*) AS тикет_саны,
       ROUND(AVG(EXTRACT(EPOCH FROM (first_response_at - created_at)) / 60)) AS орташа_frt_мин
FROM tickets
GROUP BY 1
ORDER BY тикет_саны DESC;

SELECT d.department_name,
       COUNT(*) AS жауап_берілген,
       ROUND(AVG(EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60)) AS орташа_frt_мин,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60)::numeric) AS медиана_frt_мин
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
JOIN departments d       ON d.department_id = c.department_id
WHERE t.first_response_at IS NOT NULL
GROUP BY d.department_name
ORDER BY орташа_frt_мин DESC;

SELECT p.priority_name,
       COUNT(*) AS шешілген,
       ROUND(AVG(EXTRACT(EPOCH FROM (r.resolved_at - t.created_at)) / 3600), 1) AS нақты_орташа_сағат,
       ROUND(AVG(s.resolution_target_min) / 60.0, 1)                         AS sla_мақсат_сағат
FROM tickets t
JOIN ticket_resolutions r       ON r.ticket_id = t.ticket_id
JOIN priorities p               ON p.priority_id = t.priority_id
JOIN service_level_agreements s ON s.sla_id = t.sla_id
GROUP BY p.priority_name, p.severity_rank
ORDER BY p.severity_rank;

WITH sla_check AS (
    SELECT t.ticket_id, co.tier,
           (COALESCE(t.first_response_at, TIMESTAMP '2026-11-26') - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
            OR COALESCE(r.resolved_at, TIMESTAMP '2026-11-26') - t.created_at > s.resolution_target_min * INTERVAL '1 minute') AS бұзылды
    FROM tickets t
    JOIN service_level_agreements s ON s.sla_id = t.sla_id
    JOIN customers cu               ON cu.customer_id = t.customer_id
    JOIN companies co               ON co.company_id = cu.company_id
    LEFT JOIN ticket_resolutions r  ON r.ticket_id = t.ticket_id
)
SELECT COALESCE(tier, 'БАРЛЫҒЫ') AS тариф,
       COUNT(*) AS тикет,
       SUM(CASE WHEN бұзылды THEN 1 ELSE 0 END) AS sla_бұзылған,
       ROUND(100.0 * SUM(CASE WHEN бұзылды THEN 1 ELSE 0 END) / COUNT(*), 1) AS бұзылу_пайыз
FROM sla_check
GROUP BY ROLLUP (tier)
ORDER BY GROUPING(tier), tier;

WITH res AS (
    SELECT resolved_by_agent_id AS agent_id, COUNT(*) AS шешкені
    FROM ticket_resolutions GROUP BY resolved_by_agent_id
), csat AS (
    SELECT r.resolved_by_agent_id AS agent_id, ROUND(AVG(f.rating), 2) AS орташа_баға, COUNT(*) AS бағалар
    FROM feedback f JOIN ticket_resolutions r ON r.ticket_id = f.ticket_id
    GROUP BY r.resolved_by_agent_id
), frt AS (
    SELECT ta.agent_id, ROUND(AVG(EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60)) AS орташа_frt_мин
    FROM ticket_assignments ta JOIN tickets t ON t.ticket_id = ta.ticket_id
    WHERE ta.is_primary AND ta.unassigned_at IS NULL AND t.first_response_at IS NOT NULL
    GROUP BY ta.agent_id
)
SELECT RANK() OVER (ORDER BY c.орташа_баға DESC NULLS LAST, r.шешкені DESC) AS орны,
       a.full_name, d.department_name, a.role_level,
       COALESCE(r.шешкені, 0) AS шешкені, c.орташа_баға, c.бағалар, f.орташа_frt_мин
FROM agents a
JOIN departments d ON d.department_id = a.department_id
LEFT JOIN res r  ON r.agent_id = a.agent_id
LEFT JOIN csat c ON c.agent_id = a.agent_id
LEFT JOIN frt f  ON f.agent_id = a.agent_id
WHERE a.is_active AND c.бағалар >= 3
ORDER BY орны;

SELECT TO_CHAR(DATE_TRUNC('month', t.created_at), 'YYYY-MM') AS ай,
       COUNT(*) AS тикет,
       ROUND(AVG(EXTRACT(EPOCH FROM (t.first_response_at - t.created_at)) / 60)) AS орташа_frt_мин,
       ROUND(100.0 * AVG(CASE WHEN t.first_response_at - t.created_at > s.first_response_target_min * INTERVAL '1 minute'
                              THEN 1 ELSE 0 END), 1) AS frt_бұзылу_пайыз
FROM tickets t
JOIN service_level_agreements s ON s.sla_id = t.sla_id
GROUP BY 1
ORDER BY 1;

SELECT root_cause AS түпкі_себеп,
       COUNT(*) AS саны,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS үлесі_пайыз
FROM ticket_resolutions
GROUP BY root_cause
ORDER BY саны DESC;

SELECT d.department_name,
       COALESCE(tk.тикет, 0) AS қарашадағы_тикет,
       ag.белсенді_оператор,
       ROUND(COALESCE(tk.тикет, 0)::numeric / NULLIF(ag.белсенді_оператор, 0), 1) AS бір_операторға
FROM departments d
LEFT JOIN (
    SELECT c.department_id, COUNT(*) AS тикет
    FROM tickets t JOIN ticket_categories c ON c.category_id = t.category_id
    WHERE t.created_at >= '2026-11-01'
    GROUP BY c.department_id
) tk ON tk.department_id = d.department_id
LEFT JOIN (
    SELECT department_id, COUNT(*) AS белсенді_оператор
    FROM agents WHERE is_active GROUP BY department_id
) ag ON ag.department_id = d.department_id
WHERE tk.тикет IS NOT NULL
ORDER BY бір_операторға DESC;

SELECT TO_CHAR(DATE_TRUNC('week', t.created_at), 'YYYY-MM-DD') AS апта_басы,
       COUNT(*) AS құлау_тикеттері
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
WHERE c.category_name = 'Мобильді қосымша құлауы'
GROUP BY 1
ORDER BY 1;

ALTER TABLE tickets ADD COLUMN is_sla_breached BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE tickets t
SET is_sla_breached = TRUE
FROM service_level_agreements s
WHERE s.sla_id = t.sla_id
  AND COALESCE(t.first_response_at, TIMESTAMP '2026-11-26') - t.created_at > s.first_response_target_min * INTERVAL '1 minute';

SELECT is_sla_breached, COUNT(*) FROM tickets GROUP BY is_sla_breached;

ALTER TABLE agents ADD COLUMN bonus_points INT NOT NULL DEFAULT 0 CHECK (bonus_points >= 0);

UPDATE agents a
SET bonus_points = 10 * (SELECT COUNT(*) FROM ticket_resolutions r WHERE r.resolved_by_agent_id = a.agent_id)
                 +  5 * (SELECT COUNT(*) FROM ticket_resolutions r JOIN feedback f ON f.ticket_id = r.ticket_id
                         WHERE r.resolved_by_agent_id = a.agent_id AND f.rating = 5)
WHERE a.is_active;

SELECT full_name, bonus_points FROM agents ORDER BY bonus_points DESC LIMIT 5;

BEGIN;

CREATE TABLE ticket_messages_backup AS
SELECT m.*
FROM ticket_messages m
JOIN tickets t ON t.ticket_id = m.ticket_id
WHERE m.sender_type = 'System'
  AND m.message_body LIKE 'Автоматты хабарлама:%'
  AND t.status = 'Closed';

DELETE FROM ticket_messages
WHERE message_id IN (SELECT message_id FROM ticket_messages_backup);

SELECT (SELECT COUNT(*) FROM ticket_messages_backup) AS көшірмеде,
       (SELECT COUNT(*) FROM ticket_messages m
         WHERE m.message_id IN (SELECT message_id FROM ticket_messages_backup)) AS кестеде_қалғаны;

COMMIT;

DROP TABLE IF EXISTS ticket_messages_backup;

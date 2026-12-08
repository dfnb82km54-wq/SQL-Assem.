
-- 1. Тикеттерде қолданылатын байланыс арналарын қайталанбай шығару.
SELECT DISTINCT channel AS байланыс_арнасы
FROM tickets
ORDER BY channel;

-- 2. 4 және 5 басымдықтағы, көрсетілген статустары бар тикеттерді шығару.
SELECT ticket_id, subject, status, priority_id, created_at
FROM tickets
WHERE priority_id IN (4, 5)
AND status IN ('Open', 'In Progress', 'Escalated', 'Pending Customer')
ORDER BY priority_id DESC, created_at;

-- 3. 2026 жылдың қазан айында тақырыбында API сөзі кездесетін тикеттерді шығару.
SELECT ticket_id, subject, channel, created_at
FROM tickets
WHERE created_at BETWEEN '2026-10-01' AND '2026-10-31 23:59:59'
AND subject LIKE '%API%'
ORDER BY created_at;

-- 4. Алматы мен Астанада орналасқан Enterprise компанияларын шығару.
SELECT company_name, industry, city, tier
FROM companies
WHERE city IN ('Алматы', 'Астана')
AND tier = 'Enterprise'
ORDER BY company_name;

-- 5. Белсенді операторлардың ішінен L1 деңгейіне жатпайтындарын шығару.
SELECT full_name, role_level, department_id, hired_at
FROM agents
WHERE is_active = TRUE
AND role_level <> 'L1'
ORDER BY role_level, hired_at;

-- 6. Email және Web Portal арқылы келген, шешілмеген тикеттерді шығару.
SELECT ticket_id, channel, status, created_at
FROM tickets
WHERE channel IN ('Email', 'Web Portal')
AND status NOT IN ('Resolved', 'Closed')
AND created_at < '2026-11-20'
ORDER BY created_at;

-- 7. 1 және 2 баға алған, пікірі бос емес кері байланыстарды шығару.
SELECT ticket_id, rating, comment, submitted_at
FROM feedback
WHERE rating IN (1, 2)
AND comment IS NOT NULL
ORDER BY submitted_at DESC;

-- 8. Әлі бірінші жауап берілмеген тикеттерді шығару.
SELECT ticket_id, subject, channel, created_at
FROM tickets
WHERE first_response_at IS NULL
ORDER BY created_at;

-- 9. Соңғы құрылған 10 тикетті шығару.
SELECT ticket_id AS тикет,
       subject AS тақырып,
       status AS статус,
       created_at AS құрылған_уақыты
FROM tickets
ORDER BY created_at DESC
LIMIT 10;


-- 10. Клиенттердің бағалары бойынша жалпы санын, орташа, ең төмен және ең жоғары бағасын есептеу.
SELECT COUNT(*) AS бағалар_саны,
       AVG(rating) AS орташа_баға,
       MIN(rating) AS ең_төмен,
       MAX(rating) AS ең_жоғары
FROM feedback;

-- 11. Эскалацияға жіберілген қайталанбайтын тикеттер санын есептеу.
SELECT COUNT(DISTINCT ticket_id) AS эскалацияланған_тикет
FROM escalation_history;



-- 12. 2026 жылдың қыркүйегінен бастап әр санатқа түскен тикеттер санын есептеп, 30-дан көп санаттарды шығару.
SELECT c.category_name,
       COUNT(*) AS тикет_саны
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
WHERE t.created_at >= '2026-09-01'
GROUP BY c.category_name
HAVING COUNT(*) > 30
ORDER BY тикет_саны DESC;



-- 13. Enterprise және Standard компанияларының тикеттер санын есептеп, 40-тан көп тикеті барларын шығару.
SELECT co.company_name,
       co.tier,
       COUNT(t.ticket_id) AS тикет_саны
FROM companies co
JOIN customers cu ON cu.company_id = co.company_id
JOIN tickets t ON t.customer_id = cu.customer_id
WHERE co.tier IN ('Enterprise', 'Standard')
GROUP BY co.company_name, co.tier
HAVING COUNT(t.ticket_id) > 40
ORDER BY тикет_саны DESC;

-- 14. Белсенді операторлардың бағаларын есептеп, кемінде 3 баға алған және орташа бағасы 3.5-тен төмен операторларды шығару.
SELECT a.full_name,
       a.role_level,
       COUNT(f.feedback_id) AS бағалар,
       AVG(f.rating) AS орташа_баға
FROM agents a
JOIN ticket_resolutions r ON r.resolved_by_agent_id = a.agent_id
JOIN feedback f ON f.ticket_id = r.ticket_id
WHERE a.is_active = TRUE
GROUP BY a.full_name, a.role_level
HAVING COUNT(f.feedback_id) >= 3
AND AVG(f.rating) < 3.5
ORDER BY орташа_баға;


-- 15. Әр клиент пен компания бойынша тикеттер санын есептеп, кемінде 8 тикеті бар клиенттерді шығару.
SELECT cu.full_name,
       co.company_name,
       COUNT(*) AS тикет_саны
FROM tickets t
JOIN customers cu ON cu.customer_id = t.customer_id
JOIN companies co ON co.company_id = cu.company_id
WHERE t.created_at >= '2026-09-15'
GROUP BY cu.full_name, co.company_name
HAVING COUNT(*) >= 8
ORDER BY тикет_саны DESC;


-- 16. Эскалацияланған тикеттердің клиентін, компаниясын, тарифін және басымдығын шығару.
SELECT t.ticket_id,
       t.subject,
       cu.full_name AS клиент,
       co.company_name AS компания,
       co.tier AS тариф,
       p.priority_name AS басымдық
FROM tickets t
JOIN customers cu ON cu.customer_id = t.customer_id
JOIN companies co ON co.company_id = cu.company_id
JOIN priorities p ON p.priority_id = t.priority_id
WHERE t.status = 'Escalated'
ORDER BY p.severity_rank DESC, t.created_at;

-- 17. Жұмыс үстіндегі және клиент жауабын күтіп тұрған тикеттердің операторын, бөлімін және санатын шығару.
SELECT t.ticket_id,
       t.status,
       a.full_name AS оператор,
       a.role_level,
       d.department_name AS бөлім,
       c.category_name AS санат
FROM tickets t
JOIN ticket_assignments ta ON ta.ticket_id = t.ticket_id
JOIN agents a ON a.agent_id = ta.agent_id
JOIN departments d ON d.department_id = a.department_id
JOIN ticket_categories c ON c.category_id = t.category_id
WHERE ta.is_primary = TRUE
AND ta.unassigned_at IS NULL
AND t.status IN ('In Progress', 'Pending Customer')
ORDER BY d.department_name, t.ticket_id;

-- 18. Әр оператордың деңгейін, белсенділігін және шешкен тикеттерінің санын шығару.
SELECT a.full_name,
       a.role_level,
       a.is_active,
       COUNT(r.resolution_id) AS шешкен_тикет
FROM agents a
LEFT JOIN ticket_resolutions r ON r.resolved_by_agent_id = a.agent_id
GROUP BY a.agent_id, a.full_name, a.role_level, a.is_active
ORDER BY шешкен_тикет;

-- 19. Шешілген, бірақ клиенттен кері байланыс түспеген соңғы 20 тикетті шығару.
SELECT t.ticket_id,
       t.subject,
       r.resolved_at
FROM tickets t
JOIN ticket_resolutions r ON r.ticket_id = t.ticket_id
LEFT JOIN feedback f ON f.ticket_id = t.ticket_id
WHERE f.feedback_id IS NULL
ORDER BY r.resolved_at DESC
LIMIT 20;

-- 20. Барлық санаттарды және әр санатқа қараша айында түскен тикеттер санын шығару.
SELECT c.category_name,
       COUNT(t.ticket_id) AS қарашадағы_тикет
FROM tickets t
RIGHT JOIN ticket_categories c
ON c.category_id = t.category_id
AND t.created_at >= '2026-11-01'
GROUP BY c.category_name
ORDER BY қарашадағы_тикет DESC;

-- 21. Барлық бөлімдер мен санаттарды байланыстырып, қай бөлімде қандай санат бар екенін шығару.
SELECT d.department_name AS бөлім,
       c.category_name AS санат
FROM departments d
FULL OUTER JOIN ticket_categories c
ON c.department_id = d.department_id
ORDER BY d.department_name, c.category_name;

-- 22. Тикетті бір оператордан екінші операторға жіберу тарихын және себебін шығару.
SELECT e.ticket_id,
       fa.full_name AS кімнен,
       fa.role_level AS кімнен_деңгей,
       ta.full_name AS кімге,
       ta.role_level AS кімге_деңгей,
       e.reason AS себебі,
       e.escalated_at
FROM escalation_history e
JOIN agents fa ON fa.agent_id = e.from_agent_id
JOIN agents ta ON ta.agent_id = e.to_agent_id
ORDER BY e.escalated_at DESC;



-- 23. Телефон және чат арқылы хабарласқан клиенттердің аты-жөні мен телефон нөмірін шығару.
SELECT DISTINCT cu.full_name,
       cu.phone
FROM customers cu
JOIN tickets t ON t.customer_id = cu.customer_id
WHERE t.channel IN ('Phone', 'Chat')
ORDER BY cu.full_name;




-- 24. Белсенді операторлардың шешкен тикеттерін, орташа бағасын және алған бағаларының санын шығару.
SELECT a.full_name,
       d.department_name,
       a.role_level,
       COUNT(r.resolution_id) AS шешкені,
       AVG(f.rating) AS орташа_баға,
       COUNT(f.feedback_id) AS бағалар
FROM agents a
JOIN departments d ON d.department_id = a.department_id
LEFT JOIN ticket_resolutions r ON r.resolved_by_agent_id = a.agent_id
LEFT JOIN feedback f ON f.ticket_id = r.ticket_id
WHERE a.is_active = TRUE
GROUP BY a.agent_id, a.full_name, d.department_name, a.role_level
HAVING COUNT(f.feedback_id) >= 3
ORDER BY орташа_баға DESC;


-- 25. Тикеттердің шешілу себептерін санап, ең жиі кездесетін себептерді анықтау.
SELECT root_cause AS түпкі_себеп,
       COUNT(*) AS саны
FROM ticket_resolutions
GROUP BY root_cause
ORDER BY саны DESC;


-- 26. Мобильді қосымшаның істен шығуына байланысты тикеттерді апта бойынша санау.
SELECT TO_CHAR(DATE_TRUNC('week', t.created_at), 'YYYY-MM-DD') AS апта_басы,
       COUNT(*) AS құлау_тикеттері
FROM tickets t
JOIN ticket_categories c ON c.category_id = t.category_id
WHERE c.category_name = 'Мобильді қосымша құлауы'
GROUP BY 1
ORDER BY 1;

-- 27. Тикеттер кестесіне SLA мерзімі бұзылғанын көрсететін жаңа баған қосу.
ALTER TABLE tickets
ADD COLUMN is_sla_breached BOOLEAN NOT NULL DEFAULT FALSE;


-- 28. SLA бұзылған және бұзылмаған тикеттердің санын есептеу.
SELECT is_sla_breached,
       COUNT(*)
FROM tickets
GROUP BY is_sla_breached;


--29 Транзакциядағы өзгерістерді сақтау.
COMMIT;

-- 30. Уақытша көшірме кестесін жою.
DROP TABLE IF EXISTS ticket_messages_backup;

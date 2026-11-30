# CASE 24 — Customer Support Management System (колл-центр)

SQL және деректер қорын басқару пәні бойынша қорытынды жоба.
ДҚБЖ: PostgreSQL 18. Деректер кезеңі: 2026-09-01 — 2026-11-25.

## Жоба құрылымы

```
customer-support-analytics/
├── README.md
├── docs/
│   ├── Technical_Documentation.pdf / .docx — №1 Техникалық құжаттама
│   ├── ERD_diagram.pdf               — №2 ER-диаграмма (pgAdmin)
│   └── Final_Business_Report.pdf / .docx   — №7 Қорытынды бизнес-есеп
├── database/
│   ├── 01_create_tables.sql          — №3 Кестелер құрылымы (15 кесте, DDL)
│   └── 02_insert_data.sql            — №4 Тест деректері (INSERT INTO)
├── queries/
│   └── queries.sql                   — №5 Барлық аналитикалық сұраулар
├── screenshots/
│   └── Execution_Screenshots.pdf     — №6 Сұраулардың скриншоттары
└── presentation/                     — №8 Қорғауға арналған презентация
```

## Іске қосу реті (pgAdmin)

1. `CREATE DATABASE customer_support;`
2. `customer_support` базасында Query Tool ашып, `database/01_create_tables.sql` орындау (F5).
3. `database/02_insert_data.sql` орындау (F5).
4. `queries/queries.sql` ішіндегі сұрауларды бір-бірлеп орындау.
   Соңғы бөлім (ALTER, UPDATE, DELETE, DROP) деректерді өзгертеді — оны ең соңында орындау керек.

## Деректер көлемі

companies 20, customers 160, departments 8, agents 29, priorities 5,
ticket_categories 15, service_level_agreements 15, working_hours 56,
tickets 620, ticket_assignments 796, ticket_messages 2591,
ticket_status_history 2395, ticket_resolutions 484, escalation_history 83, feedback 162.

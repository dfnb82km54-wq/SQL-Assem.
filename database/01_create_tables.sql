DROP TABLE IF EXISTS feedback, escalation_history, ticket_resolutions, ticket_status_history,
    ticket_messages, ticket_assignments, tickets, service_level_agreements, ticket_categories,
    priorities, working_hours, agents, departments, customers, companies CASCADE;

CREATE TABLE companies (
    company_id    SERIAL       PRIMARY KEY,
    company_name  VARCHAR(120) NOT NULL UNIQUE,
    industry      VARCHAR(60)  NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    tier          VARCHAR(20)  NOT NULL DEFAULT 'Standard'
                  CHECK (tier IN ('Basic', 'Standard', 'Enterprise')),
    contract_date DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE customers (
    customer_id   SERIAL       PRIMARY KEY,
    company_id    INT          NOT NULL REFERENCES companies(company_id),
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    position      VARCHAR(60),
    registered_at DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE departments (
    department_id   SERIAL       PRIMARY KEY,
    department_name VARCHAR(80)  NOT NULL UNIQUE,
    description     TEXT,
    email           VARCHAR(120) NOT NULL UNIQUE,
    is_24_7         BOOLEAN      NOT NULL DEFAULT FALSE
);

CREATE TABLE agents (
    agent_id      SERIAL       PRIMARY KEY,
    department_id INT          NOT NULL REFERENCES departments(department_id),
    full_name     VARCHAR(120) NOT NULL,
    email         VARCHAR(120) NOT NULL UNIQUE,
    role_level    VARCHAR(10)  NOT NULL DEFAULT 'L1'
                  CHECK (role_level IN ('L1', 'L2', 'L3', 'Lead')),
    hired_at      DATE         NOT NULL,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE working_hours (
    working_hour_id SERIAL   PRIMARY KEY,
    department_id   INT      NOT NULL REFERENCES departments(department_id) ON DELETE CASCADE,
    day_of_week     SMALLINT NOT NULL CHECK (day_of_week BETWEEN 1 AND 7),
    is_working_day  BOOLEAN  NOT NULL DEFAULT TRUE,
    start_time      TIME,
    end_time        TIME,
    UNIQUE (department_id, day_of_week),
    CHECK ((is_working_day AND start_time IS NOT NULL AND end_time > start_time)
        OR (NOT is_working_day AND start_time IS NULL AND end_time IS NULL))
);

CREATE TABLE priorities (
    priority_id   SERIAL      PRIMARY KEY,
    priority_name VARCHAR(30) NOT NULL UNIQUE,
    severity_rank SMALLINT    NOT NULL UNIQUE CHECK (severity_rank BETWEEN 1 AND 5),
    description   TEXT,
    color_code    CHAR(7)     NOT NULL DEFAULT '#808080'
);

CREATE TABLE ticket_categories (
    category_id   SERIAL       PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    department_id INT          NOT NULL REFERENCES departments(department_id),
    description   TEXT,
    is_active     BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE service_level_agreements (
    sla_id                    SERIAL      PRIMARY KEY,
    priority_id               INT         NOT NULL REFERENCES priorities(priority_id),
    company_tier              VARCHAR(20) NOT NULL
                              CHECK (company_tier IN ('Basic', 'Standard', 'Enterprise')),
    first_response_target_min INT         NOT NULL CHECK (first_response_target_min > 0),
    resolution_target_min     INT         NOT NULL CHECK (resolution_target_min > 0),
    is_active                 BOOLEAN     NOT NULL DEFAULT TRUE,
    UNIQUE (priority_id, company_tier),
    CHECK (resolution_target_min > first_response_target_min)
);

CREATE TABLE tickets (
    ticket_id         SERIAL       PRIMARY KEY,
    customer_id       INT          NOT NULL REFERENCES customers(customer_id),
    category_id       INT          NOT NULL REFERENCES ticket_categories(category_id),
    priority_id       INT          NOT NULL REFERENCES priorities(priority_id),
    sla_id            INT          NOT NULL REFERENCES service_level_agreements(sla_id),
    subject           VARCHAR(200) NOT NULL,
    description       TEXT,
    channel           VARCHAR(20)  NOT NULL DEFAULT 'Web Portal'
                      CHECK (channel IN ('Phone', 'Email', 'Web Portal', 'Chat', 'Mobile App')),
    status            VARCHAR(20)  NOT NULL DEFAULT 'Open'
                      CHECK (status IN ('Open', 'In Progress', 'Pending Customer', 'Escalated', 'Resolved', 'Closed')),
    created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    first_response_at TIMESTAMP,
    closed_at         TIMESTAMP,
    CHECK (first_response_at IS NULL OR first_response_at >= created_at),
    CHECK (closed_at IS NULL OR closed_at >= created_at),
    CHECK ((status = 'Closed') = (closed_at IS NOT NULL))
);

CREATE TABLE ticket_assignments (
    assignment_id SERIAL    PRIMARY KEY,
    ticket_id     INT       NOT NULL REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    agent_id      INT       NOT NULL REFERENCES agents(agent_id),
    assigned_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    unassigned_at TIMESTAMP,
    is_primary    BOOLEAN   NOT NULL DEFAULT TRUE,
    CHECK (unassigned_at IS NULL OR unassigned_at > assigned_at)
);

CREATE TABLE ticket_messages (
    message_id   SERIAL      PRIMARY KEY,
    ticket_id    INT         NOT NULL REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    sender_type  VARCHAR(10) NOT NULL CHECK (sender_type IN ('Customer', 'Agent', 'System')),
    customer_id  INT         REFERENCES customers(customer_id),
    agent_id     INT         REFERENCES agents(agent_id),
    message_body TEXT        NOT NULL,
    is_internal  BOOLEAN     NOT NULL DEFAULT FALSE,
    sent_at      TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK ((sender_type = 'Customer' AND customer_id IS NOT NULL AND agent_id IS NULL AND NOT is_internal)
        OR (sender_type = 'Agent'    AND agent_id IS NOT NULL AND customer_id IS NULL)
        OR (sender_type = 'System'   AND agent_id IS NULL AND customer_id IS NULL))
);

CREATE TABLE ticket_status_history (
    history_id          SERIAL      PRIMARY KEY,
    ticket_id           INT         NOT NULL REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    old_status          VARCHAR(20),
    new_status          VARCHAR(20) NOT NULL
                        CHECK (new_status IN ('Open', 'In Progress', 'Pending Customer', 'Escalated', 'Resolved', 'Closed')),
    changed_by_agent_id INT         REFERENCES agents(agent_id),
    changed_at          TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    note                VARCHAR(200)
);

CREATE TABLE ticket_resolutions (
    resolution_id        SERIAL       PRIMARY KEY,
    ticket_id            INT          NOT NULL UNIQUE REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    resolved_by_agent_id INT          NOT NULL REFERENCES agents(agent_id),
    resolution_summary   TEXT         NOT NULL,
    root_cause           VARCHAR(100) NOT NULL,
    resolved_at          TIMESTAMP    NOT NULL
);

CREATE TABLE escalation_history (
    escalation_id SERIAL       PRIMARY KEY,
    ticket_id     INT          NOT NULL REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    from_agent_id INT          NOT NULL REFERENCES agents(agent_id),
    to_agent_id   INT          NOT NULL REFERENCES agents(agent_id),
    reason        VARCHAR(200) NOT NULL,
    escalated_at  TIMESTAMP    NOT NULL,
    CHECK (from_agent_id <> to_agent_id)
);

CREATE TABLE feedback (
    feedback_id  SERIAL    PRIMARY KEY,
    ticket_id    INT       NOT NULL UNIQUE REFERENCES tickets(ticket_id) ON DELETE CASCADE,
    rating       SMALLINT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment      TEXT,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_customers_company      ON customers (company_id);
CREATE INDEX idx_agents_department      ON agents (department_id);
CREATE INDEX idx_tickets_customer       ON tickets (customer_id);
CREATE INDEX idx_tickets_category       ON tickets (category_id);
CREATE INDEX idx_tickets_status         ON tickets (status);
CREATE INDEX idx_tickets_created_at     ON tickets (created_at);
CREATE INDEX idx_assignments_ticket     ON ticket_assignments (ticket_id);
CREATE INDEX idx_assignments_agent      ON ticket_assignments (agent_id);
CREATE INDEX idx_messages_ticket        ON ticket_messages (ticket_id);
CREATE INDEX idx_status_history_ticket  ON ticket_status_history (ticket_id);
CREATE INDEX idx_escalations_ticket     ON escalation_history (ticket_id);

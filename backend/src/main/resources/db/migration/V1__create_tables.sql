-- "user" is reserved in postgres, therefore "users"
CREATE TABLE users (
    id            BIGSERIAL PRIMARY KEY,
    email         VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    role          VARCHAR(20)  NOT NULL CHECK (role IN ('EMPLOYEE', 'MANAGER'))
);

-- money is stored in cents so no float rounding issues
CREATE TABLE expenses (
    id             BIGSERIAL PRIMARY KEY,
    owner_id       BIGINT       NOT NULL REFERENCES users (id),
    description    VARCHAR(200) NOT NULL,
    category       VARCHAR(20)  NOT NULL,
    amount_cents   BIGINT       NOT NULL CHECK (amount_cents > 0),
    status         VARCHAR(20)  NOT NULL CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),
    review_comment VARCHAR(200),
    created_at     TIMESTAMPTZ  NOT NULL,
    version        BIGINT       NOT NULL
);

-- represents history of who did what and rows only ever get added
CREATE TABLE audit_events (
    id         BIGSERIAL PRIMARY KEY,
    expense_id BIGINT      NOT NULL REFERENCES expenses (id),
    actor_id   BIGINT      NOT NULL REFERENCES users (id),
    action     VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL
);

-- the list page filters by owner or status and sorts newest first
CREATE INDEX expenses_owner_created ON expenses (owner_id, created_at DESC);
CREATE INDEX expenses_status_created ON expenses (status, created_at DESC);
CREATE INDEX audit_events_expense ON audit_events (expense_id);
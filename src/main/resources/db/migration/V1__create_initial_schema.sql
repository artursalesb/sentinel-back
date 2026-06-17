CREATE TABLE users (
                       id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                       username    VARCHAR(100) NOT NULL UNIQUE,
                       email       VARCHAR(255) NOT NULL UNIQUE,
                       password    VARCHAR(255),
                       role        VARCHAR(20)  NOT NULL DEFAULT 'ROLE_USER',
                       github_id   VARCHAR(100),
                       created_at  TIMESTAMP    NOT NULL DEFAULT now(),
                       updated_at  TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE repositories (
                              id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                              user_id        UUID         NOT NULL REFERENCES users(id) ON DELETE CASCADE,
                              name           VARCHAR(255) NOT NULL,
                              full_name      VARCHAR(255),
                              default_branch VARCHAR(100) NOT NULL DEFAULT 'main',
                              local_path     VARCHAR(500),
                              last_synced    TIMESTAMP,
                              created_at     TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE analyses (
                          id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                          repository_id UUID        NOT NULL REFERENCES repositories(id) ON DELETE CASCADE,
                          status        VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                          branch        VARCHAR(100),
                          started_at    TIMESTAMP,
                          finished_at   TIMESTAMP,
                          created_at    TIMESTAMP   NOT NULL DEFAULT now()
);

CREATE TABLE findings (
                          id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                          analysis_id    UUID         NOT NULL REFERENCES analyses(id) ON DELETE CASCADE,
                          category       VARCHAR(50)  NOT NULL,
                          severity       VARCHAR(20)  NOT NULL,
                          title          VARCHAR(255) NOT NULL,
                          description    TEXT,
                          recommendation TEXT,
                          file_path      VARCHAR(500),
                          line_number    INTEGER,
                          created_at     TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE reports (
                         id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                         analysis_id    UUID      NOT NULL UNIQUE REFERENCES analyses(id) ON DELETE CASCADE,
                         security_score INTEGER   NOT NULL DEFAULT 0,
                         summary        JSONB,
                         generated_at   TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE security_rules (
                                id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                                name        VARCHAR(100) NOT NULL UNIQUE,
                                category    VARCHAR(50)  NOT NULL,
                                severity    VARCHAR(20)  NOT NULL,
                                pattern     TEXT,
                                description TEXT,
                                enabled     BOOLEAN      NOT NULL DEFAULT true,
                                created_at  TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE TABLE audit_logs (
                            id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
                            user_id     UUID         REFERENCES users(id) ON DELETE SET NULL,
                            action      VARCHAR(100) NOT NULL,
                            resource    VARCHAR(255),
                            ip_address  VARCHAR(45),
                            occurred_at TIMESTAMP    NOT NULL DEFAULT now()
);

CREATE INDEX idx_repositories_user_id  ON repositories(user_id);
CREATE INDEX idx_analyses_repository_id ON analyses(repository_id);
CREATE INDEX idx_findings_analysis_id  ON findings(analysis_id);
CREATE INDEX idx_findings_severity     ON findings(severity);
CREATE INDEX idx_audit_logs_user_id    ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_occurred_at ON audit_logs(occurred_at);
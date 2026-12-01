ALTER TABLE users
    ADD COLUMN role VARCHAR(20) NOT NULL DEFAULT 'VISITEUR';

ALTER TABLE users
    ADD COLUMN artisan_id BIGINT NULL,
    ADD KEY idx_users_role (role),
    ADD UNIQUE KEY uk_users_artisan (artisan_id),
    ADD CONSTRAINT fk_users_artisan FOREIGN KEY (artisan_id)
        REFERENCES artisans (id) ON DELETE SET NULL,
    ADD CONSTRAINT chk_users_role CHECK (role IN ('VISITEUR', 'ARTISAN'));

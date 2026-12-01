UPDATE users
SET role = 'VISITEUR'
WHERE role = 'ADMIN';

ALTER TABLE users DROP CHECK chk_users_role;

ALTER TABLE users
    ADD CONSTRAINT chk_users_role CHECK (role IN ('VISITEUR', 'ARTISAN'));

ALTER TABLE orders DROP CHECK chk_orders_status;

UPDATE orders
SET status = 'en_cours_livraison'
WHERE status = 'a_valider_admin';

ALTER TABLE orders
    ADD CONSTRAINT chk_orders_status CHECK (status IN (
        'en_attente_artisans',
        'article_indisponible',
        'en_cours_livraison',
        'arrivee',
        'annulee'
    ));

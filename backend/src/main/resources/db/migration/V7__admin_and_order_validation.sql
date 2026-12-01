ALTER TABLE users DROP CHECK chk_users_role;

ALTER TABLE users
    ADD CONSTRAINT chk_users_role CHECK (role IN ('VISITEUR', 'ARTISAN', 'ADMIN'));

ALTER TABLE order_items
    ADD COLUMN artisan_id BIGINT NULL,
    ADD COLUMN availability_status VARCHAR(20) NOT NULL DEFAULT 'a_verifier',
    ADD KEY idx_order_items_artisan_status (artisan_id, availability_status),
    ADD CONSTRAINT fk_order_items_artisan FOREIGN KEY (artisan_id)
        REFERENCES artisans (id) ON DELETE SET NULL,
    ADD CONSTRAINT chk_order_items_availability
        CHECK (availability_status IN ('a_verifier', 'disponible', 'indisponible'));

UPDATE order_items oi
JOIN products p ON p.id = oi.product_id
SET oi.artisan_id = p.artisan_id,
    oi.availability_status = CASE
        WHEN p.artisan_id IS NULL THEN 'disponible'
        ELSE 'a_verifier'
    END;

ALTER TABLE orders DROP CHECK chk_orders_status;

UPDATE orders
SET status = CASE status
    WHEN 'en_attente' THEN 'en_attente_artisans'
    WHEN 'confirmee' THEN 'en_attente_artisans'
    WHEN 'expediee' THEN 'en_cours_livraison'
    WHEN 'livree' THEN 'arrivee'
    ELSE status
END;

UPDATE orders o
SET o.status = 'a_valider_admin'
WHERE o.status = 'en_attente_artisans'
  AND NOT EXISTS (
      SELECT 1 FROM order_items oi
      WHERE oi.order_id = o.id AND oi.availability_status <> 'disponible'
  );

ALTER TABLE orders
    ADD CONSTRAINT chk_orders_status CHECK (status IN (
        'en_attente_artisans',
        'a_valider_admin',
        'article_indisponible',
        'en_cours_livraison',
        'arrivee',
        'annulee'
    ));

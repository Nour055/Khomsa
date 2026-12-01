ALTER TABLE governorates
    ADD COLUMN is_demo BOOLEAN NOT NULL DEFAULT TRUE;

ALTER TABLE products
    ADD COLUMN cultural_source_url VARCHAR(1000),
    ADD COLUMN is_demo BOOLEAN NOT NULL DEFAULT FALSE;

INSERT INTO governorates (name, slug, description, cultural_summary) VALUES
('Ariana', 'ariana', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Béja', 'beja', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Ben Arous', 'ben-arous', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Bizerte', 'bizerte', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Gabès', 'gabes', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Gafsa', 'gafsa', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Jendouba', 'jendouba', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Kairouan', 'kairouan', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Kasserine', 'kasserine', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Kébili', 'kebili', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Le Kef', 'le-kef', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Mahdia', 'mahdia', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Manouba', 'manouba', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Médenine', 'medenine', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Monastir', 'monastir', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Nabeul', 'nabeul', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Sfax', 'sfax', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Sidi Bouzid', 'sidi-bouzid', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Siliana', 'siliana', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Sousse', 'sousse', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Tataouine', 'tataouine', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Tozeur', 'tozeur', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Tunis', 'tunis', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.'),
('Zaghouan', 'zaghouan', 'Fiche de démonstration à compléter.', 'Contenu culturel à documenter et valider.');

INSERT INTO categories (name) VALUES
('Poterie et céramique'),
('Tissage et tapis'),
('Bijoux artisanaux'),
('Vêtements traditionnels'),
('Décoration'),
('Produits gastronomiques'),
('Souvenirs');

INSERT INTO products (
    name, description, price, image_url, cultural_story, cultural_source_url,
    is_demo, available, stock, popularity_score, governorate_id, category_id
) VALUES
(
    'Exemple — Vase inspiré de Sejnane',
    'Fiche de démonstration sans vente réelle. Exemple inspiré du savoir-faire potier de Sejnane.',
    45.00, NULL,
    'À Sejnane, les femmes façonnent des objets en terre cuite sans tour de potier. Le savoir-faire, transmis dans les familles, est inscrit par l’UNESCO au patrimoine culturel immatériel depuis 2018.',
    'https://ich.unesco.org/en/RL/pottery-skills-of-the-women-of-sejnane-01406',
    TRUE, FALSE, 0, 0,
    (SELECT id FROM governorates WHERE slug = 'bizerte'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
),
(
    'Exemple — Carreau décoratif de Nabeul',
    'Fiche de démonstration sans vente réelle. Exemple inspiré des ateliers de potiers de Nabeul.',
    20.00, NULL,
    'Nabeul est connue pour ses ateliers de potiers, qui réalisent notamment des jarres et des carreaux de céramique décorés. Cet exemple illustre une piste de découverte à documenter avec un artisan partenaire.',
    'https://brochures.discovertunisia.com/Catalogue_ontt_Culture/img/catalogue-Culture.pdf#page=26',
    TRUE, FALSE, 0, 0,
    (SELECT id FROM governorates WHERE slug = 'nabeul'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
);

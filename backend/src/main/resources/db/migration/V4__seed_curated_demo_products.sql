-- Catalogue universitaire : les savoir-faire sont documentés, les prix et stocks sont simulés.
ALTER TABLE products ADD COLUMN image_credit VARCHAR(500) NULL;

INSERT INTO products (
    name, description, price, image_url, cultural_story, cultural_source_url,
    image_credit, is_demo, available, stock, popularity_score, governorate_id, category_id
) VALUES
(
    'Plat en terre — Sejnane',
    'Plat décoratif inspiré des pièces façonnées à la main à Sejnane. Article de simulation pour le projet Khomsa.',
    38.50, 'https://upload.wikimedia.org/wikipedia/commons/e/e8/Poterie_de_Sejnane.jpg',
    'À Sejnane, des femmes façonnent à la main des objets en terre cuite, notamment des ustensiles de cuisine et des figurines inspirées de leur environnement. Ce savoir-faire tunisien est inscrit par l’UNESCO au patrimoine culturel immatériel depuis 2018.',
    'https://ich.unesco.org/fr/RL/les-savoir-faire-lies-a-la-poterie-des-femmes-de-sejnane-01406?RL=01406&lang=fr',
    'IssamBarhoumi, Wikimedia Commons, CC BY-SA 4.0 — https://commons.wikimedia.org/wiki/File:Poterie_de_Sejnane.jpg',
    TRUE, TRUE, 7, 96,
    (SELECT id FROM governorates WHERE slug = 'bizerte'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
),
(
    'Figurine en terre — Sejnane',
    'Figurine décorative inspirée des formes animalières de Sejnane. Article de simulation pour le projet Khomsa.',
    27.90, 'https://upload.wikimedia.org/wikipedia/commons/e/e8/Poterie_de_Sejnane.jpg',
    'Les figurines animales font partie des objets produits dans le cadre du savoir-faire potier de Sejnane. Les techniques sont transmises au sein des communautés et sont reconnues par l’UNESCO depuis 2018. La photo illustre le savoir-faire, pas une pièce disponible chez une artisane.',
    'https://ich.unesco.org/fr/RL/les-savoir-faire-lies-a-la-poterie-des-femmes-de-sejnane-01406?RL=01406&lang=fr',
    'IssamBarhoumi, Wikimedia Commons, CC BY-SA 4.0 — https://commons.wikimedia.org/wiki/File:Poterie_de_Sejnane.jpg',
    TRUE, TRUE, 11, 82,
    (SELECT id FROM governorates WHERE slug = 'bizerte'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
),
(
    'Assiette décorée — Nabeul',
    'Assiette en céramique photographiée à Nabeul. Prix et stock fictifs, fiche de démonstration.',
    34.00, 'https://upload.wikimedia.org/wikipedia/commons/c/c1/Medium_Nabeul_plate.jpg',
    'Nabeul est un centre tunisien de poterie et de céramique. Cette photographie montre une assiette décorée associée à la céramique de Nabeul. Elle sert d’illustration à une offre universitaire fictive.',
    'https://commons.wikimedia.org/wiki/Category:Pottery_in_Nabeul',
    'Nicholas Johnson, Wikimedia Commons, CC0 — https://commons.wikimedia.org/wiki/File:Medium_Nabeul_plate.jpg',
    TRUE, TRUE, 6, 91,
    (SELECT id FROM governorates WHERE slug = 'nabeul'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
),
(
    'Petit plat en céramique — Nabeul',
    'Petit plat illustré par une photographie de céramique de Nabeul. Produit de simulation, non lié à un vendeur.',
    22.50, 'https://upload.wikimedia.org/wikipedia/commons/c/c1/Medium_Nabeul_plate.jpg',
    'Les objets en céramique décorée font partie des productions artisanales de Nabeul. La photo représente une pièce réelle de céramique, tandis que cette fiche, son prix et son stock sont simulés.',
    'https://commons.wikimedia.org/wiki/Category:Pottery_in_Nabeul',
    'Nicholas Johnson, Wikimedia Commons, CC0 — https://commons.wikimedia.org/wiki/File:Medium_Nabeul_plate.jpg',
    TRUE, TRUE, 9, 73,
    (SELECT id FROM governorates WHERE slug = 'nabeul'),
    (SELECT id FROM categories WHERE name = 'Poterie et céramique')
),
(
    'Tapis tissé — Kairouan',
    'Tapis illustré par une photographie d’un atelier de tapis à Kairouan. Fiche universitaire à prix et stock simulés.',
    185.00, 'https://upload.wikimedia.org/wikipedia/commons/d/de/Atelier_tapis_Kairouan.jpg',
    'La photographie documente un atelier de tapis à Kairouan. Elle sert à présenter le tissage comme univers artisanal de la ville ; les dimensions, le prix et le stock de cette fiche sont fictifs.',
    'https://commons.wikimedia.org/wiki/File:Atelier_tapis_Kairouan.jpg',
    'Cimoi, Wikimedia Commons, CC BY-SA 3.0 — https://commons.wikimedia.org/wiki/File:Atelier_tapis_Kairouan.jpg',
    TRUE, TRUE, 2, 88,
    (SELECT id FROM governorates WHERE slug = 'kairouan'),
    (SELECT id FROM categories WHERE name = 'Tissage et tapis')
),
(
    'Harissa traditionnelle — Cap Bon',
    'Harissa tunisienne présentée comme produit gastronomique traditionnel. Prix et stock simulés pour le projet.',
    12.90, 'https://commons.wikimedia.org/wiki/Special:FilePath/Harissa,_Tunisia.JPG?width=900',
    'La harissa est une pâte de piments rouges ancrée dans les provisions et les pratiques culinaires quotidiennes tunisiennes. Le savoir-faire et les pratiques liés à la harissa ont été inscrits par l’UNESCO en 2022. L’offre et son stock sont fictifs.',
    'https://ich.unesco.org/fr/RL/la-harissa-savoirs-savoir-faire-et-pratiques-culinaires-et-sociales-01710',
    'Shoestring, Wikimedia Commons, CC BY-SA — https://commons.wikimedia.org/wiki/File:Harissa,_Tunisia.JPG',
    TRUE, TRUE, 14, 99,
    (SELECT id FROM governorates WHERE slug = 'nabeul'),
    (SELECT id FROM categories WHERE name = 'Produits gastronomiques')
),
(
    'Couscous traditionnel tunisien',
    'Fiche de découverte culinaire illustrée par un couscous tunisien. Prix et stock de démonstration.',
    10.50, 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Couscous_traditionnel_Tunisie.JPG',
    'La production et la consommation du couscous reposent sur des savoirs et des pratiques transmis entre générations dans plusieurs pays, dont la Tunisie. Cette fiche sert à illustrer ce patrimoine partagé ; elle ne représente pas une commande alimentaire réelle.',
    'https://ich.unesco.org/fr/RL/les-savoirs-savoir-faire-et-pratiques-lies-a-la-production-et-a-la-consommation-du-couscous-01602',
    'Mohatatou, Wikimedia Commons, CC BY-SA 4.0 — https://commons.wikimedia.org/wiki/File:Couscous_traditionnel_Tunisie.JPG',
    TRUE, TRUE, 20, 85,
    (SELECT id FROM governorates WHERE slug = 'tunis'),
    (SELECT id FROM categories WHERE name = 'Produits gastronomiques')
),
(
    'Dattes de Douz',
    'Dattes photographiées à Douz, dans le gouvernorat de Kébili. Prix et stock aléatoires, à but académique.',
    22.50, 'https://upload.wikimedia.org/wikipedia/commons/c/c0/Dates_from_Douz.jpg',
    'La photographie représente des dattes de Douz. La culture du palmier dattier, ses savoir-faire et les pratiques qui lui sont associées font partie du patrimoine culturel immatériel reconnu par l’UNESCO. Le prix et le stock affichés sont fictifs.',
    'https://ich.unesco.org/en/RL/date-palm-knowledge-skills-traditions-and-practices-01902',
    'Emna Mizouni, Wikimedia Commons, CC BY-SA 4.0 — https://commons.wikimedia.org/wiki/File:Dates_from_Douz.jpg',
    TRUE, TRUE, 16, 93,
    (SELECT id FROM governorates WHERE slug = 'kebili'),
    (SELECT id FROM categories WHERE name = 'Produits gastronomiques')
);

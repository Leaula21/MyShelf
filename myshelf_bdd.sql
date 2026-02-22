-- ============================================================
--  MyShelf — Base de données
--  Compatible MySQL / MariaDB (Laragon + phpMyAdmin)
-- ============================================================

CREATE DATABASE IF NOT EXISTS myshelf
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE myshelf;

-- ============================================================
-- TABLE : users
-- reading_goal et reading_goal_period directement dans users
-- ============================================================
CREATE TABLE users (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    username            VARCHAR(50)                             NOT NULL,
    email               VARCHAR(255)                            NOT NULL UNIQUE,
    password_hash       VARCHAR(255)                            NOT NULL,
    phone               VARCHAR(20),
    birthdate           DATE,
    bio                 TEXT,
    avatar_url          VARCHAR(500),
    reading_goal        INT                                     DEFAULT 0,
    reading_goal_period ENUM('week', 'month', 'year')          DEFAULT 'month',
    created_at          TIMESTAMP                               DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP                               DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE : authors
-- ============================================================
CREATE TABLE authors (
    id                     INT AUTO_INCREMENT PRIMARY KEY,
    name                   VARCHAR(255) NOT NULL,
    avatar_url             VARCHAR(500),
    first_publication_year INT,
    description            TEXT,
    created_at             TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE : books
-- google_books_id ajouté pour l'intégration Google Books API
-- average_rating = cache mis à jour côté backend à chaque nouveau commentaire
-- ============================================================
CREATE TABLE books (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    google_books_id VARCHAR(20),                         -- lien avec Google Books API
    title           VARCHAR(255)         NOT NULL,
    author_id       INT                  NOT NULL,
    year            INT,
    description     TEXT,
    cover_image_url VARCHAR(500),
    average_rating  DECIMAL(2,1)         DEFAULT 0.0,
    created_at      TIMESTAMP            DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_book_author FOREIGN KEY (author_id) REFERENCES authors(id) ON DELETE CASCADE,
    CONSTRAINT chk_rating CHECK (average_rating >= 0 AND average_rating <= 5)
);

-- ============================================================
-- TABLE : tags  (genres ET humeurs)
-- ============================================================
CREATE TABLE tags (
    id    INT AUTO_INCREMENT PRIMARY KEY,
    label VARCHAR(50)              NOT NULL,
    type  ENUM('genre', 'mood')    NOT NULL,
    color VARCHAR(7)               -- couleur hex ex: #FFFFFF
);

-- ============================================================
-- TABLE : book_tags  (liaison livre <-> tag)
-- ============================================================
CREATE TABLE book_tags (
    book_id INT NOT NULL,
    tag_id  INT NOT NULL,
    PRIMARY KEY (book_id, tag_id),
    CONSTRAINT fk_bt_book FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    CONSTRAINT fk_bt_tag  FOREIGN KEY (tag_id)  REFERENCES tags(id)  ON DELETE CASCADE
);

-- ============================================================
-- TABLE : shelves  (étagères d'un utilisateur)
-- ============================================================
CREATE TABLE shelves (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT          NOT NULL,
    name       VARCHAR(100) NOT NULL,
    is_default BOOLEAN      DEFAULT FALSE,
    created_at TIMESTAMP    DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_shelf_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE : user_book_shelves  (livre dans une étagère)
-- progress = pourcentage de lecture (0.00 à 100.00)
-- status   = état de lecture
-- ============================================================
CREATE TABLE user_book_shelves (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    user_id  INT                                              NOT NULL,
    book_id  INT                                              NOT NULL,
    shelf_id INT                                              NOT NULL,
    status   ENUM('to_read', 'reading', 'completed')         DEFAULT 'to_read',
    progress DECIMAL(5,2)                                    DEFAULT 0.00,
    added_at TIMESTAMP                                       DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (user_id, book_id, shelf_id),
    CONSTRAINT fk_ubs_user  FOREIGN KEY (user_id)  REFERENCES users(id)   ON DELETE CASCADE,
    CONSTRAINT fk_ubs_book  FOREIGN KEY (book_id)  REFERENCES books(id)   ON DELETE CASCADE,
    CONSTRAINT fk_ubs_shelf FOREIGN KEY (shelf_id) REFERENCES shelves(id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE : comments  (avis + note sur un livre)
-- ============================================================
CREATE TABLE comments (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT      NOT NULL,
    book_id    INT      NOT NULL,
    rating     SMALLINT NOT NULL,
    content    TEXT     NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_comment_book FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE CASCADE,
    CONSTRAINT chk_comment_rating CHECK (rating >= 1 AND rating <= 5)
);

-- ============================================================
-- TABLE : follower_relationships  (abonnés / abonnements)
-- ============================================================
CREATE TABLE follower_relationships (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    follower_id  INT       NOT NULL,
    following_id INT       NOT NULL,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (follower_id, following_id),
    CONSTRAINT fk_follower  FOREIGN KEY (follower_id)  REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_following FOREIGN KEY (following_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_no_self_follow CHECK (follower_id != following_id)
);

-- ============================================================
-- TABLE : activities  (fil d'activité — page Communauté)
-- type     = 'comment' | 'shelf' | 'rating'
-- metadata = données supplémentaires selon le type :
--   comment : { "comment_id": 1, "rating": 4, "preview": "Super livre..." }
--   shelf   : { "shelf_name": "À lire", "shelf_id": 2 }
--   rating  : { "rating": 5 }
-- ============================================================
CREATE TABLE activities (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT                                  NOT NULL,
    book_id    INT,
    type       ENUM('comment', 'shelf', 'rating')   NOT NULL,
    metadata   JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_activity_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_activity_book FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE : reading_statistics  (statistiques de lecture)
-- Une ligne par utilisateur / période / date
-- ============================================================
CREATE TABLE reading_statistics (
    id                 INT AUTO_INCREMENT PRIMARY KEY,
    user_id            INT                                NOT NULL,
    period             ENUM('week', 'month', 'year')     NOT NULL,
    books_read         INT  DEFAULT 0,
    pages_read         INT  DEFAULT 0,
    time_spent_minutes INT  DEFAULT 0,
    current_streak     INT  DEFAULT 0,
    recorded_at        DATE NOT NULL,
    UNIQUE (user_id, period, recorded_at),
    CONSTRAINT fk_stats_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);


-- ============================================================
-- DONNÉES DE TEST
-- ============================================================

-- Utilisateurs
INSERT INTO users (username, email, password_hash, bio, reading_goal, reading_goal_period) VALUES
    ('utilisateur', 'user@myshelf.fr',   '$2b$12$placeholder_hash_user',   'Passionné de lecture et de découvertes littéraires.', 4,  'month'),
    ('olivia',      'olivia@myshelf.fr', '$2b$12$placeholder_hash_olivia', 'J\'adore les romans historiques.',                    2,  'month'),
    ('lucas',       'lucas@myshelf.fr',  '$2b$12$placeholder_hash_lucas',  'Fan de science-fiction.',                            1,  'week'),
    ('emma',        'emma@myshelf.fr',   '$2b$12$placeholder_hash_emma',   'Lectrice passionnée de classiques.',                 12, 'year'),
    ('nathan',      'nathan@myshelf.fr', '$2b$12$placeholder_hash_nathan', 'Thrillers et polars.',                               3,  'month');

-- Auteurs
INSERT INTO authors (name, first_publication_year, description) VALUES
    ('Paulo Coelho',  1974, 'Auteur brésilien mondialement connu pour L\'Alchimiste.'),
    ('Dan Brown',     1994, 'Auteur américain, spécialiste des thrillers ésotériques.'),
    ('Napoleon Hill', 1928, 'Auteur américain spécialisé en développement personnel.'),
    ('Victor Hugo',   1822, 'Poète, romancier et dramaturge français du XIXe siècle.'),
    ('Frank Herbert', 1952, 'Auteur américain de science-fiction, créateur de Dune.');

-- Livres
INSERT INTO books (google_books_id, title, author_id, year, description, average_rating) VALUES
    ('zyTCAlFPjgYC', 'L\'Alchimiste',       1, 1988, 'Un jeune berger andalou part à la recherche d\'un trésor enfoui au pied des Pyramides.', 4.8),
    ('jGjKHHgm1XUC', 'Le Da Vinci Code',    2, 2003, 'Un professeur de symbologie enquête sur un meurtre au Louvre.',                           4.2),
    ('a9oHBqgMHPEC', 'Think And Grow Rich', 3, 1937, 'Les secrets de la réussite par Napoleon Hill.',                                            4.0),
    ('s1gVAAAAYAAJ', 'Les Misérables',       4, 1862, 'L\'épopée de Jean Valjean dans la France du XIXe siècle.',                                4.9),
    ('B1MtDwAAQBAJ', 'Dune',                5, 1965, 'Un roman de science-fiction épique sur la planète Arrakis.',                               4.7);

-- Tags — genres
INSERT INTO tags (label, type, color) VALUES
    ('Roman',          'genre', '#ECC77D'),
    ('Thriller',       'genre', '#B8A8D4'),
    ('Science-fiction','genre', '#D4B8E8'),
    ('Classique',      'genre', '#B8D4E8'),
    ('Fantasy',        'genre', '#8DC9A3'),
    ('Biographie',     'genre', '#9B8AC4'),
    ('Aventure',       'genre', '#9DC4C3'),
    ('Développement',  'genre', '#E8A38C');

-- Tags — humeurs (mood)
INSERT INTO tags (label, type, color) VALUES
    ('Inspiré',     'mood', '#B8E8D8'),
    ('Mélancolique','mood', '#B8D4E8'),
    ('Nostalgique', 'mood', '#E8A38C'),
    ('Joyeux',      'mood', '#ECC77D'),
    ('Détendu',     'mood', '#D4B8E8'),
    ('Concentré',   'mood', '#A8D8E8'),
    ('Aventurier',  'mood', '#8DC9A3');

-- Liaison livres <-> tags
INSERT INTO book_tags (book_id, tag_id) VALUES
    (1, 7), (1, 8), (1, 9),  -- Alchimiste : Aventure, Développement, Inspiré
    (2, 2), (2, 14),          -- Da Vinci   : Thriller, Concentré
    (3, 8), (3, 9),           -- Think      : Développement, Inspiré
    (4, 4), (4, 10),          -- Misérables : Classique, Mélancolique
    (5, 3), (5, 15);          -- Dune       : Science-fiction, Aventurier

-- Étagères par défaut (3 par utilisateur)
INSERT INTO shelves (user_id, name, is_default) VALUES
    (1, 'À lire',   TRUE), (1, 'En cours', TRUE), (1, 'Terminés', TRUE),
    (2, 'À lire',   TRUE), (2, 'En cours', TRUE), (2, 'Terminés', TRUE),
    (3, 'À lire',   TRUE), (3, 'En cours', TRUE), (3, 'Terminés', TRUE),
    (4, 'À lire',   TRUE), (4, 'En cours', TRUE), (4, 'Terminés', TRUE),
    (5, 'À lire',   TRUE), (5, 'En cours', TRUE), (5, 'Terminés', TRUE);

-- Livres dans les étagères
-- User 1 : shelves 1=À lire, 2=En cours, 3=Terminés
-- User 2 : shelves 4=À lire, 5=En cours, 6=Terminés
-- User 3 : shelves 7=À lire, 8=En cours, 9=Terminés
-- User 4 : shelves 10=À lire, 11=En cours, 12=Terminés
-- User 5 : shelves 13=À lire, 14=En cours, 15=Terminés
INSERT INTO user_book_shelves (user_id, book_id, shelf_id, status, progress) VALUES
    (1, 1, 2,  'reading',   42.00),  -- utilisateur : Alchimiste -> En cours
    (1, 2, 1,  'to_read',    0.00),  -- utilisateur : Da Vinci   -> À lire
    (1, 3, 3,  'completed', 100.00), -- utilisateur : Think      -> Terminés
    (2, 1, 5,  'reading',   58.00),  -- olivia      : Alchimiste -> En cours
    (2, 4, 6,  'completed', 100.00), -- olivia      : Misérables -> Terminés
    (3, 5, 7,  'to_read',    0.00),  -- lucas       : Dune       -> À lire
    (4, 4, 11, 'reading',   23.00),  -- emma        : Misérables -> En cours
    (5, 5, 13, 'to_read',    0.00);  -- nathan      : Dune       -> À lire

-- Commentaires
INSERT INTO comments (user_id, book_id, rating, content) VALUES
    (1, 1, 5, 'Mon livre préféré, je l\'ai relu plusieurs fois.'),
    (2, 1, 5, 'Un livre magnifique qui m\'a fait réfléchir sur le sens de la vie. Je le recommande à tous.'),
    (3, 2, 4, 'Très bon thriller, impossible à lâcher !'),
    (4, 4, 5, 'Victor Hugo à son meilleur. L\'histoire de Jean Valjean est bouleversante et tellement actuelle.'),
    (5, 2, 4, 'Passionnant du début à la fin.');

-- Abonnements
INSERT INTO follower_relationships (follower_id, following_id) VALUES
    (1, 2),  -- utilisateur -> olivia
    (1, 4),  -- utilisateur -> emma
    (2, 1),  -- olivia      -> utilisateur
    (3, 1),  -- lucas       -> utilisateur
    (4, 1),  -- emma        -> utilisateur
    (5, 1);  -- nathan      -> utilisateur

-- Activités (fil communauté)
INSERT INTO activities (user_id, book_id, type, metadata) VALUES
    (2, 1, 'comment', JSON_OBJECT('comment_id', 2, 'rating', 5, 'preview', 'Un livre magnifique qui m\'a fait réfléchir...')),
    (4, 4, 'comment', JSON_OBJECT('comment_id', 4, 'rating', 5, 'preview', 'Victor Hugo à son meilleur...')),
    (3, 2, 'rating',  JSON_OBJECT('rating', 4)),
    (2, 1, 'shelf',   JSON_OBJECT('shelf_name', 'En cours',  'shelf_id', 5)),
    (2, 4, 'shelf',   JSON_OBJECT('shelf_name', 'Terminés',  'shelf_id', 6)),
    (3, 5, 'shelf',   JSON_OBJECT('shelf_name', 'À lire',    'shelf_id', 7)),
    (5, 5, 'shelf',   JSON_OBJECT('shelf_name', 'À lire',    'shelf_id', 13));

-- Statistiques de lecture
INSERT INTO reading_statistics (user_id, period, books_read, pages_read, time_spent_minutes, current_streak, recorded_at) VALUES
    (1, 'month', 2, 420, 680,  7, '2026-02-01'),
    (1, 'week',  1, 187, 330,  7, '2026-02-17'),
    (1, 'year',  4, 980, 1560, 7, '2026-01-01'),
    (2, 'month', 1, 208, 310,  3, '2026-02-01'),
    (3, 'month', 0,   0,   0,  0, '2026-02-01');

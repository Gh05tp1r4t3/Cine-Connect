create DATABASE DB_project;
USE DB_project;

create table users
 (
  user_id int auto_increment Primary Key,
  full_name varchar(120) not NULL,
  email varchar(190) not NULL unique,
  password_hash varchar(255) not NULL,
  role varchar(20) not NULL DEFAULT 'USER', 
  created_at  Datetime not NULL DEFAULT CURRENT_TIMESTAMP
); 

create table genres 
(
  genre_id int auto_increment Primary Key,
  name varchar(80) not NULL unique
); 

create table movies
(
  movie_id int auto_increment Primary Key,
  title varchar(200) not NULL,
  synopsis TEXT,
  release_year int,
  poster_url varchar(400)
) ;


create table movie_genres 
(
  movie_id int not NULL,
  genre_id int not NULL,
  -- Primary Key (movie_id, genre_id),
  Foreign Key (movie_id) REFERENCES movies(movie_id) on Delete CASCADE,
  Foreign Key (genre_id) REFERENCES genres(genre_id) on Delete CASCADE
) ;


create table friend_requests 
(
  request_id int auto_increment Primary Key,
  sender_id int not NULL,
  receiver_id int not NULL,
  status varchar(20) not NULL DEFAULT 'PENDING', 
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  unique Key uq_request_pair (sender_id, receiver_id),
  Foreign Key (sender_id)  REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (receiver_id) REFERENCES users(user_id) on Delete CASCADE
) ;


create table friendships (
  user_id1 int not NULL,
  user_id2 int not NULL,
  since Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Primary Key (user_id1, user_id2),
  Foreign Key (user_id1) REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (user_id2) REFERENCES users(user_id) on Delete CASCADE
) ;


create table watchlist 
(
  user_id int not NULL,
  movie_id int not NULL,
  status varchar(20) not NULL DEFAULT 'TO_WATCH', -- TO_WATCH/WATCHING/COMPLETED
  updated_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP on UPDATE CURRENT_TIMESTAMP,
  Primary Key (user_id, movie_id),
  Foreign Key (user_id)  REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (movie_id) REFERENCES movies(movie_id) on Delete CASCADE
) ;

create table reviews 
(
  review_id int auto_increment Primary Key,
  user_id int not NULL,
  movie_id int not NULL,
  rating int not NULL CHECK (rating BETWEEN 1 AND 10),         
  review_text TEXT,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at Datetime NULL,
  unique Key uq_review_user_movie (user_id, movie_id),
  Foreign Key (user_id)  REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (movie_id) REFERENCES movies(movie_id) on Delete CASCADE
) ;


create table posts 
(
    post_id int auto_increment Primary Key,
    movie_id int not NULL,
    author_id int not NULL,
    content TEXT not NULL,
    created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
    Foreign Key (movie_id) REFERENCES movies (movie_id) on Delete CASCADE,
    Foreign Key (author_id)  REFERENCES users (user_id) on Delete CASCADE
);


create table comments 
(
  comment_id int auto_increment Primary Key,
  post_id int not NULL,
  author_id int not NULL,
  content TEXT not NULL,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Foreign Key (post_id)   REFERENCES posts(post_id)   on Delete CASCADE,
  Foreign Key (author_id) REFERENCES users(user_id)   on Delete CASCADE
) ;


create table post_likes (
  post_id int not NULL,
  user_id int not NULL,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Primary Key (post_id, user_id),
  Foreign Key (post_id) REFERENCES posts(post_id) on Delete CASCADE,
  Foreign Key (user_id) REFERENCES users(user_id) on Delete CASCADE
) ;

create table events 
(
  event_id int auto_increment Primary Key,
  host_user_id int not NULL,
  movie_id int not NULL,
  title varchar(200) not NULL,
  description TEXT,
  starts_at Datetime not NULL,
  ends_at Datetime not NULL,
  capacity int not NULL,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Foreign Key (host_user_id) REFERENCES users(user_id)  on Delete CASCADE,
  Foreign Key (movie_id) REFERENCES movies(movie_id) on Delete CASCADE
) ;


create table event_participants 
(
  event_id int not NULL,
  user_id int not NULL,
  joined_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Primary Key (event_id, user_id),
  Foreign Key (event_id) REFERENCES events(event_id) on Delete CASCADE,
  Foreign Key (user_id) REFERENCES users(user_id)  on Delete CASCADE
) ;


create table messages 
(
  message_id int auto_increment Primary Key,
  sender_id  int not NULL,
  receiver_id int not NULL,
  content TEXT not NULL,
  sent_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  read_at Datetime NULL,
  Foreign Key (sender_id) REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (receiver_id) REFERENCES users(user_id) on Delete CASCADE
) ;

create table user_favorite_genres 
(
  user_id int not NULL,
  genre_id int not NULL,
  Primary Key (user_id, genre_id),
  Foreign Key (user_id) REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (genre_id) REFERENCES genres(genre_id) on Delete CASCADE
);

create table notifications 
(
  notification_id int auto_increment Primary Key,
  recipient_id int not NULL,
  sender_id int,
  type varchar(50) not NULL,
  reference_id int,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  seen BOOLEAN not NULL DEFAULT FALSE,
  Foreign Key (recipient_id) REFERENCES users(user_id) on Delete CASCADE,
  Foreign Key (sender_id) REFERENCES users(user_id) on Delete SET NULL
);

create table restricted_words 
(
  word_id int auto_increment Primary Key,
  word varchar(100) not NULL unique
);

create table audit_log 
(
  log_id int auto_increment Primary Key,
  admin_id int not NULL,
  action varchar(200) not NULL,
  target_table varchar(100),
  target_id int,
  created_at Datetime not NULL DEFAULT CURRENT_TIMESTAMP,
  Foreign Key (admin_id) REFERENCES users(user_id) on Delete CASCADE
);

insert into  users (full_name, email, password_hash, role) Values
('Admin User', 'admin@example.com', 'admin123', 'ADMIN'),
('Fahad Raza', 'fahad@example.com', 'pass123', 'USER'),
('Ali Khan', 'ali@example.com', 'pass123', 'USER'),
('Sara Malik', 'sara@example.com', 'pass123', 'USER'),
('John Doe', 'john@example.com', 'pass123', 'USER'),
('Aisha Noor', 'aisha@example.com', 'pass123', 'USER');

insert into  genres (name) Values
('Action'),
('Adventure'),
('Comedy'),
('Drama'),
('Horror'),
('Sci-Fi'),
('Romance'),
('Thriller');

insert into  movies (title, synopsis, release_year, poster_url) Values
('Inception', 'A thief enters dreams to steal secrets.', 2010, 'https://img.com/inception.jpg'),
('Interstellar', 'Explorers travel through a wormhole.', 2014, 'https://img.com/interstellar.jpg'),
('The Dark Knight', 'Batman faces the Joker in Gotham.', 2008, 'https://img.com/darkknight.jpg'),
('Joker', 'A failed comedian descends into madness.', 2019, 'https://img.com/joker.jpg'),
('Avengers: Endgame', 'The Avengers fight Thanos.', 2019, 'https://img.com/endgame.jpg'),
('IT', 'A demonic clown terrorizes children.', 2017, 'https://img.com/it.jpg'),
('Titanic', 'A love story aboard the Titanic.', 1997, 'https://img.com/titanic.jpg'),
('The Conjuring', 'Paranormal investigators confront evil.', 2013, 'https://img.com/conjuring.jpg'),
('Avatar', 'A marine explores an alien world.', 2009, 'https://img.com/avatar.jpg'),
('The Matrix', 'A hacker discovers reality is simulated.', 1999, 'https://img.com/matrix.jpg');

insert into  movie_genres (movie_id, genre_id) Values
(1, 6), (1, 8),
(2, 6), (2, 2),
(3, 1), (3, 8),
(4, 4),
(5, 1), (5, 2),
(6, 5), (6, 8),
(7, 7), (7, 4),
(8, 5), (8, 8),
(9, 2), (9, 6),
(10, 6), (10, 8);

insert into  friend_requests (sender_id, receiver_id, status) Values
(2, 3, 'PENDING'),
(3, 4, 'ACCEPTED'),
(5, 2, 'DECLINED');

insert into  friendships (user_id1, user_id2) Values
(3, 4),
(2, 5);

insert into  watchlist (user_id, movie_id, status) Values
(2, 1, 'COMPLETED'),
(2, 2, 'WATCHING'),
(2, 3, 'TO_WATCH'),
(3, 4, 'COMPLETED'),
(4, 1, 'WATCHING'),
(5, 6, 'TO_WATCH');

insert into  reviews (user_id, movie_id, rating, review_text) Values
(2, 1, 9, 'Mind blowing concept!'),
(3, 2, 10, 'Masterpiece of sci-fi.'),
(4, 4, 8, 'Amazing acting by Phoenix.'),
(5, 7, 9, 'Emotional and beautiful.'),
(2, 10, 8, 'Classic sci-fi.');

insert into  posts (movie_id, author_id, content) Values
(1, 2, 'Inception ending still confuses me.'),
(2, 3, 'Interstellar soundtrack is incredible!'),
(4, 4, 'Joker is a masterpiece.'),
(7, 5, 'Titanic never gets old.');

insert into  comments (post_id, author_id, content) Values
(1, 3, 'Same! Did he wake up or not?'),
(2, 2, 'Hans Zimmer is a legend.'),
(3, 5, 'Joaquin Phoenix nailed it.'),
(4, 3, 'One of my childhood favorites.');

insert into  post_likes (post_id, user_id) Values
(1, 3),
(2, 4),
(3, 5),
(4, 2);

insert into  events (host_user_id, movie_id, title, description, starts_at, ends_at, capacity) Values
(2, 1, 'Inception Watch Party', 'Join us to decode the movie.', '2025-01-20 19:00:00', '2025-01-20 22:00:00', 20),
(3, 5, 'Endgame Reunion', 'Relive the final battle!', '2025-01-25 18:00:00', '2025-01-25 21:00:00', 30),
(4, 7, 'Titanic Emotional Night', 'Bring tissues!', '2025-02-05 20:00:00', '2025-02-05 23:00:00', 15);

insert into  event_participants (event_id, user_id) Values
(1, 3),
(1, 4),
(2, 2),
(2, 5),
(3, 2),
(3, 3);

insert into  messages (sender_id, receiver_id, content) Values
(2, 3, 'Hey, want to watch Inception together?'),
(3, 2, 'Sure, sounds great!'),
(4, 5, 'Did you finish Joker?'),
(5, 4, 'Yes! It was insane.'),
(3, 4, 'Join my Endgame party!');

insert into  user_favorite_genres (user_id, genre_id) Values
(2, 6),
(2, 8),
(3, 1),
(3, 2),
(4, 4),
(5, 7),
(6, 3);

insert into  notifications (recipient_id, sender_id, type, reference_id, seen) Values
(2, 3, 'FRIEND_REQUEST', 1, FALSE),
(3, 2, 'LIKE', 1, FALSE),
(4, 5, 'COMMENT', 3, TRUE);

insert into  restricted_words (word) Values
('spoiler'),
('hate'),
('offensive'),
('racist'),
('abuse');

insert into  audit_log (admin_id, action, target_table, target_id) Values
(1, 'DELETED_POST', 'posts', 3),
(1, 'UPDATED_MOVIE', 'movies', 2),
(1, 'REMOVED_COMMENT', 'comments', 4);

-- select * from movies

-- ===========================================
-- 0. SCHEMA ENHANCEMENT FOR AGGREGATES
-- ===========================================

ALTER TABLE movies
  ADD COLUMN avg_rating   DECIMAL(3,2) NULL AFTER poster_url,
  ADD COLUMN review_count INT NOT NULL DEFAULT 0 AFTER avg_rating;

-- ===========================================
-- 1.1 VIEW: MOVIE RATINGS SUMMARY
-- ===========================================

CREATE OR REPLACE VIEW view_movie_ratings_summary AS
SELECT
    m.movie_id,
    m.title,
    m.release_year,
    COUNT(DISTINCT r.review_id)         AS total_reviews,
    AVG(r.rating)                       AS avg_rating,
    COUNT(DISTINCT w.user_id)           AS total_watchlisted
FROM movies m
LEFT JOIN reviews   r ON r.movie_id = m.movie_id
LEFT JOIN watchlist w ON w.movie_id = m.movie_id
GROUP BY
    m.movie_id,
    m.title,
    m.release_year;

-- ===========================================
-- 1.2 VIEW: USER ACTIVITY SUMMARY
-- ===========================================

CREATE OR REPLACE VIEW view_user_activity_summary AS
SELECT
    u.user_id,
    u.full_name,
    u.email,
    COUNT(DISTINCT r.review_id)                     AS total_reviews,
    COUNT(DISTINCT w.movie_id)                      AS total_watchlist_items,
    (
        COUNT(DISTINCT f.user_id2) +
        COUNT(DISTINCT f2.user_id1)
    )                                               AS total_friends
FROM users u
LEFT JOIN reviews      r  ON r.user_id = u.user_id
LEFT JOIN watchlist    w  ON w.user_id = u.user_id
LEFT JOIN friendships  f  ON f.user_id1 = u.user_id
LEFT JOIN friendships  f2 ON f2.user_id2 = u.user_id
GROUP BY
    u.user_id,
    u.full_name,
    u.email;
-- ===========================================
-- 2. STORED PROCEDURE: ADD/UPDATE REVIEW
--    & UPDATE MOVIE AVERAGE RATING
-- ===========================================

DELIMITER $$

CREATE PROCEDURE sp_add_or_update_review
(
    IN p_user_id    INT,
    IN p_movie_id   INT,
    IN p_rating     INT,
    IN p_review_text TEXT
)
BEGIN
    -- Ensure rating is between 1 and 10
    IF p_rating < 1 OR p_rating > 10 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Rating must be between 1 and 10';
    END IF;

    -- Insert or update the review (unique user+movie)
    INSERT INTO reviews (user_id, movie_id, rating, review_text, created_at, updated_at)
    VALUES (p_user_id, p_movie_id, p_rating, p_review_text, NOW(), NOW())
    ON DUPLICATE KEY UPDATE
        rating      = VALUES(rating),
        review_text = VALUES(review_text),
        updated_at  = NOW();

    -- Recompute aggregates for this movie
    UPDATE movies m
    JOIN (
        SELECT
            movie_id,
            AVG(rating) AS avg_rating,
            COUNT(*)    AS review_count
        FROM reviews
        WHERE movie_id = p_movie_id
        GROUP BY movie_id
    ) agg
      ON m.movie_id = agg.movie_id
    SET
        m.avg_rating   = agg.avg_rating,
        m.review_count = agg.review_count;
END$$

DELIMITER ;
CALL sp_add_or_update_review(2, 1, 9, 'Amazing movie!');

-- ===========================================
-- 3. FUNCTION: FRIEND-BASED AVG RATING
-- ===========================================

DELIMITER $$

CREATE FUNCTION fn_friend_avg_rating
(
    p_user_id  INT,
    p_movie_id INT
)
RETURNS DECIMAL(3,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_avg DECIMAL(3,2);

    SELECT AVG(r.rating)
    INTO v_avg
    FROM reviews r
    JOIN friendships f
      ON (
           (f.user_id1 = p_user_id AND f.user_id2 = r.user_id)
        OR (f.user_id2 = p_user_id AND f.user_id1 = r.user_id)
         )
    WHERE r.movie_id = p_movie_id;

    RETURN IFNULL(v_avg, 0.00);
END$$

DELIMITER ;
-- Friend-based scores for all movies for user_id = 2
SELECT
    m.movie_id,
    m.title,
    fn_friend_avg_rating(2, m.movie_id) AS friend_score
FROM movies m
ORDER BY friend_score DESC, m.title;

-- ===========================================
-- 4. TRIGGERS: MOVIE AUDIT TRAIL
-- ===========================================

DELIMITER $$

CREATE TRIGGER trg_movies_insert_audit
AFTER INSERT ON movies
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (admin_id, action, target_table, target_id, created_at)
    VALUES (1, 'CREATED_MOVIE', 'movies', NEW.movie_id, NOW());
END$$


CREATE TRIGGER trg_movies_update_audit
AFTER UPDATE ON movies
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (admin_id, action, target_table, target_id, created_at)
    VALUES (1, 'UPDATED_MOVIE', 'movies', NEW.movie_id, NOW());
END$$


CREATE TRIGGER trg_movies_delete_audit
AFTER DELETE ON movies
FOR EACH ROW
BEGIN
    INSERT INTO audit_log (admin_id, action, target_table, target_id, created_at)
    VALUES (1, 'DELETED_MOVIE', 'movies', OLD.movie_id, NOW());
END$$

DELIMITER ;


-- ===========================================
-- 5. VIEW: FRIEND-BASED MOVIE RECOMMENDATIONS
-- ===========================================

CREATE OR REPLACE VIEW view_friend_recommendations AS
SELECT
    u.user_id           AS target_user_id,
    m.movie_id,
    m.title,
    AVG(r.rating)       AS friend_avg_rating,
    COUNT(DISTINCT r.user_id) AS friend_reviewers
FROM users u
JOIN friendships f
     ON (f.user_id1 = u.user_id OR f.user_id2 = u.user_id)
JOIN users fr
     ON fr.user_id = CASE
                        WHEN f.user_id1 = u.user_id THEN f.user_id2
                        ELSE f.user_id1
                     END
JOIN reviews r
     ON r.user_id = fr.user_id
JOIN movies m
     ON m.movie_id = r.movie_id
LEFT JOIN watchlist w
       ON w.user_id = u.user_id
      AND w.movie_id = m.movie_id
WHERE w.movie_id IS NULL            -- movie not already on user’s watchlist
GROUP BY
    u.user_id,
    m.movie_id,
    m.title;

-- Friend-based recommendations for user_id = 2
SELECT *
FROM view_friend_recommendations
WHERE target_user_id = 2
ORDER BY friend_avg_rating DESC, friend_reviewers DESC;


-- ===========================================
-- 6. DATABASE ROLES: ADMIN VS GENERAL USER
-- ===========================================

-- Create DB users (change passwords as needed)
CREATE USER IF NOT EXISTS 'cine_admin'@'localhost' IDENTIFIED BY 'StrongAdminPass123!';
CREATE USER IF NOT EXISTS 'cine_user'@'localhost'  IDENTIFIED BY 'StrongUserPass123!';

-- Admin: full control over DB_project
GRANT ALL PRIVILEGES ON DB_project.* TO 'cine_admin'@'localhost';

-- General user: read-only most tables, limited write access
GRANT SELECT ON DB_project.* TO 'cine_user'@'localhost';

-- Allow user to manage their own social/activity data
GRANT INSERT, UPDATE, DELETE ON DB_project.reviews    TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.watchlist  TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.friend_requests TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.friendships     TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.posts      TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.comments   TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.event_participants TO 'cine_user'@'localhost';
GRANT INSERT, UPDATE, DELETE ON DB_project.messages   TO 'cine_user'@'localhost';

-- Example of REVOKE (for viva/demo):
-- Revoke delete on movies from normal user, if accidentally granted
REVOKE DELETE ON DB_project.movies FROM 'cine_user'@'localhost';





-- tabla: peliculalas
DROP TABLE IF EXISTS movies;
CREATE TABLE movies (
  id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT,
  year SMALLINT,
  poster VARCHAR(512),                   
  country VARCHAR(100),
  director VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- tabla: usuarios
DROP TABLE IF EXISTS users;
CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  join_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  bio TEXT,
  profile_icon VARCHAR(512),            -- URL o path a la imagen
  fave_movie INT NULL,                  -- null para q no hayan pedos si no se llena el campo
  hate_movie INT NULL,                  
  role ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (fave_movie),
  INDEX (hate_movie),
  CONSTRAINT fk_users_fave_movie FOREIGN KEY (fave_movie) REFERENCES movies(id) ON DELETE SET NULL,
  CONSTRAINT fk_users_hate_movie FOREIGN KEY (hate_movie) REFERENCES movies(id) ON DELETE SET NULL
) ENGINE=InnoDB;


-- tabla: generos
DROP TABLE IF EXISTS genres;
CREATE TABLE genres (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- tabla relacional: peliculalas y generos
DROP TABLE IF EXISTS movie_genres;
CREATE TABLE movie_genres (
  movie_id INT NOT NULL,
  genre_id INT NOT NULL,
  PRIMARY KEY (movie_id, genre_id),
  FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
  FOREIGN KEY (genre_id) REFERENCES genres(id) ON DELETE CASCADE
) ENGINE=InnoDB;


-- tabla relacional: peliculas vistas por tal usuario
DROP TABLE IF EXISTS watched;
CREATE TABLE watched (
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  watched_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, movie_id), -- duplicados no uwu
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- tabla: reviews
DROP TABLE IF EXISTS reviews;
CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  movie_id INT NOT NULL,
  user_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 10),
  title VARCHAR(255),
  body TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  UNIQUE KEY uq_user_movie_review (user_id, movie_id) -- solo se permite un review por usuario por pelicula
) ENGINE=InnoDB;

-- tabla: comenatiros para los reviews
DROP TABLE IF EXISTS comments;
CREATE TABLE comments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  review_id INT NOT NULL,
  user_id INT NOT NULL,
  body TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- tabla: listas the peliculalaes
DROP TABLE IF EXISTS movie_lists;
CREATE TABLE movie_lists (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- tabla: items de listas_d_peliculalesas
DROP TABLE IF EXISTS movie_list_items;
CREATE TABLE movie_list_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  list_id INT NOT NULL,
  movie_id INT NOT NULL,
  FOREIGN KEY (list_id) REFERENCES movie_lists(id) ON DELETE CASCADE,
  FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE,
  UNIQUE KEY uq_list_movie (list_id, movie_id)
) ENGINE=InnoDB;

-- calcula ratings a partir de vistas y rating promedio
DROP VIEW IF EXISTS movie_rating_summary;
CREATE VIEW movie_rating_summary AS
SELECT
  m.id AS movie_id,
  COALESCE(ROUND(AVG(r.rating),2), 0) AS avg_rating,
  COUNT(r.id) AS rating_count
FROM movies m
LEFT JOIN reviews r ON r.movie_id = m.id
GROUP BY m.id;


SET FOREIGN_KEY_CHECKS = 1;


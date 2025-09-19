-- Crear Base de Datos
DROP DATABASE IF EXISTS TikTokBasicDB;
CREATE DATABASE TikTokBasicDB;
USE TikTokBasicDB;

-- 2.1 Usuarios
CREATE TABLE Usuarios (
  id_usuario       INT AUTO_INCREMENT PRIMARY KEY,
  username         VARCHAR(30)  NOT NULL,
  email            VARCHAR(120) NOT NULL,
  fecha_registro   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  pais_origen      VARCHAR(60)  NOT NULL
);

-- 2.2 Videos
CREATE TABLE Videos (
  id_video            INT AUTO_INCREMENT PRIMARY KEY,      
  id_usuario          INT NOT NULL,
  titulo              VARCHAR(100) NOT NULL,
  descripcion         TEXT,
  fecha_publicacion   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  duracion_segundos   INT NOT NULL,
  FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario)
);

-- 2.3 Comentarios
CREATE TABLE Comentarios (
  id_comentario     INT AUTO_INCREMENT PRIMARY KEY,
  id_video          INT NOT NULL,
  id_usuario        INT NOT NULL,
  texto             TEXT NOT NULL,
  fecha_comentario  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_video)   REFERENCES Videos(id_video),
  FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario)
);

-- 2.4 Likes
CREATE TABLE Likes (
  id_like     INT AUTO_INCREMENT PRIMARY KEY,
  id_video    INT NOT NULL,
  id_usuario  INT NOT NULL,
  fecha_like  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_video)   REFERENCES Videos(id_video),
  FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario),
  UNIQUE KEY uq_like_1 (id_video, id_usuario)  
);

-- 2.5 Seguidores (quién sigue a quién)
CREATE TABLE Seguidores (
  id_seguidor        INT NOT NULL,
  id_seguido         INT NOT NULL,
  fecha_seguimiento  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_seguidor, id_seguido),
  FOREIGN KEY (id_seguidor) REFERENCES Usuarios(id_usuario),
  FOREIGN KEY (id_seguido)  REFERENCES Usuarios(id_usuario)
);

-- =========================================================
-- PASO 3: INSERTAR DATOS DE EJEMPLO (GENÉRICOS / RANDOM)
-- =========================================================

-- Usuarios (5 usuarios inventados)
INSERT INTO Usuarios (username, email, pais_origen) VALUES
  ('alex',  'alex@example.com',  'España'),
  ('sam',   'sam@example.com',   'Chile'),
  ('lucia', 'lucia@example.com', 'México'),
  ('mario', 'mario@example.com', 'Perú'),
  ('noa',   'noa@example.com',   'Argentina');

-- Videos (4 videos de ejemplo)
INSERT INTO Videos (id_usuario, titulo, descripcion, duracion_segundos) VALUES
  (1, 'Entrenamiento rápido',      'Rutina HIIT en casa',           600),
  (2, 'Receta de pan casero',      'Paso a paso muy fácil',         210),
  (3, 'Truco Excel básico',        'Combinar celdas y atajos',      120),
  (1, 'Vlog fin de semana',        'Paseo por la ciudad',           180);

-- Comentarios (5 comentarios de ejemplo)
INSERT INTO Comentarios (id_video, id_usuario, texto) VALUES
  (1, 2, '¡Me encantó la rutina!'),
  (1, 3, 'Muy útil, gracias.'),
  (2, 1, 'Ese pan se ve brutal.'),
  (3, 5, 'Buen tip para empezar.'),
  (4, 4, 'Qué buen plan de finde.');

-- Likes (algunos likes a varios videos)
INSERT INTO Likes (id_video, id_usuario) VALUES
  (1, 2), (1, 3), (1, 4), (1, 5),
  (2, 1), (2, 3),
  (3, 1), (3, 2), (3, 5),
  (4, 2), (4, 3);

-- Seguidores (quién sigue a quién)
INSERT INTO Seguidores (id_seguidor, id_seguido) VALUES
  (2, 1), (3, 1), (4, 1),
  (1, 2),
  (1, 3), (5, 3),
  (3, 5);

-- =========================================================
-- PASO 4: CONSULTAR LOS DATOS (básicas pedidas)
-- =========================================================

-- 4.1 Ver todos los usuarios
SELECT * FROM Usuarios;

-- 4.2 Ver todos los videos publicados
SELECT * FROM Videos;

-- 4.3 Ver los comentarios realizados en los videos
SELECT * FROM Comentarios;

-- 4.4 Ver todos los likes dados a los videos
SELECT * FROM Likes;

-- 4.5 Ver las relaciones de seguimiento entre los usuarios
SELECT * FROM Seguidores;

-- =========================================================
-- +3 QUERIES EXTRA (sencillas y útiles)
-- =========================================================

-- C1) Top de videos por número de likes (con título y autor)
SELECT v.id_video, v.titulo, u.username AS autor, COUNT(l.id_like) AS total_likes
FROM Videos v
JOIN Usuarios u ON u.id_usuario = v.id_usuario
LEFT JOIN Likes l ON l.id_video = v.id_video
GROUP BY v.id_video, v.titulo, u.username
ORDER BY total_likes DESC, v.id_video
LIMIT 3;

-- C2) Ranking de usuarios por cantidad de seguidores
SELECT u.id_usuario, u.username, COUNT(s.id_seguidor) AS seguidores
FROM Usuarios u
LEFT JOIN Seguidores s ON s.id_seguido = u.id_usuario
GROUP BY u.id_usuario, u.username
ORDER BY seguidores DESC, u.id_usuario;

-- C3) “Feed” simple: videos con conteo de likes y comentarios
SELECT v.id_video, v.titulo, u.username AS autor,
       (SELECT COUNT(*) FROM Likes       WHERE id_video = v.id_video) AS likes,
       (SELECT COUNT(*) FROM Comentarios WHERE id_video = v.id_video) AS comentarios
FROM Videos v
JOIN Usuarios u ON u.id_usuario = v.id_usuario
ORDER BY v.fecha_publicacion DESC;

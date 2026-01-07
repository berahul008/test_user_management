INSERT INTO users (id, username, email, password) VALUES (1, 'testuser', 'test@example.com', '$2a$10$Uo7w7r.v1vP0Q4jM9Q2uO.cK.x.j.2');
INSERT INTO user_roles (user_id, role) VALUES (1, 'ROLE_USER');
INSERT INTO users (id, username, email, password) VALUES (2, 'Admin', 'admin@example.com', '$2a$10$nQh4Jk2Q8q5L7w1V3M9o0u.cK.x.j.2');
INSERT INTO user_roles (user_id, role) VALUES (2, 'ROLE_ADMIN');
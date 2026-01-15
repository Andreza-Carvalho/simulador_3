CREATE DATABASE biblioteca_telos;
USE biblioteca_telos;

-- Tabelas
CREATE TABLE books (
    book_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100) NOT NULL,
    genre VARCHAR(50),
    published_year INT CHECK (published_year > 0)
);

CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE loans (
    loan_id INT IDENTITY(1,1) PRIMARY KEY,
    book_id INT NOT NULL,
    user_id INT NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE NULL,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

SELECT * FROM books;
SELECT * FROM users;
SELECT * FROM loans;

-- Adicionar livros (books)

INSERT INTO books (title, author, genre, published_year)
VALUES
('O Estrangeiro', 'Albert Camus', 'Filosofia', 1948),
('Lolita', 'Vladimir Nabokov', 'Romance', 1955),
('O Velho e o Mar', 'Ernest Hemingway', 'Romance', 1952),
('A Divina Comédia', 'Dante Alighieri', 'Poesia Épica', 1320),
('Os Miseráveis', 'Victor Hugo', 'Romance', 1862),
('O Processo', 'Franz Kafka', 'Ficção', 1926),
('Memórias Póstumas de Brás Cubas', 'Machado de Assis', 'Romance', 1882),
('A Guerra dos Tronos', 'George R. R. Martin', 'Fantasia', 1994);

--Atualizações

UPDATE books
SET published_year = 2020
WHERE book_id = 1;

-- Transação no banco de dados.
BEGIN TRANSACTION; --Tudo que foi feito depois do comando não será definitivo até “confirmar” (COMMIT).

--Excluir
DELETE FROM books 
WHERE book_id = 3;

-- Recuperação do dados que foi excluido se necessário.

ROLLBACK; -- Cancela todas as alterações feitas desde o BEGIN TRANSACTION.

-- Buscas

SELECT * FROM books WHERE title = 'O Estrangeiro';
SELECT * FROM books WHERE author = 'George R. R. Martin';
SELECT * FROM books WHERE genre = 'Ficção';

--Adicionar novos usuario

INSERT INTO users (name, email) 
VALUES
('Julia Silva', 'julia.silva@email.com'),
('Cristina Costa', 'cristina.costa@email.com'),
('Carla Carvalho', 'carla.carvalho@email.com'),
('Adilson Oliveira', 'adilson.oliveira@email.com'),
('Alice Santos', 'Alice.santos@email.com'),
('Luan Rocha', 'Luan.rocha@email.com'),
('Regislany Lima', 'regislany.lima@email.com');

-- Atualizações

UPDATE users
SET name = 'Julya Silva'
WHERE user_id = 1;

-- Transação no banco de dados.
BEGIN TRANSACTION; --Tudo que foi feito depois do comando não será definitivo até “confirmar” (COMMIT).

--Excluir
DELETE FROM users 
WHERE user_id = 7;

-- Recuperação do dados que foi excluido se necessário.
ROLLBACK; -- Cancela todas as alterações feitas desde o BEGIN TRANSACTION.

-- buscas 

SELECT * FROM users WHERE name = 'Cristina Costa';
SELECT * FROM users WHERE email = 'carla.carvalho@email.com';

-- Registros de empréstimos books

INSERT INTO loans (book_id, user_id,loan_date, return_date)
VALUES
(1, 1, '2026-01-03', '2026-01-10'),
(2, 2, '2026-01-05', '2026-01-12'),
(4, 3, '2026-01-07', '2026-01-11'),
(5, 4, '2026-01-08', NULL),
(6, 5, '2026-01-09', '2026-01-10'),
(7, 6, '2026-01-11', NULL),
(8, 6,'2026-01-12', NULL);

-- Registra devolução 
UPDATE Loans
SET return_date = '2026-01-10'
WHERE loan_id = 5;

--Disponibilidade de um livro antes de realizar um empréstimo.
SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN 'Indisponível'
        ELSE 'Disponível'
    END AS Status_Livro
FROM loans
WHERE book_id = 5
  AND return_date IS NULL;

---Relatorios 

--Livros emprestados e devolvidos.

SELECT 
    books.title AS Livro,
    users.name AS Usuario,
    loans.loan_date AS Data_Emprestimo,
    loans.return_date AS Data_Devolucao
FROM loans
JOIN books ON Loans.book_id = Books.book_id
JOIN users ON Loans.user_id = Users.user_id;

-- Livros atualmente emprestados

SELECT 
    books.title,
    users.name,
    loans.loan_date
FROM loans
JOIN books ON Loans.book_id = Books.book_id
JOIN users ON Loans.user_id = Users.user_id
WHERE loans.return_date IS NULL;

--Usuários com mais empréstimos

SELECT 
    users.name,
    COUNT(Loans.loan_id) AS Total_Emprestimos
FROM Users
JOIN Loans ON Users.user_id = Loans.user_id
GROUP BY Users.name
ORDER BY Total_Emprestimos DESC;

-- SUBQUERIES

-- Usuários com mais de 1 empréstimo
SELECT name
FROM Users
WHERE (
    SELECT COUNT(*)
    FROM Loans
    WHERE Loans.user_id = Users.user_id
) > 1;

-- Usuários com mais de 3 empréstimos 
SELECT name
FROM Users
WHERE (
    SELECT COUNT(*)
    FROM Loans
    WHERE Loans.user_id = Users.user_id
) > 3;

-- FUNCTION

CREATE FUNCTION TLoans (@user_id INT)
RETURNS INT
AS
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM loans
        WHERE user_id = @user_id
    );
END;






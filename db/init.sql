 CREATE TABLE IF NOT EXISTS authors (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS books (
    id SERIAL PRIMARY KEY,
    author_id INT NOT NULL REFERENCES authors(id),
    title VARCHAR(150) NOT NULL,
    published_year INT NOT NULL
);

INSERT INTO authors (name, country) VALUES
('George Orwell', 'United Kingdom'),
('J.K. Rowling', 'United Kingdom'),
('Frank Herbert', 'United States'),
('J.R.R. Tolkien', 'United Kingdom'),
('Orhan Pamuk', 'Turkey'),
('Haruki Murakami', 'Japan'),
('Isaac Asimov', 'United States'),
('Agatha Christie', 'United Kingdom'),
('Gabriel Garcia Marquez', 'Colombia'),
('Sabahattin Ali', 'Turkey');

INSERT INTO books (author_id, title, published_year) VALUES
(1, '1984', 1949),
(1, 'Animal Farm', 1945),
(2, 'Harry Potter and the Philosopher''s Stone', 1997),
(3, 'Dune', 1965),
(4, 'The Hobbit', 1937),
(4, 'The Fellowship of the Ring', 1954),
(5, 'Snow', 2002),
(6, 'Kafka on the Shore', 2002),
(7, 'Foundation', 1951),
(8, 'Murder on the Orient Express', 1934),
(9, 'One Hundred Years of Solitude', 1967),
(10, 'Madonna in a Fur Coat', 1943);

-- 1. Create schema example
CREATE SCHEMA IF NOT EXISTS example;

-- 2. Create table customer_example
CREATE TABLE example.customer_example (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    phone       VARCHAR(20),
    city        VARCHAR(50),
    country     VARCHAR(50) DEFAULT 'Brazil',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Insert 20 sample records
INSERT INTO example.customer_example (first_name, last_name, email, phone, city, country)
VALUES
('João', 'Silva', 'joao.silva@example.com', '(11) 99999-1111', 'São Paulo', 'Brazil'),
('Maria', 'Oliveira', 'maria.oliveira@example.com', '(21) 98888-2222', 'Rio de Janeiro', 'Brazil'),
('Pedro', 'Santos', 'pedro.santos@example.com', '(31) 97777-3333', 'Belo Horizonte', 'Brazil'),
('Ana', 'Souza', 'ana.souza@example.com', '(41) 96666-4444', 'Curitiba', 'Brazil'),
('Carlos', 'Pereira', 'carlos.pereira@example.com', '(51) 95555-5555', 'Porto Alegre', 'Brazil'),
('Fernanda', 'Costa', 'fernanda.costa@example.com', '(61) 94444-6666', 'Brasília', 'Brazil'),
('Lucas', 'Rodrigues', 'lucas.rodrigues@example.com', '(62) 93333-7777', 'Goiânia', 'Brazil'),
('Juliana', 'Almeida', 'juliana.almeida@example.com', '(71) 92222-8888', 'Salvador', 'Brazil'),
('Marcos', 'Lima', 'marcos.lima@example.com', '(81) 91111-9999', 'Recife', 'Brazil'),
('Patrícia', 'Gomes', 'patricia.gomes@example.com', '(85) 90000-0001', 'Fortaleza', 'Brazil'),
('Rafael', 'Barbosa', 'rafael.barbosa@example.com', '(11) 90000-0002', 'São Paulo', 'Brazil'),
('Beatriz', 'Ribeiro', 'beatriz.ribeiro@example.com', '(21) 90000-0003', 'Niterói', 'Brazil'),
('Tiago', 'Mendes', 'tiago.mendes@example.com', '(31) 90000-0004', 'Uberlândia', 'Brazil'),
('Larissa', 'Martins', 'larissa.martins@example.com', '(41) 90000-0005', 'Curitiba', 'Brazil'),
('Diego', 'Azevedo', 'diego.azevedo@example.com', '(51) 90000-0006', 'Canoas', 'Brazil'),
('Camila', 'Fernandes', 'camila.fernandes@example.com', '(61) 90000-0007', 'Brasília', 'Brazil'),
('Vinícius', 'Cardoso', 'vinicius.cardoso@example.com', '(62) 90000-0008', 'Goiânia', 'Brazil'),
('Tatiane', 'Teixeira', 'tatiane.teixeira@example.com', '(71) 90000-0009', 'Feira de Santana', 'Brazil'),
('Felipe', 'Dias', 'felipe.dias@example.com', '(81) 90000-0010', 'Olinda', 'Brazil'),
('Isabela', 'Nunes', 'isabela.nunes@example.com', '(85) 90000-0011', 'Fortaleza', 'Brazil');

-- 4. Query inserted data
SELECT * FROM example.customer_example;

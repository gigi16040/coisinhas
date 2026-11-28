
-- ============================================
-- 1. CRIAÇÃO DO BANCO DE DADOS
-- ============================================

CREATE DATABASE cafeteria;
USE cafeteria;


-- ============================================
-- 2. CRIAÇÃO DAS TABELAS
-- ============================================

-- Tabela de clientes
CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    data_cadastro DATE DEFAULT (CURRENT_DATE)
);

-- Tabela de funcionários
CREATE TABLE funcionarios (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo VARCHAR(50) NOT NULL,
    salario DECIMAL(10,2) NOT NULL,
    telefone VARCHAR(20),
    CHECK (salario >= 0)
);

-- Tabela de categorias
CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao VARCHAR(200)
);

-- Tabela de fornecedores
CREATE TABLE fornecedores (
    id_fornecedor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    email VARCHAR(100),
    endereco VARCHAR(200)
);

-- Tabela de produtos
CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(200),
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    id_categoria INT NOT NULL,

    FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria),

    CHECK (preco >= 0),
    CHECK (estoque >= 0)
);

-- Tabela de pedidos
CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT,
    id_funcionario INT NOT NULL,
    data_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Aberto', 'Concluido', 'Cancelado')
        DEFAULT 'Aberto',

    FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON DELETE SET NULL,

    FOREIGN KEY (id_funcionario)
        REFERENCES funcionarios(id_funcionario)
);

-- Tabela de itens do pedido
CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido)
        ON DELETE CASCADE,

    FOREIGN KEY (id_produto)
        REFERENCES produtos(id_produto),

    CHECK (quantidade > 0),
    CHECK (preco_unitario >= 0)
);

-- Tabela de pagamentos
CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    forma_pagamento ENUM(
        'Dinheiro',
        'Pix',
        'Cartao de Credito',
        'Cartao de Debito'
    ) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pendente', 'Pago', 'Estornado')
        DEFAULT 'Pendente',

    FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido),

    CHECK (valor >= 0)
);

-- Tabela de ingredientes
CREATE TABLE ingredientes (
    id_ingrediente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    unidade_medida VARCHAR(20) NOT NULL,
    quantidade_estoque DECIMAL(10,2) NOT NULL DEFAULT 0,
    id_fornecedor INT,

    FOREIGN KEY (id_fornecedor)
        REFERENCES fornecedores(id_fornecedor)
        ON DELETE SET NULL,

    CHECK (quantidade_estoque >= 0)
);

-- Relacionamento entre produtos e ingredientes
CREATE TABLE produto_ingrediente (
    id_produto INT NOT NULL,
    id_ingrediente INT NOT NULL,
    quantidade_utilizada DECIMAL(10,2) NOT NULL,

    PRIMARY KEY (id_produto, id_ingrediente),

    FOREIGN KEY (id_produto)
        REFERENCES produtos(id_produto),

    FOREIGN KEY (id_ingrediente)
        REFERENCES ingredientes(id_ingrediente),

    CHECK (quantidade_utilizada > 0)
);


-- ============================================
-- 3. INSERÇÃO DE DADOS (INSERT INTO)
-- ============================================


INSERT INTO clientes (nome, telefone, email) VALUES
('Ana Silva', '11987654321', 'ana@email.com'),
('Pedro Santos', '11976543210', 'pedro@email.com'),
('Mariana Oliveira', '11965432109', 'mariana@email.com'),
('Lucas Costa', '11954321098', 'lucas@email.com');


INSERT INTO funcionarios (nome, cargo, salario, telefone) VALUES
('Carla Souza', 'Atendente', 2200.00, '11911112222'),
('Roberto Lima', 'Barista', 2800.00, '11922223333'),
('Fernanda Alves', 'Gerente', 3500.00, '11933334444');


INSERT INTO categorias (nome, descricao) VALUES
('Cafés', 'Bebidas preparadas com café'),
('Bolos e Doces', 'Sobremesas e doces variados'),
('Salgados', 'Lanches e salgados'),
('Bebidas Geladas', 'Bebidas frias e refrescantes');


INSERT INTO fornecedores (nome, telefone, email, endereco) VALUES
('Cafe Brasil', '1133334444', 'contato@cafebrasil.com', 'São Paulo'),
('Doce Fornecedor', '1144445555', 'vendas@doce.com', 'Santo André'),
('Distribuidora Central', '1155556666', 'central@email.com', 'São Bernardo do Campo');


INSERT INTO produtos
(nome, descricao, preco, estoque, id_categoria) VALUES
('Café Expresso', 'Café expresso tradicional', 7.00, 100, 1),
('Cappuccino', 'Café com leite e espuma', 12.00, 80, 1),
('Latte', 'Café com leite vaporizado', 11.00, 70, 1),
('Bolo de Chocolate', 'Fatia de bolo de chocolate', 10.00, 30, 2),
('Brownie', 'Brownie de chocolate', 8.00, 40, 2),
('Pão de Queijo', 'Pão de queijo tradicional', 6.00, 60, 3),
('Croissant', 'Croissant de manteiga', 9.00, 35, 3),
('Frappuccino', 'Bebida gelada de café', 15.00, 50, 4);


INSERT INTO pedidos
(id_cliente, id_funcionario, status) VALUES
(1, 1, 'Concluido'),
(2, 2, 'Concluido'),
(3, 1, 'Aberto'),
(4, 3, 'Concluido');


INSERT INTO ingredientes
(nome, unidade_medida, quantidade_estoque, id_fornecedor) VALUES
('Café em grãos', 'kg', 20.00, 1),
('Leite', 'litro', 30.00, 3),
('Chocolate', 'kg', 15.00, 2),
('Açúcar', 'kg', 10.00, 3),
('Farinha de trigo', 'kg', 25.00, 2);


INSERT INTO produto_ingrediente VALUES
(1, 1, 0.02),
(2, 1, 0.02),
(2, 2, 0.15),
(3, 1, 0.02),
(3, 2, 0.20),
(4, 3, 0.10),
(4, 5, 0.08),
(5, 3, 0.08),
(6, 2, 0.05),
(7, 5, 0.10),
(8, 1, 0.02),
(8, 2, 0.20);


INSERT INTO itens_pedido
(id_pedido, id_produto, quantidade, preco_unitario) VALUES
(1, 1, 2, 7.00),
(1, 4, 1, 10.00),
(2, 2, 1, 12.00),
(2, 6, 2, 6.00),
(3, 5, 2, 8.00),
(4, 3, 1, 11.00),
(4, 7, 1, 9.00);


INSERT INTO pagamentos
(id_pedido, forma_pagamento, valor, status) VALUES
(1, 'Pix', 24.00, 'Pago'),
(2, 'Dinheiro', 24.00, 'Pago'),
(4, 'Cartao de Credito', 20.00, 'Pago');


SELECT * FROM produtos;


SELECT * FROM clientes;


SELECT nome, preco
FROM produtos
WHERE preco > 10.00;


SELECT nome, estoque
FROM produtos
WHERE estoque < 40;

SELECT nome, preco
FROM produtos
ORDER BY preco DESC;


SELECT
    p.nome AS produto,
    c.nome AS categoria,
    p.preco
FROM produtos p
INNER JOIN categorias c
    ON p.id_categoria = c.id_categoria;


SELECT
    pe.id_pedido,
    cl.nome AS cliente,
    f.nome AS funcionario,
    pe.data_pedido,
    pe.status
FROM pedidos pe
LEFT JOIN clientes cl
    ON pe.id_cliente = cl.id_cliente
INNER JOIN funcionarios f
    ON pe.id_funcionario = f.id_funcionario;


SELECT
    pe.id_pedido,
    cl.nome AS cliente,
    pr.nome AS produto,
    ip.quantidade,
    ip.preco_unitario,
    (ip.quantidade * ip.preco_unitario) AS subtotal
FROM pedidos pe
LEFT JOIN clientes cl
    ON pe.id_cliente = cl.id_cliente
INNER JOIN itens_pedido ip
    ON pe.id_pedido = ip.id_pedido
INNER JOIN produtos pr
    ON ip.id_produto = pr.id_produto;


SELECT
    p.nome AS produto,
    i.nome AS ingrediente,
    pi.quantidade_utilizada,
    i.unidade_medida
FROM produto_ingrediente pi
INNER JOIN produtos p
    ON pi.id_produto = p.id_produto
INNER JOIN ingredientes i
    ON pi.id_ingrediente = i.id_ingrediente;


-- ============================================
-- 6. FUNÇÕES DE AGRUPAMENTO
-- ============================================


SELECT
    c.nome AS categoria,
    COUNT(p.id_produto) AS quantidade_produtos
FROM categorias c
LEFT JOIN produtos p
    ON c.id_categoria = p.id_categoria
GROUP BY c.id_categoria, c.nome;


SELECT
    id_pedido,
    SUM(quantidade * preco_unitario) AS total_pedido
FROM itens_pedido
GROUP BY id_pedido;


SELECT
    p.nome,
    SUM(ip.quantidade) AS quantidade_vendida
FROM produtos p
INNER JOIN itens_pedido ip
    ON p.id_produto = ip.id_produto
GROUP BY p.id_produto, p.nome
ORDER BY quantidade_vendida DESC;


SELECT
    SUM(valor) AS faturamento_total
FROM pagamentos
WHERE status = 'Pago';


-- ============================================
-- 7. VIEW - VISÃO DOS PEDIDOS
-- ============================================

CREATE VIEW visualizacao_pedidos AS
SELECT
    pe.id_pedido,
    cl.nome AS cliente,
    f.nome AS funcionario,
    pe.data_pedido,
    pe.status,
    COALESCE(
        SUM(ip.quantidade * ip.preco_unitario), 0
    ) AS valor_total
FROM pedidos pe
LEFT JOIN clientes cl
    ON pe.id_cliente = cl.id_cliente
INNER JOIN funcionarios f
    ON pe.id_funcionario = f.id_funcionario
LEFT JOIN itens_pedido ip
    ON pe.id_pedido = ip.id_pedido
GROUP BY
    pe.id_pedido,
    cl.nome,
    f.nome,
    pe.data_pedido,
    pe.status;


SELECT * FROM visualizacao_pedidos;


-- ============================================
-- 8. TRIGGER - CONTROLE DE ESTOQUE
-- ============================================

DELIMITER //


CREATE TRIGGER verificar_estoque
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE estoque_atual INT;

    SELECT estoque INTO estoque_atual
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    IF estoque_atual < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente!';
    END IF;
END//


CREATE TRIGGER atualizar_estoque
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;
END//


CREATE TRIGGER devolver_estoque
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;
END//

DELIMITER ;


-- ============================================
-- 9. PROCEDURE - CONSULTAR TOTAL DO PEDIDO
-- ============================================

DELIMITER //

CREATE PROCEDURE consultar_total_pedido(
    IN codigo_pedido INT
)
BEGIN
    SELECT
        id_pedido,
        SUM(quantidade * preco_unitario) AS total
    FROM itens_pedido
    WHERE id_pedido = codigo_pedido
    GROUP BY id_pedido;
END//

DELIMITER ;


CALL consultar_total_pedido(1);


-- ============================================
-- 10. UPDATE - ATUALIZAÇÃO DE DADOS
-- ============================================


UPDATE produtos
SET preco = 8.00
WHERE id_produto = 1;


UPDATE clientes
SET telefone = '11999998888'
WHERE id_cliente = 1;


-- ============================================
-- 11. DELETE - EXCLUSÃO DE DADOS
-- ============================================

-- Excluir um cliente
DELETE FROM clientes
WHERE id_cliente = 4;


-- ============================================
-- 12. TRANSACTION E ROLLBACK
-- ============================================

START TRANSACTION;


UPDATE produtos
SET estoque = estoque - 5
WHERE id_produto = 1;


ROLLBACK;


SELECT nome, estoque
FROM produtos
WHERE id_produto = 1;


-- ============================================
-- 13. CONSULTA FINAL DO ESTOQUE
-- ============================================

SELECT
    nome AS produto,
    estoque AS quantidade_disponivel,
    preco
FROM produtos
ORDER BY nome;

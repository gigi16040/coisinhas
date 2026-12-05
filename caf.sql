
CREATE DATABASE IF NOT EXISTS coffees_place;
USE coffees_place;


CREATE TABLE clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    telefone VARCHAR(20),
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE categorias (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(60) NOT NULL UNIQUE,
    descricao VARCHAR(255)
);


CREATE TABLE produtos (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    id_categoria INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    descricao VARCHAR(255),
    preco DECIMAL(10,2) NOT NULL,
    estoque INT NOT NULL DEFAULT 0,
    imagem VARCHAR(255),
    disponivel BOOLEAN DEFAULT TRUE,

    CONSTRAINT fk_produto_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria),

    CONSTRAINT chk_produto_preco
        CHECK (preco >= 0),

    CONSTRAINT chk_produto_estoque
        CHECK (estoque >= 0)
);



CREATE TABLE pedidos (
    id_pedido INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    data_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM(
        'Pendente',
        'Em preparo',
        'Pronto',
        'Concluido',
        'Cancelado'
    ) DEFAULT 'Pendente',

    observacao VARCHAR(255),

    CONSTRAINT fk_pedido_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
);


CREATE TABLE itens_pedido (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,

    CONSTRAINT fk_item_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido),

    CONSTRAINT fk_item_produto
        FOREIGN KEY (id_produto)
        REFERENCES produtos(id_produto),

    CONSTRAINT chk_item_quantidade
        CHECK (quantidade > 0),

    CONSTRAINT chk_item_preco
        CHECK (preco_unitario >= 0)
);


CREATE TABLE pagamentos (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_pedido INT NOT NULL UNIQUE,

    forma_pagamento ENUM(
        'Pix',
        'Dinheiro',
        'Cartao de credito',
        'Cartao de debito'
    ) NOT NULL,

    status_pagamento ENUM(
        'Pendente',
        'Pago',
        'Estornado'
    ) DEFAULT 'Pendente',

    data_pagamento DATETIME,

    CONSTRAINT fk_pagamento_pedido
        FOREIGN KEY (id_pedido)
        REFERENCES pedidos(id_pedido)
);


INSERT INTO categorias (nome, descricao) VALUES
('Cafés', 'Cafés quentes e tradicionais'),
('Bolos e doces', 'Bolos, tortas e sobremesas'),
('Salgados', 'Croissants e outros salgados'),
('Bebidas geladas', 'Bebidas frias e refrescantes');


INSERT INTO produtos
(id_categoria, nome, descricao, preco, estoque, imagem)
VALUES
(1, 'Café Expresso', 'Café intenso e tradicional', 7.00, 50, 'cafe-expresso.jpg'),
(1, 'Cappuccino', 'Café com leite e espuma cremosa', 12.00, 40, 'cappuccino.jpg'),
(1, 'Café com Leite', 'Café tradicional com leite', 9.00, 35, NULL),
(2, 'Bolo de Chocolate', 'Fatia de bolo de chocolate', 10.00, 20, NULL),
(2, 'Brownie', 'Brownie de chocolate', 8.00, 25, NULL),
(3, 'Croissant', 'Croissant amanteigado', 9.00, 30, 'croissant.jpg'),
(3, 'Pão de Queijo', 'Pão de queijo tradicional', 6.00, 45, NULL),
(4, 'Frappuccino', 'Bebida gelada de café', 15.00, 20, NULL),
(4, 'Suco de Laranja', 'Suco natural de laranja', 8.00, 25, NULL);


INSERT INTO clientes (nome, email, telefone) VALUES
('Ana Silva', 'ana@email.com', '11999990001'),
('Pedro Santos', 'pedro@email.com', '11999990002'),
('Mariana Oliveira', 'mariana@email.com', '11999990003');


DELIMITER $$


CREATE TRIGGER verificar_estoque
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE estoque_atual INT;
    DECLARE status_atual VARCHAR(30);

    SELECT estoque
    INTO estoque_atual
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    SELECT status
    INTO status_atual
    FROM pedidos
    WHERE id_pedido = NEW.id_pedido;

    IF status_atual <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Só é possível adicionar itens a pedidos pendentes';
    END IF;

    IF estoque_atual IS NULL OR estoque_atual < NEW.quantidade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente para este produto';
    END IF;
END$$



CREATE TRIGGER diminuir_estoque
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;
END$$


CREATE TRIGGER verificar_alteracao_item
BEFORE UPDATE ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE status_atual VARCHAR(30);
    DECLARE estoque_atual INT;

    SELECT status
    INTO status_atual
    FROM pedidos
    WHERE id_pedido = OLD.id_pedido;

    IF status_atual <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Não é possível alterar itens deste pedido';
    END IF;

    IF NEW.id_produto <> OLD.id_produto
       OR NEW.id_pedido <> OLD.id_pedido THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Não é permitido trocar o produto ou o pedido do item';
    END IF;

    SELECT estoque
    INTO estoque_atual
    FROM produtos
    WHERE id_produto = OLD.id_produto;

    IF NEW.quantidade > OLD.quantidade
       AND estoque_atual < (NEW.quantidade - OLD.quantidade) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Estoque insuficiente para aumentar a quantidade';
    END IF;
END$$



CREATE TRIGGER atualizar_estoque_item
AFTER UPDATE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque - (NEW.quantidade - OLD.quantidade)
    WHERE id_produto = NEW.id_produto;
END$$



CREATE TRIGGER verificar_exclusao_item
BEFORE DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE status_atual VARCHAR(30);

    SELECT status
    INTO status_atual
    FROM pedidos
    WHERE id_pedido = OLD.id_pedido;

    IF status_atual <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Não é possível excluir itens deste pedido';
    END IF;
END$$


CREATE TRIGGER devolver_estoque_item
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;
END$$


CREATE TRIGGER devolver_estoque_cancelamento
AFTER UPDATE ON pedidos
FOR EACH ROW
BEGIN
    IF NEW.status = 'Cancelado'
       AND OLD.status <> 'Cancelado' THEN

        UPDATE produtos p
        INNER JOIN (
            SELECT id_produto, SUM(quantidade) AS total
            FROM itens_pedido
            WHERE id_pedido = NEW.id_pedido
            GROUP BY id_produto
        ) itens ON p.id_produto = itens.id_produto
        SET p.estoque = p.estoque + itens.total;

        UPDATE pagamentos
        SET status_pagamento = 'Estornado'
        WHERE id_pedido = NEW.id_pedido
          AND status_pagamento = 'Pago';

    END IF;
END$$

DELIMITER ;



INSERT INTO pedidos (id_cliente, observacao)
VALUES (1, 'Pedido de exemplo');

INSERT INTO itens_pedido
(id_pedido, id_produto, quantidade, preco_unitario)
VALUES
(1, 1, 2, 7.00),
(1, 6, 1, 9.00);

INSERT INTO pagamentos
(id_pedido, forma_pagamento)
VALUES
(1, 'Pix');



DELIMITER $$

CREATE PROCEDURE concluir_pedido(IN pedido INT)
BEGIN
    DECLARE status_atual VARCHAR(30);
    DECLARE quantidade_pedido INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO quantidade_pedido
    FROM pedidos
    WHERE id_pedido = pedido;

    IF quantidade_pedido = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pedido não encontrado';
    END IF;

    SELECT status
    INTO status_atual
    FROM pedidos
    WHERE id_pedido = pedido
    FOR UPDATE;

    IF status_atual <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Somente pedidos pendentes podem ser concluídos';
    END IF;

    UPDATE pedidos
    SET status = 'Concluido'
    WHERE id_pedido = pedido;

    COMMIT;
END$$


CREATE PROCEDURE cancelar_pedido(IN pedido INT)
BEGIN
    DECLARE status_atual VARCHAR(30);
    DECLARE quantidade_pedido INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT COUNT(*)
    INTO quantidade_pedido
    FROM pedidos
    WHERE id_pedido = pedido;

    IF quantidade_pedido = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Pedido não encontrado';
    END IF;

    SELECT status
    INTO status_atual
    FROM pedidos
    WHERE id_pedido = pedido
    FOR UPDATE;

    IF status_atual <> 'Pendente' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Somente pedidos pendentes podem ser cancelados';
    END IF;

    UPDATE pedidos
    SET status = 'Cancelado'
    WHERE id_pedido = pedido;

    COMMIT;
END$$

DELIMITER ;


CREATE VIEW visualizacao_pedidos AS
SELECT
    p.id_pedido,
    c.nome AS cliente,
    p.data_pedido,
    p.status,
    COALESCE(SUM(ip.quantidade * ip.preco_unitario), 0)
        AS valor_total
FROM pedidos p
INNER JOIN clientes c
    ON p.id_cliente = c.id_cliente
LEFT JOIN itens_pedido ip
    ON p.id_pedido = ip.id_pedido
GROUP BY
    p.id_pedido,
    c.nome,
    p.data_pedido,
    p.status;


CREATE VIEW cardapio_disponivel AS
SELECT
    p.id_produto,
    p.nome AS produto,
    c.nome AS categoria,
    p.descricao,
    p.preco,
    p.imagem
FROM produtos p
INNER JOIN categorias c
    ON p.id_categoria = c.id_categoria
WHERE p.disponivel = TRUE
  AND p.estoque > 0;





SELECT
    p.nome AS produto,
    c.nome AS categoria,
    p.preco,
    p.estoque
FROM produtos p
INNER JOIN categorias c
    ON p.id_categoria = c.id_categoria;



SELECT
    p.id_pedido,
    c.nome AS cliente,
    p.data_pedido,
    p.status
FROM pedidos p
INNER JOIN clientes c
    ON p.id_cliente = c.id_cliente;



SELECT
    p.id_pedido,
    c.nome AS cliente,
    pr.nome AS produto,
    ip.quantidade,
    ip.preco_unitario,
    (ip.quantidade * ip.preco_unitario) AS subtotal
FROM pedidos p
INNER JOIN clientes c
    ON p.id_cliente = c.id_cliente
INNER JOIN itens_pedido ip
    ON p.id_pedido = ip.id_pedido
INNER JOIN produtos pr
    ON ip.id_produto = pr.id_produto;



SELECT
    p.id_pedido,
    c.nome AS cliente,
    p.status,
    COALESCE(SUM(ip.quantidade * ip.preco_unitario), 0) AS total
FROM pedidos p
INNER JOIN clientes c
    ON p.id_cliente = c.id_cliente
LEFT JOIN itens_pedido ip
    ON p.id_pedido = ip.id_pedido
GROUP BY p.id_pedido, c.nome, p.status;



SELECT nome, estoque
FROM produtos
WHERE estoque <= 10;



SELECT
    pr.nome AS produto,
    SUM(ip.quantidade) AS quantidade_vendida
FROM itens_pedido ip
INNER JOIN produtos pr
    ON ip.id_produto = pr.id_produto
INNER JOIN pedidos p
    ON ip.id_pedido = p.id_pedido
WHERE p.status <> 'Cancelado'
GROUP BY pr.id_produto, pr.nome
ORDER BY quantidade_vendida DESC;



SELECT
    SUM(ip.quantidade * ip.preco_unitario) AS faturamento
FROM pedidos p
INNER JOIN itens_pedido ip
    ON p.id_pedido = ip.id_pedido
WHERE p.status = 'Concluido';



SELECT
    status,
    COUNT(*) AS quantidade
FROM pedidos
GROUP BY status;



SELECT * FROM cardapio_disponivel;



SELECT * FROM visualizacao_pedidos;



START TRANSACTION;

UPDATE produtos
SET preco = 99.90
WHERE id_produto = 1;


ROLLBACK;

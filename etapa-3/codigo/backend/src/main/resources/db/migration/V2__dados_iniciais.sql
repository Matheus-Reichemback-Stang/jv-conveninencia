-- Dados iniciais (EAP 3.1.2). O cardápio real é cadastrado na implantação (5.2.3).
-- Os preços abaixo são exemplos e devem ser ajustados pela sócia no painel.

INSERT INTO categoria (nome, ordem) VALUES
    ('Drinks e copões', 1),
    ('Cervejas', 2),
    ('Sem álcool', 3),
    ('Espetinhos', 4),
    ('Salgados', 5);

INSERT INTO produto (categoria_id, nome, descricao, preco) VALUES
    ((SELECT id FROM categoria WHERE ordem = 1), 'Copão de gin tropical', 'Gin, energético e frutas', 25.00),
    ((SELECT id FROM categoria WHERE ordem = 1), 'Caipirinha de limão', 'Cachaça, limão e açúcar', 15.00),
    ((SELECT id FROM categoria WHERE ordem = 1), 'Drink de vodka com frutas vermelhas', NULL, 20.00),
    ((SELECT id FROM categoria WHERE ordem = 2), 'Cerveja long neck', NULL, 9.00),
    ((SELECT id FROM categoria WHERE ordem = 2), 'Cerveja lata 350 ml', NULL, 6.00),
    ((SELECT id FROM categoria WHERE ordem = 3), 'Refrigerante lata', NULL, 6.00),
    ((SELECT id FROM categoria WHERE ordem = 3), 'Água mineral', NULL, 4.00),
    ((SELECT id FROM categoria WHERE ordem = 3), 'Energético', NULL, 12.00),
    ((SELECT id FROM categoria WHERE ordem = 4), 'Espetinho de carne', NULL, 10.00),
    ((SELECT id FROM categoria WHERE ordem = 4), 'Espetinho de frango', NULL, 9.00),
    ((SELECT id FROM categoria WHERE ordem = 4), 'Espetinho de queijo coalho', NULL, 9.00),
    ((SELECT id FROM categoria WHERE ordem = 5), 'Coxinha', NULL, 7.00),
    ((SELECT id FROM categoria WHERE ordem = 5), 'Pastel de carne', NULL, 8.00);

-- 20 cartões de comanda. O QR Code leva o código aleatório, nunca só o número (melhoria M05).
INSERT INTO comanda (numero, codigo_qr) VALUES
    (1, '5c974416-b7d4-4e8d-839e-d48a01b91b47'),
    (2, '8815a98d-fc56-4b22-8621-d07e493eb300'),
    (3, '76d10880-fcca-459b-9bcd-2bd2757082cb'),
    (4, 'b0f8afc6-d875-4007-ab8c-cfd843e1d2ea'),
    (5, '95e0a5b0-ca8a-400a-9c0b-850fb9c86c47'),
    (6, '8eb31fb6-74c8-4622-ae93-ae05b2d12120'),
    (7, '68a4d944-c979-4f87-84d7-63ad56e46c99'),
    (8, '7a891bf2-cf41-4123-a90e-8d512188b7c7'),
    (9, '9a7bc15f-a9fa-4d8b-8cdb-22acc10d5ea4'),
    (10, 'fdd92f1e-4794-4388-9fbd-f4a598fcc478'),
    (11, 'ee1e3a40-1b73-41c2-8132-b1619228feea'),
    (12, 'a6487b16-6d26-4d90-bf0a-53e694b18c96'),
    (13, '56ab124a-536c-4822-a4d4-ce2aabd5954f'),
    (14, '2aa90ca4-895d-4b20-9eba-673ecddbd5e9'),
    (15, '6e0612ea-b93e-455d-9a17-93f17f6fdea3'),
    (16, '37c84120-233c-4733-a057-743caa413fb5'),
    (17, '312c132d-1943-4d6c-915d-a79ea237c97d'),
    (18, 'c8c9624f-207e-4fa7-8b52-32cf709b4ae8'),
    (19, '98ff8bda-7ccd-4fe0-8881-12e475eecf41'),
    (20, '408ac5c6-f6d0-41fe-905c-8fe9b6cd4351');

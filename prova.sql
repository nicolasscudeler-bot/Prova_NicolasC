CREATE TABLE jogadores (
    id_jogador SERIAL PRIMARY KEY,
    nomedojogo VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    senha VARCHAR(100) NOT NULL,
    status VARCHAR(10) DEFAULT 'ativo'
        CHECK (status IN ('ativo', 'inativo', 'banido')),
    data_cadastro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE modalidades (
    id_modalidade SERIAL PRIMARY KEY,
    nome VARCHAR(50) UNIQUE NOT NULL,
    categoria VARCHAR(50) NOT NULL
);

CREATE TABLE torneios (
    id_torneio SERIAL PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    id_modalidade INT NOT NULL REFERENCES modalidades(id_modalidade),
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'aberto'
        CHECK (status IN ('aberto', 'em andamento', 'finalizado')),
    CHECK (data_fim >= data_inicio)
);

CREATE TABLE inscricoes (
    id_inscricao SERIAL PRIMARY KEY,
    id_jogador INT NOT NULL REFERENCES jogadores(id_jogador),
    id_torneio INT NOT NULL REFERENCES torneios(id_torneio),
    data_inscricao DATE DEFAULT CURRENT_DATE,
    status VARCHAR(20) DEFAULT 'confirmada',
    UNIQUE (id_jogador, id_torneio)
);

CREATE TABLE partidas (
    id_partida SERIAL PRIMARY KEY,
    id_torneio INT NOT NULL REFERENCES torneios(id_torneio),
    id_jogador_responsavel INT NOT NULL REFERENCES jogadores(id_jogador),
    titulo_partida VARCHAR(100) NOT NULL,
    data_agendada TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'agendada'
        CHECK (status IN ('agendada', 'em andamento', 'finalizada', 'cancelada')),
    data_criacao TIMESTAMP
);

CREATE TABLE historico_partidas (
    id_historico SERIAL PRIMARY KEY,
    id_partida INT NOT NULL REFERENCES partidas(id_partida),
    acao VARCHAR(50) NOT NULL,
    descricao TEXT,
    data_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO jogadores (nomedojogo, email, senha, status) VALUES
('Nicolas10', 'nicolas@email.com', '123456', 'ativo'),
('GamerPro', 'gamer@email.com', '123456', 'ativo'),
('ShadowX', 'shadow@email.com', '123456', 'inativo');

INSERT INTO modalidades (nome, categoria) VALUES
('Valorant', 'FPS'),
('FIFA 26', 'Esporte'),
('Counter Strike 2', 'FPS');

INSERT INTO torneios (titulo, id_modalidade, data_inicio, data_fim) VALUES
('Copa Valorant', 1, '2026-12-01', '2026-12-10'),
('Copa FIFA', 2, '2026-12-05', '2026-12-15'),
('Campeonato CS2', 3, '2026-12-10', '2026-12-20');

INSERT INTO inscricoes (id_jogador, id_torneio) VALUES
(1, 1),
(2, 2),
(3, 3);

CREATE OR REPLACE VIEW vw_painel_principal AS
SELECT
    j.nickname,
    p.titulo_partida,
    m.categoria,
    p.data_agendada,
    p.status
FROM partidas p
INNER JOIN jogadores j
    ON p.id_jogador_responsavel = j.id_jogador
INNER JOIN torneios t
    ON p.id_torneio = t.id_torneio
INNER JOIN modalidades m
    ON t.id_modalidade = m.id_modalidade;

CREATE OR REPLACE VIEW vw_cronograma_partidas AS
SELECT
    p.id_partida,
    p.titulo_partida,
    j.nickname,
    p.data_agendada,
    p.status,
    (p.data_agendada::DATE - CURRENT_DATE) AS dias_restantes
FROM partidas p
INNER JOIN jogadores j
    ON p.id_jogador_responsavel = j.id_jogador
ORDER BY p.data_agendada ASC;

SELECT * FROM fn_buscar_jogadores('Nicolas');
SELECT * FROM vw_painel_principal;
SELECT * FROM vw_cronograma_partidas;
SELECT * FROM historico_partidas;

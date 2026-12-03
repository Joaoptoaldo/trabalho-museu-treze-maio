USE museutrezemaio2_teste;

DROP TEMPORARY TABLE IF EXISTS tmp_check_item_acervo;
DROP TEMPORARY TABLE IF EXISTS tmp_check_livro;
DROP TEMPORARY TABLE IF EXISTS tmp_check_revista;

CREATE TEMPORARY TABLE tmp_check_item_acervo
LIKE item_acervo;

CREATE TEMPORARY TABLE tmp_check_livro
LIKE livro;

CREATE TEMPORARY TABLE tmp_check_revista
LIKE revista;

-- 1. Testa os limites de número de páginas
INSERT INTO tmp_check_item_acervo (
    idioma, localizacao_acervo, numero_paginas,
    status, tipo, titulo, visibilidade_notas
)
VALUES
('Português', 'Teste', 0, 'Ativo', 'Livro',
 'Teste mínimo páginas', b'0'),

('Português', 'Teste', 99999, 'Ativo', 'Livro',
 'Teste máximo páginas', b'0');

SELECT
    COUNT(*) AS registros_aceitos,
    MIN(numero_paginas) AS menor_valor,
    MAX(numero_paginas) AS maior_valor
FROM tmp_check_item_acervo;
-- Esperado: 2 registros, mínimo 0 e máximo 99999

-- 2. Testa os limites de ano dos livros
INSERT INTO tmp_check_livro (
    ano_publicacao, ativo, codigo_livro,
    edicao, ilustrado, id_item_acervo
)
VALUES
(1, b'1', 'TESTE-LIVRO-MIN', 'Teste', b'0', 1),
(9999, b'1', 'TESTE-LIVRO-MAX', 'Teste', b'0', 2);

SELECT
    COUNT(*) AS registros_aceitos,
    MIN(ano_publicacao) AS menor_ano,
    MAX(ano_publicacao) AS maior_ano
FROM tmp_check_livro;
-- Esperado: 2 registros, ano mínimo 1 e máximo 9999

-- 3. Testa os limites de ano e mês das revistas
INSERT INTO tmp_check_revista (
    issn, ano, ativo, codigo_revista,
    edicao, mes, id_item_acervo
)
VALUES
(NULL, 1, b'1', 'TESTE-REVISTA-MIN',
 'Teste', 1, 1),

(NULL, 9999, b'1', 'TESTE-REVISTA-MAX',
 'Teste', 12, 2);

SELECT
    COUNT(*) AS registros_aceitos,
    MIN(ano) AS menor_ano,
    MAX(ano) AS maior_ano,
    MIN(mes) AS menor_mes,
    MAX(mes) AS maior_mes
FROM tmp_check_revista;
-- Esperado: 2 registros, anos entre 1 e 9999 e meses entre 1 e 12

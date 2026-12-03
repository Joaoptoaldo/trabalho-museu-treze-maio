USE museutrezemaio2_teste;

-- ============================================================
-- MELHORIA 03 - VIEW DE CONSULTA CONSOLIDADA DO CATÁLOGO
--
-- Objetivo:
-- Centralizar informações gerais, editora e dados específicos
-- dos livros, revistas e jornais.
--
-- Resultado esperado:
-- Uma linha por registro de item_acervo.
-- ============================================================

CREATE OR REPLACE VIEW vw_catalogo_acervo AS
SELECT
    -- Informações gerais
    ia.id_item_acervo,
    ia.titulo,
    ia.subtitulo,
    ia.tipo,
    ia.descricao,
    ia.idioma,
    ia.numero_paginas,
    ia.status AS status_acervo,
    ia.localizacao_acervo,

    -- Editora
    e.nome AS editora_nome,
    e.cidade AS editora_cidade,
    e.estado AS editora_estado,
    e.pais AS editora_pais,

    -- Informações específicas de livros
    l.codigo_livro,
    l.ano_publicacao,
    l.edicao AS edicao_livro,
    l.ilustrado,
    l.isbn,

    -- Informações específicas de revistas
    r.codigo_revista,
    r.issn,
    r.ano AS ano_revista,
    r.mes AS mes_revista,
    r.edicao AS edicao_revista,
    r.periodicidade,
    r.volume,

    -- Informações específicas de jornais
    j.codigo_jornal,
    j.data AS data_jornal,
    j.edicao AS edicao_jornal,
    j.cidade AS jornal_cidade,
    j.estado AS jornal_estado,
    j.pais AS jornal_pais

FROM item_acervo AS ia

LEFT JOIN editora AS e
    ON e.id_editora = ia.id_editora

LEFT JOIN livro AS l
    ON l.id_item_acervo = ia.id_item_acervo

LEFT JOIN revista AS r
    ON r.id_item_acervo = ia.id_item_acervo

LEFT JOIN jornal AS j
    ON j.id_item_acervo = ia.id_item_acervo;

-- Resultado esperado: a view aparece como VIEW
SHOW FULL TABLES
WHERE Tables_in_museutrezemaio2_teste = 'vw_catalogo_acervo';

-- Demonstra o resultado na prática
-- Resultado esperado: apresentar informações gerais, editora e campos específicos dos diferentes materiais
SELECT *
FROM vw_catalogo_acervo
ORDER BY tipo, titulo
LIMIT 20;





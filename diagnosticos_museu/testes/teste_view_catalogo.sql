USE museutrezemaio2_teste;

-- 1. Verificar existência da VIEW
SELECT
    TABLE_NAME
FROM information_schema.VIEWS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'vw_catalogo_acervo';


-- 2. Comparar a quantidade de registros
SELECT
    (SELECT COUNT(*) FROM item_acervo) AS total_itens,
    (SELECT COUNT(*) FROM vw_catalogo_acervo) AS total_view;


-- 3. Verificar duplicidades
-- Resultado esperado: nenhuma linha.
SELECT
    id_item_acervo,
    COUNT(*) AS ocorrencias
FROM vw_catalogo_acervo
GROUP BY id_item_acervo
HAVING COUNT(*) > 1;


-- 4. Conferir os dados específicos dos subtipos
-- Resultado esperado: nenhuma linha.
SELECT
    id_item_acervo,
    titulo,
    tipo
FROM vw_catalogo_acervo
WHERE
       (tipo = 'Livro'
        AND (codigo_livro IS NULL
             OR codigo_revista IS NOT NULL
             OR codigo_jornal IS NOT NULL))

    OR (tipo = 'Revista'
        AND (codigo_revista IS NULL
             OR codigo_livro IS NOT NULL
             OR codigo_jornal IS NOT NULL))

    OR (tipo = 'Jornal'
        AND (codigo_jornal IS NULL
             OR codigo_livro IS NOT NULL
             OR codigo_revista IS NOT NULL));


-- 5. Verificar se materiais sem editora foram preservados
SELECT
    (SELECT COUNT(*)
     FROM item_acervo
     WHERE id_editora IS NULL) AS itens_sem_editora,

    (SELECT COUNT(*)
     FROM vw_catalogo_acervo
     WHERE editora_nome IS NULL) AS itens_sem_editora_na_view;


-- 6. Conferir a distribuição dos materiais
SELECT
    tipo,
    COUNT(*) AS quantidade
FROM vw_catalogo_acervo
GROUP BY tipo
ORDER BY tipo;

-- ============================================================
-- STATUS: APLICADA no banco museutrezemaio2_teste.
-- Verificado via information_schema: PK composta presente
-- (id_item_acervo, id_colaborador), NON_UNIQUE = 0.
-- Este script é mantido como referência histórica e como
-- caminho seguro de aplicação em ambientes novos (é idempotente).
-- ============================================================
USE museutrezemaio2_teste;

-- ------------------------------------------------------------
-- VERIFICACAO DE IDEMPOTENCIA
-- A PK composta pode já existir no banco. Este bloco só aplica
-- o ALTER se a PK ainda NÃO estiver presente, evitando
-- ERROR 1068 (Multiple primary key defined).
-- ------------------------------------------------------------
SET @pk_existe := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA    = 'museutrezemaio2_teste'
      AND TABLE_NAME      = 'item_acervo_colaborador'
      AND CONSTRAINT_TYPE = 'PRIMARY KEY'
);

SET @sql := IF(@pk_existe = 0,
    'ALTER TABLE item_acervo_colaborador ADD PRIMARY KEY (id_item_acervo, id_colaborador)',
    'SELECT ''PK ja existe - nenhuma acao necessaria'' AS resultado'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

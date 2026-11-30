USE museutrezemaio2_teste;

-- Impedir relacionamentos duplicados entre itens e assuntos
SET @pk_existe := (
    SELECT COUNT(*) FROM information_schema.TABLE_CONSTRAINTS
    WHERE TABLE_SCHEMA    = 'museutrezemaio2_teste'
      AND TABLE_NAME      = 'item_acervo_assunto'
      AND CONSTRAINT_TYPE = 'PRIMARY KEY'
);
SET @sql := IF(@pk_existe = 0,
    'ALTER TABLE item_acervo_assunto ADD PRIMARY KEY (id_item_acervo, id_assunto)',
    'SELECT ''PK ja existe - nenhuma acao necessaria'' AS resultado'
);
PREPARE stmt FROM @sql; 
EXECUTE stmt; 
DEALLOCATE PREPARE stmt;

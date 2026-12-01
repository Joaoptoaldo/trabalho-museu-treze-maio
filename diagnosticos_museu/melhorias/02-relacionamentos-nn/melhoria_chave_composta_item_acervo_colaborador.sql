-- ============================================================
-- Impede relacionamentos duplicados entre itens do acervo e
-- colaboradores (mesmo par inserido mais de uma vez).
--
-- Será substituída por migration Flyway; até então, NÃO
-- reaplicar (ALTER direto falha com ERROR 1068 em reaplicação).
-- ============================================================
USE museutrezemaio2_teste;

ALTER TABLE item_acervo_colaborador
ADD PRIMARY KEY (id_item_acervo, id_colaborador);
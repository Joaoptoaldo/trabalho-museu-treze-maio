-- ============================================================
-- Impede relacionamentos duplicados entre itens do acervo e
-- assuntos (mesmo par inserido mais de uma vez).
-- ============================================================
USE museutrezemaio2_teste;

ALTER TABLE item_acervo_assunto
ADD PRIMARY KEY (id_item_acervo, id_assunto);
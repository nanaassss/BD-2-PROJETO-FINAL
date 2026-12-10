-- T2: versão inicial (com problema).
-- Abrir DUAS conexões e executar um passo de cada vez, na ordem numerada.
-- NÃO rodar este arquivo inteiro de uma vez.

-- [1] SESSÃO A
BEGIN;
SELECT COUNT(*) AS inscricoes_ativas
FROM lab_inscricoes.inscricoes
WHERE id_atividade = 1 AND situacao = 'ativa';

-- [2] SESSÃO B
BEGIN;
SELECT COUNT(*) AS inscricoes_ativas
FROM lab_inscricoes.inscricoes
WHERE id_atividade = 1 AND situacao = 'ativa';

-- [3] SESSÃO A (viu 0, então inscreve o estudante 1)
INSERT INTO lab_inscricoes.inscricoes (id_estudante, id_atividade) VALUES (1, 1);

-- [4] SESSÃO B (também viu 0, inscreve o estudante 2)
INSERT INTO lab_inscricoes.inscricoes (id_estudante, id_atividade) VALUES (2, 1);

-- [5] SESSÃO A
COMMIT;

-- [6] SESSÃO B
COMMIT;

-- [7] qualquer sessão: conferir (esperado 1, aparece 2)
SELECT COUNT(*) AS inscricoes_ativas
FROM lab_inscricoes.inscricoes
WHERE id_atividade = 1 AND situacao = 'ativa';

-- Variação: repetir (depois do preparar_teste.sql) usando o estudante 1 nas
-- duas sessões. No passo [4] a sessão B fica bloqueada e, após o passo [5],
-- recebe erro do índice único uq_inscricao_ativa.

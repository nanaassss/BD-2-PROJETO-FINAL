-- T1: ROLLBACK e COMMIT.
--   psql -U postgres -d lab_semana_tec -a -f sql/04_transacoes.sql
\encoding UTF8

-- Teste 1: ROLLBACK
SELECT id_atividade, nome FROM lab_inscricoes.atividades WHERE id_atividade = 1;

BEGIN;
UPDATE lab_inscricoes.atividades
SET nome = 'Oficina PostgreSQL'
WHERE id_atividade = 1;
-- dentro da transação a própria sessão já vê o nome novo
SELECT id_atividade, nome FROM lab_inscricoes.atividades WHERE id_atividade = 1;
ROLLBACK;

SELECT id_atividade, nome FROM lab_inscricoes.atividades WHERE id_atividade = 1;

-- Teste 2: COMMIT
BEGIN;
UPDATE lab_inscricoes.atividades
SET nome = 'Oficina PostgreSQL'
WHERE id_atividade = 1;
COMMIT;

SELECT id_atividade, nome FROM lab_inscricoes.atividades WHERE id_atividade = 1;

-- Reconectar (nova sessão) e conferir de novo
\c
SELECT id_atividade, nome FROM lab_inscricoes.atividades WHERE id_atividade = 1;

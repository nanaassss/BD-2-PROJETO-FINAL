-- T3: solução com bloqueio. Executar passo a passo em duas conexões.
-- Antes de cada teste: sql/sessoes/preparar_teste.sql

-- ===== Teste 1: A confirma =====
-- [1] SESSÃO A
BEGIN;
SELECT lab_inscricoes.fazer_inscricao(1, 1);
-- [2] SESSÃO B (fica esperando)
BEGIN;
SELECT lab_inscricoes.fazer_inscricao(2, 1);
-- [3] SESSÃO A (B é liberada e recebe SEM_VAGA)
COMMIT;
-- [4] SESSÃO B
COMMIT;

-- ===== Teste 2: A desiste (preparar_teste.sql antes) =====
-- [1] SESSÃO A
BEGIN;
SELECT lab_inscricoes.fazer_inscricao(1, 1);
-- [2] SESSÃO B (fica esperando)
BEGIN;
SELECT lab_inscricoes.fazer_inscricao(2, 1);
-- [3] SESSÃO A (B é liberada e recebe INSCRITO)
ROLLBACK;
-- [4] SESSÃO B
COMMIT;

-- ===== Teste 3: duplicidade e cancelamento repetido (uma sessão só) =====
SELECT lab_inscricoes.fazer_inscricao(2, 1);     -- JA_INSCRITO
SELECT lab_inscricoes.cancelar_inscricao(2, 1);  -- CANCELADA
SELECT lab_inscricoes.cancelar_inscricao(2, 1);  -- NADA_A_CANCELAR

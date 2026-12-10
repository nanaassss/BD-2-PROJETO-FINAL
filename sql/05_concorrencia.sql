-- T3: solução para a disputa pela última vaga.
-- Executar depois do 03_permissoes.sql:
--   psql -U postgres -d lab_semana_tec -f sql/05_concorrencia.sql
\encoding UTF8

BEGIN;

CREATE OR REPLACE FUNCTION lab_inscricoes.fazer_inscricao(
  p_estudante INTEGER,
  p_atividade INTEGER
) RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = lab_inscricoes, pg_temp
AS $$
DECLARE
  v_capacidade INTEGER;
  v_ativas     INTEGER;
BEGIN
  -- Em REPEATABLE READ a contagem usaria uma "foto" antiga dos dados
  -- (testamos isso, ver evidencias/T4_isolamento.txt).
  IF current_setting('transaction_isolation') = 'repeatable read' THEN
    RAISE EXCEPTION 'Use READ COMMITTED para fazer inscrições';
  END IF;

  -- 1) trava a linha da atividade: a outra sessão espera aqui
  SELECT capacidade INTO v_capacidade
  FROM atividades
  WHERE id_atividade = p_atividade
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN 'ATIVIDADE_NAO_EXISTE';
  END IF;

  -- 2) só depois do bloqueio confere os dados de novo
  IF EXISTS (SELECT 1 FROM inscricoes
             WHERE id_estudante = p_estudante
               AND id_atividade = p_atividade
               AND situacao = 'ativa') THEN
    RETURN 'JA_INSCRITO';
  END IF;

  SELECT COUNT(*) INTO v_ativas
  FROM inscricoes
  WHERE id_atividade = p_atividade AND situacao = 'ativa';

  IF v_ativas >= v_capacidade THEN
    RETURN 'SEM_VAGA';
  END IF;

  -- 3) insere somente se ainda houver vaga
  INSERT INTO inscricoes (id_estudante, id_atividade)
  VALUES (p_estudante, p_atividade);

  RETURN 'INSCRITO';
END $$;

CREATE OR REPLACE FUNCTION lab_inscricoes.cancelar_inscricao(
  p_estudante INTEGER,
  p_atividade INTEGER
) RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = lab_inscricoes, pg_temp
AS $$
BEGIN
  -- atualização condicional: só cancela o que ainda está ativo,
  -- então cancelar duas vezes não libera duas vagas
  UPDATE inscricoes
  SET situacao = 'cancelada', data_cancelamento = now()
  WHERE id_estudante = p_estudante
    AND id_atividade = p_atividade
    AND situacao = 'ativa';

  IF FOUND THEN
    RETURN 'CANCELADA';
  END IF;
  RETURN 'NADA_A_CANCELAR';
END $$;

ALTER FUNCTION lab_inscricoes.fazer_inscricao(INTEGER, INTEGER) OWNER TO lab_admin;
ALTER FUNCTION lab_inscricoes.cancelar_inscricao(INTEGER, INTEGER) OWNER TO lab_admin;

-- por padrão todo mundo pode executar funções, então tiramos do PUBLIC
REVOKE EXECUTE ON FUNCTION lab_inscricoes.fazer_inscricao(INTEGER, INTEGER) FROM PUBLIC;
REVOKE EXECUTE ON FUNCTION lab_inscricoes.cancelar_inscricao(INTEGER, INTEGER) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION lab_inscricoes.fazer_inscricao(INTEGER, INTEGER) TO lab_operador;
GRANT EXECUTE ON FUNCTION lab_inscricoes.cancelar_inscricao(INTEGER, INTEGER) TO lab_operador;

COMMIT;

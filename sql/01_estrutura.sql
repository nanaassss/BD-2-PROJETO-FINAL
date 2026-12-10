-- A1: esquema e tabelas.
--   psql -U postgres -d lab_semana_tec -f sql/01_estrutura.sql
\encoding UTF8

CREATE SCHEMA lab_inscricoes;
SET search_path TO lab_inscricoes, public;

CREATE TABLE estudantes (
  id_estudante INTEGER PRIMARY KEY,
  matricula    TEXT NOT NULL UNIQUE,
  nome         TEXT NOT NULL,
  email        TEXT NOT NULL UNIQUE
);

CREATE TABLE atividades (
  id_atividade INTEGER PRIMARY KEY,
  nome         TEXT NOT NULL,
  capacidade   INTEGER NOT NULL CHECK (capacidade > 0)
);

CREATE TABLE inscricoes (
  id_inscricao      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_estudante      INTEGER NOT NULL REFERENCES estudantes (id_estudante),
  id_atividade      INTEGER NOT NULL REFERENCES atividades (id_atividade),
  situacao          TEXT NOT NULL DEFAULT 'ativa'
                    CHECK (situacao IN ('ativa', 'cancelada')),
  data_inscricao    TIMESTAMPTZ NOT NULL DEFAULT now(),
  data_cancelamento TIMESTAMPTZ,
  -- inscrição ativa não tem data de cancelamento; cancelada precisa ter
  CHECK ((situacao = 'ativa') = (data_cancelamento IS NULL))
);

-- O mesmo estudante não pode ter duas inscrições ATIVAS na mesma atividade.
-- O índice é parcial para permitir se inscrever de novo depois de cancelar.
CREATE UNIQUE INDEX uq_inscricao_ativa
  ON inscricoes (id_estudante, id_atividade)
  WHERE situacao = 'ativa';

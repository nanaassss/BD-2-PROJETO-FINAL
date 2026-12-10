-- A1: carga de dados fictícios.
--   psql -U postgres -d lab_semana_tec -f sql/02_dados.sql
\encoding UTF8
SET search_path TO lab_inscricoes, public;

BEGIN;

INSERT INTO estudantes (id_estudante, matricula, nome, email) VALUES
  (1,  'ADS001', 'Ana Teste',      'ana@exemplo.com'),
  (2,  'ADS002', 'Bruno Teste',    'bruno@exemplo.com'),
  (3,  'ADS003', 'Carla Teste',    'carla@exemplo.com'),
  (4,  'ADS004', 'Diego Teste',    'diego@exemplo.com'),
  (5,  'ADS005', 'Elisa Teste',    'elisa@exemplo.com'),
  (6,  'ADS006', 'Felipe Teste',   'felipe@exemplo.com'),
  (7,  'ADS007', 'Gabriela Teste', 'gabriela@exemplo.com'),
  (8,  'ADS008', 'Hugo Teste',     'hugo@exemplo.com'),
  (9,  'ADS009', 'Isabela Teste',  'isabela@exemplo.com'),
  (10, 'ADS010', 'João Teste',     'joao@exemplo.com');

INSERT INTO atividades (id_atividade, nome, capacidade) VALUES
  (1, 'Oficina de Banco de Dados', 1),   -- usada na disputa pela última vaga
  (2, 'Oficina de Git',            5),
  (3, 'Oficina de Linux',          8);

INSERT INTO inscricoes (id_estudante, id_atividade) VALUES
  (3, 2), (4, 2), (5, 2),
  (6, 3), (7, 3), (8, 3), (9, 3);

-- uma inscrição cancelada, para testar o filtro por situação
INSERT INTO inscricoes (id_estudante, id_atividade, situacao, data_cancelamento)
VALUES (10, 2, 'cancelada', now());

COMMIT;

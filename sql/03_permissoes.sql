-- A2: perfis e privilégios. Precisa de um usuário que possa criar roles.
--   psql -U postgres -d lab_semana_tec -f sql/03_permissoes.sql
-- Nenhuma senha fica no arquivo. Se o servidor exigir senha, definir depois:
--   \password u_admin    \password u_operador    \password u_consulta
\encoding UTF8

-- Perfis (não fazem login) e usuários de teste (fazem login).
-- Roles valem para o servidor inteiro, por isso o IF NOT EXISTS.
DO $$
DECLARE
  perfil TEXT;
BEGIN
  FOREACH perfil IN ARRAY ARRAY['admin', 'operador', 'consulta'] LOOP
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'lab_' || perfil) THEN
      EXECUTE format('CREATE ROLE %I NOLOGIN', 'lab_' || perfil);
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'u_' || perfil) THEN
      EXECUTE format('CREATE ROLE %I LOGIN', 'u_' || perfil);
    END IF;
    EXECUTE format('GRANT %I TO %I', 'lab_' || perfil, 'u_' || perfil);
  END LOOP;
END $$;

-- Só os três perfis podem conectar no banco (além do dono e superusuário)
REVOKE CONNECT ON DATABASE lab_semana_tec FROM PUBLIC;
GRANT CONNECT ON DATABASE lab_semana_tec TO lab_admin, lab_operador, lab_consulta;

-- Administrador: dono do esquema e das tabelas (estrutura e manutenção)
ALTER SCHEMA lab_inscricoes OWNER TO lab_admin;
ALTER TABLE lab_inscricoes.estudantes OWNER TO lab_admin;
ALTER TABLE lab_inscricoes.atividades OWNER TO lab_admin;
ALTER TABLE lab_inscricoes.inscricoes OWNER TO lab_admin;

-- Operador e consulta: precisam de USAGE no esquema e SELECT nas tabelas
GRANT USAGE ON SCHEMA lab_inscricoes TO lab_operador, lab_consulta;
GRANT SELECT ON ALL TABLES IN SCHEMA lab_inscricoes TO lab_operador, lab_consulta;

-- O operador NÃO recebe INSERT/UPDATE direto nas inscrições. Ele só inscreve
-- e cancela pelas funções do 05_concorrencia.sql, que conferem a capacidade.
REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA lab_inscricoes
  FROM lab_operador, lab_consulta;

# A última vaga - Inscrições na Semana de Tecnologia

Projeto avaliativo de Banco de Dados II (Banco de Dados Avançados) - Prof. Michel Junio
Curso: Análise e Desenvolvimento de Sistemas - 2º semestre

## Integrantes do grupo

| Nome  | RA |
|
| Lucas Santos Sousa | 22607736 |
| Geovanna Gabriele Dantas Carvalho| 22600318 |
| Kauã Henrique Tolentino Nunes| 22612244 |
| Vinicius Prates | 22612264 |
| Felipe Villela | 22612233 |

## Sobre o projeto

Uma instituição oferece oficinas com vagas limitadas. O problema é: se sobra só
uma vaga e dois estudantes tentam se inscrever quase ao mesmo tempo, o banco
pode acabar aceitando os dois. Neste projeto montamos o banco no PostgreSQL,
reproduzimos o problema, corrigimos com bloqueio de linha e também praticamos
administração (permissões, backup, restauração e monitoramento).

Regras do sistema e como cada uma é garantida:

| Regra | Como é garantida |
|---|---|
| Capacidade positiva | CHECK (capacidade > 0) |
| Inscrições ativas não passam da capacidade | função fazer_inscricao com SELECT ... FOR UPDATE |
| Estudante sem duas inscrições ativas na mesma atividade | índice único parcial uq_inscricao_ativa |
| Cancelamento não libera vaga duas vezes | UPDATE só em inscrição ativa; vagas são contadas, não guardadas |

## Modelo (esquema lab_inscricoes)

- **estudantes**: id_estudante (PK), matricula (única), nome, email (único).
- **atividades**: id_atividade (PK), nome, capacidade (maior que zero).
- **inscricoes**: id_inscricao (PK), id_estudante (FK), id_atividade (FK),
  situacao ('ativa' ou 'cancelada'), data_inscricao, data_cancelamento.

Cancelar não apaga a linha, só muda a situação, para manter o histórico.

Conceitos pesquisados no A1: o **servidor** é o PostgreSQL em execução; dentro
dele ficam os **bancos de dados**; cada banco tem **esquemas**, que organizam
objetos como as **tabelas**; **role** é um usuário ou grupo e vale para o
servidor inteiro.

## Perfis de acesso

| Perfil | Usuário de teste | Pode |
|---|---|---|
| lab_admin | u_admin | ser dono do esquema: alterar estrutura e fazer manutenção |
| lab_operador | u_operador | consultar, inscrever e cancelar (somente pelas funções) |
| lab_consulta | u_consulta | somente leitura |

## Como executar

Requisitos: PostgreSQL 16 ou superior e psql. Abrir o terminal na pasta
`projeto` e usar um usuário administrador de um servidor de **laboratório**
(adicione -h, -p conforme a instalação). Os scripts 00 a 02 são para um banco
novo: rodar de novo dá erro de "já existe".

    psql -U postgres -d postgres       -f sql/00_criar_banco.sql
    psql -U postgres -d lab_semana_tec -f sql/01_estrutura.sql
    psql -U postgres -d lab_semana_tec -f sql/02_dados.sql
    psql -U postgres -d lab_semana_tec -f sql/consulta_vagas.sql
    psql -U postgres -d lab_semana_tec -f sql/03_permissoes.sql
    psql -U postgres -d lab_semana_tec -f sql/05_concorrencia.sql
    psql -U postgres -d lab_semana_tec -a -f sql/04_transacoes.sql

O 05 vem antes do 04 na ordem acima porque cria as funções usadas nos testes de
acesso; o 04 pode ser executado em qualquer momento depois do 02.

### Testar os perfis (A2)

Se o servidor pedir senha, definir antes com `\password u_operador` (e os
outros). Depois conectar com cada usuário, por exemplo:

    psql -U u_operador -d lab_semana_tec -h localhost

    SELECT current_user, session_user;
    SELECT lab_inscricoes.fazer_inscricao(1, 2);                 -- permitido
    DELETE FROM lab_inscricoes.inscricoes;                       -- negado

### Backup e restauração (A3)

    pg_dump -U postgres -Fc -d lab_semana_tec -f backup.dump
    pg_dumpall -U postgres --globals-only --no-role-passwords -f roles_globais.sql
    psql -U postgres -d lab_semana_tec -c "DELETE FROM lab_inscricoes.inscricoes WHERE id_atividade = 3;"
    createdb -U postgres lab_semana_tec_recuperado
    pg_restore -U postgres --no-owner --no-acl -d lab_semana_tec_recuperado backup.dump

Atenção: o primeiro comando sobrescreve o backup.dump entregue. Para só testar a
restauração do nosso arquivo, pule os três primeiros comandos.

Como usamos --no-owner e --no-acl, o banco recuperado não tem os donos e GRANTs
originais. Para recriá-los: criar as roles (03_permissoes.sql) e restaurar sem
essas duas opções, ou reaplicar os GRANTs. O roles_globais.sql guarda as roles
do servidor sem senhas (ao executá-lo, o aviso de que a role postgres já existe
é normal).

### Monitoramento (A4)

Abrir duas conexões e executar `sql/06_monitoramento.sql`.

### Concorrência (T2 e T3)

Abrir **dois terminais** com psql no banco lab_semana_tec. Antes de cada teste
executar `sql/sessoes/preparar_teste.sql` (com o usuário administrador) e depois
seguir os passos numerados de:

- `sql/sessoes/T2_roteiro_A_B.sql` (mostra o problema, com INSERT direto)
- `sql/sessoes/T3_roteiro_A_B.sql` (mostra a solução)

## Estrutura da entrega

    projeto/
      README.md
      relatorio.docx          relatório (objetivo, método, resultados, interpretação)
      T4_sintese.md           síntese técnica
      backup.dump             backup do A3
      roles_globais.sql       roles do servidor (sem senhas)
      sql/                    scripts e roteiros das sessões A/B
      evidencias/             saídas registradas de A1 a A4 e T1 a T4

## Ambiente das evidências

PostgreSQL 16.15 em Linux, banco de laboratório com autenticação local "trust"
e dados fictícios. As saídas foram capturadas em 07/12/2026 com conexões psql
independentes (a ordem das sessões A e B está em cada arquivo). Os números de
pid mudam a cada execução.

O backup.dump foi gerado no passo A3, antes dos testes T1 a T4. Por isso nele a
atividade 1 ainda se chama "Oficina de Banco de Dados".

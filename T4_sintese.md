# T4 - Síntese técnica

**Isolamento.** No READ COMMITTED (padrão), cada comando enxerga o que já foi
confirmado até o momento em que ele começa. No T2, as sessões A e B contaram 0
inscrições, as duas inseriram e a atividade de capacidade 1 ficou com 2. Usar
BEGIN/COMMIT não bastou, porque a decisão foi tomada com uma contagem que ficou
velha.

**Bloqueio.** Na solução, a função trava a linha da atividade com SELECT ... FOR
UPDATE antes de contar. B espera A terminar (vimos Lock/transactionid e
pg_blocking_pids). Depois ela conta de novo: com COMMIT de A recebeu SEM_VAGA;
com ROLLBACK de A recebeu INSCRITO. Das 10 tentativas simultâneas, só 1 foi
aceita.

**Consistência.** A regra de capacidade depende de várias linhas, então um CHECK
não resolve. O índice único parcial resolve outro caso: o mesmo estudante duas
vezes. O cancelamento só altera inscrição ativa, e por isso o segundo não faz
nada.

**Outros níveis.** Em REPEATABLE READ a versão inicial também aceitou 2, e nem o
FOR UPDATE manual resolveu, porque a contagem usa a "foto" do início da
transação (MVCC). Em SERIALIZABLE a versão inicial não estourou a vaga: uma
transação recebeu erro de serialização e precisaria ser repetida.

**Limites que continuam.**
- A proteção vale para quem usa a função. O operador não tem INSERT direto, mas
  um administrador ainda consegue inserir por fora e ultrapassar a capacidade.
  Um gatilho (trigger) poderia cobrir isso.
- Reduzir a capacidade de uma atividade para menos que o número de inscritos não
  é bloqueado.
- Inscrições na mesma atividade entram em fila; uma transação aberta por muito
  tempo faz as outras esperarem.
- Uma transação que se inscreve em várias atividades em ordens diferentes pode
  gerar deadlock. Não testamos esse caso.

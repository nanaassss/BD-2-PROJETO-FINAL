-- A1: capacidade de cada atividade e inscrições ativas.
\encoding UTF8
SELECT a.id_atividade,
       a.nome,
       a.capacidade,
       COUNT(i.id_inscricao) AS inscricoes_ativas,
       a.capacidade - COUNT(i.id_inscricao) AS vagas_livres
FROM lab_inscricoes.atividades a
LEFT JOIN lab_inscricoes.inscricoes i
       ON i.id_atividade = a.id_atividade
      AND i.situacao = 'ativa'
GROUP BY a.id_atividade, a.nome, a.capacidade
ORDER BY a.id_atividade;

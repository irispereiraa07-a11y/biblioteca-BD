


-- Total de emprestimos por utilizador
SELECT primeiro_nome, ultimo_nome, COUNT(ID_emprestimo) AS total_emprestimos FROM Utilizador
--Lista todos os utilizadores, mostrando o primeiro e último nome e conta o número total de empréstimos de cada utilizador.
LEFT OUTER JOIN Emprestimo ON Utilizador.ID_utilizador = Emprestimo.ID_utilizador 
--Garante que mesmo os utilizadores sem empréstimos aparecem, atribuindo 0 no total.   
GROUP BY Utilizador.ID_utilizador; --Agrupa os registos por utilizador para calcular a contagem corretamente.



--Mostra todos os recursos e as reservas associadas.
SELECT titulo, estado_reserva, data_reserva FROM Recurso 
FULL OUTER JOIN Reserva  ON Recurso.ID_recurso = Reserva.ID_recurso;
-- Garante que aparecem recursos que ainda não têm reservas (com colunas de reserva a NULL)



--Mostra todas as reservas ativas e a posição na fila de espera
SELECT Reserva.ID_reserva, Utilizador.primeiro_nome || ' ' || Utilizador.ultimo_nome AS nome_utilizador, 
Recurso.titulo AS titulo_recurso, Reserva.data_reserva, Fila_de_reserva.posicao FROM Reserva
--Para cada reserva, mostra: ID da reserva, primeiro e último nome, Título do recurso reservado, Data da reserva, Posição na fila de espera
JOIN Utilizador ON Reserva.ID_utilizador = Utilizador.ID_utilizador
JOIN Recurso ON Reserva.ID_recurso = Recurso.ID_recurso
-- JOINS garantem que só aparecem reservas com utilizador e recurso válidos.
LEFT OUTER JOIN Fila_de_reserva ON Reserva.ID_reserva = Fila_de_reserva.ID_reserva
--Permite mostrar a posição na fila mesmo que não haja fila associada.
WHERE Reserva.estado_reserva = 'Ativa' -- Filtra as reservas ativas
ORDER BY Fila_de_reserva.posicao ASC; -- Os resultados são ordenados pela posição na fila em ordem ascendente.



-- Mostrar todos os utilizadores que têm multas não pagas, mas já devolveram o recurso
SELECT Utilizador.primeiro_nome || ' ' || Utilizador.ultimo_nome AS nome_utilizador, Multa.valor, Multa.data_aplicacao, Multa.estado FROM Multa
-- Mostra primeiro e ultimo nome do utilizador, valor da multa, data em que a multa foi aplicada e estado da multa
JOIN Emprestimo ON Multa.ID_emprestimo = Emprestimo.ID_emprestimo
JOIN Utilizador ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
-- Os JOINS garantem que cada multa é associada ao empréstimo correto e ao respetivo utilizador.
WHERE Multa.estado = 'Pendente'; -- Seleciona as multas que ainda estão em estado 'Pendente'




-- Recursos com mais reservas que a média
SELECT titulo, COUNT(ID_reserva) AS num_reservas FROM Recurso 
-- Para cada recurso, mostra: O título do recurso e número total de reservas
LEFT OUTER JOIN Reserva ON Recurso.ID_recurso = Reserva.ID_recurso 
-- Garante que todos os recursos são considerados, mesmo os sem reservas.
GROUP BY Recurso.ID_recurso -- Agrupa as reservas por recurso.
HAVING COUNT(Reserva.ID_reserva) > (SELECT AVG(num_reservas) -- Filtra apenas os recursos com número de reservas acima da média.
-- Subquery que calcula o número total de reservas por cada recurso.
    FROM (SELECT r2.ID_recurso, COUNT(res2.ID_reserva) AS num_reservas FROM Recurso r2
        LEFT OUTER JOIN Reserva res2 ON r2.ID_recurso = res2.ID_recurso 
        ---- Usa LEFT OUTER JOIN para incluir também os recursos sem reservas.
        GROUP BY r2.ID_recurso) AS sub) -- Agrupa por recurso, para contar as reservas de cada um.
ORDER BY num_reservas DESC; -- Os resultados são ordenados pelo número de reservas em ordem decrescente.




--Seleciona o título, o autor, o estado e o tipo do recurso de todos disponíveis
SELECT Recurso.titulo, Autor.primeiro_nome_autor || ' ' || Autor.ultimo_nome_autor As nome_autor,
    CASE 
        WHEN Livro.ID_recurso IS NOT NULL THEN 'Livro'  
        -- Se houver correspondência na tabela Livro, o tipo é 'Livro'
        WHEN EBook.ID_recurso IS NOT NULL THEN 'EBook'  
        -- Se houver correspondência na tabela EBook, o tipo é 'EBook'
        WHEN Periodico.ID_recurso IS NOT NULL THEN 'Periodico' 
        -- Se houver correspondência na tabela Periodico, o tipo é 'Periodico'
    END AS tipo_recurso FROM Recurso
LEFT OUTER JOIN Livro ON Recurso.ID_recurso = Livro.ID_recurso -- Verifica se o recurso é um livro
LEFT OUTER JOIN EBook ON Recurso.ID_recurso = EBook.ID_recurso -- Verifica se o recurso é um EBook
LEFT OUTER JOIN Periodico ON Recurso.ID_recurso = Periodico.ID_recurso -- Verifica se o recurso é um periódico
JOIN Autor ON Recurso.ID_autor = Autor.ID_autor ---- Faz JOIN com Autor para obter o autor do recurso
WHERE Recurso.disponibilidade = 1 -- Apenas inclui recursos que estão disponíveis
ORDER BY Recurso.titulo; ---- Ordena o resultado pelo título do recurso em ordem alfabética



--Mostra os recursos que tiveram renovaçoes de emprestimos
SELECT Recurso.titulo, Emprestimo.numero_renovacoes AS Renovacoes --Mostra o título e o numero de renovações de cada recurso
FROM Recurso
JOIN Emprestimo ON Recurso.ID_recurso = Emprestimo.ID_recurso -- Associa os empréstimos a cada recurso
GROUP BY Recurso.ID_recurso, Recurso.titulo -- Agrupa por recurso, necessário para calcular a média
HAVING Emprestimo.numero_renovacoes > 0 -- Filtra apenas recursos com média de renovações maior que 0
ORDER BY Renovacoes DESC; -- Ordena o resultado da maior para a menor média de renovações



--Mostrar todos os empréstimos e o titulo dos recursos correspondentes
SELECT Emprestimo.ID_emprestimo, Emprestimo.data_emprestimo, Recurso.titulo  FROM Recurso
--Mostra o ID de emprestimo a data em que foi realizado e o titulo do recurso associado
RIGHT OUTER JOIN Emprestimo ON Recurso.ID_recurso = Emprestimo.ID_recurso   -- Junta os empréstimos aos recursos correspondentes.
-- O RIGHT OUTER JOIN garante que todos os empréstimos aparecem mesmo que algum recurso associado tenha sido removido da base de dados.
ORDER BY Emprestimo.data_emprestimo DESC;  
-- Ordena os resultados pela data do empréstimo, do mais recente para o mais antigo





-- Mostra todos os recursos que nunca foram emprestados
SELECT Recurso.titulo, Recurso.idioma, Autor.primeiro_nome_autor || ' ' || Autor.ultimo_nome_autor AS nome_autor  
-- Mostra o titulo, o idioma e o nome completo do autor
FROM Recurso
LEFT OUTER JOIN Emprestimo ON Recurso.ID_recurso = Emprestimo.ID_recurso  -- Verifica se o recurso tem algum empréstimo
JOIN Autor ON Recurso.ID_autor = Autor.ID_autor  -- Associa o autor ao recurso
WHERE Emprestimo.ID_emprestimo IS NULL   -- Filtra apenas os recursos que não têm empréstimos
ORDER BY Recurso.titulo;   -- Ordena pelo título do recurso
          



-- Mostra os autores cujos recursos têm mais empréstimos
SELECT Autor.primeiro_nome_autor || ' ' || Autor.ultimo_nome_autor AS nome_autor,  COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos       
-- Conta o número total de empréstimos feitos dos recursos de cada autor
FROM Autor JOIN Recurso ON Autor.ID_autor = Recurso.ID_autor     -- Relaciona os autores aos seus recursos
JOIN Emprestimo ON Recurso.ID_recurso = Emprestimo.ID_recurso -- Relaciona os recursos aos empréstimos
GROUP BY Autor.ID_autor    -- Agrupa por autor
ORDER BY total_emprestimos DESC;  -- Ordena do autor mais emprestado para o menos







































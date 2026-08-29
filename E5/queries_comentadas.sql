
SET search_path TO bd048_schema, public;


--VIEWS

-- VIEW 1: Lista de empréstimos ainda ativos (em curso ou atrasados), mostrando o título do recurso, o nome do utilizador e os dias de atraso.
CREATE OR REPLACE VIEW emprestimos_total AS
SELECT 
    Recurso.titulo, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS utilizador, -- CONCAT junta o primeiro e último nome do utilizador
    Emprestimo.data_devolucao_prevista, -- Data prevista para a devolução do recurso

    -- Cálculo dos dias de atraso:
    -- Se a data atual for superior à data prevista, calcula a diferença em dias
    -- Caso contrário, o atraso é considerado 0
    CASE 
        WHEN CURRENT_DATE > Emprestimo.data_devolucao_prevista 
            THEN CURRENT_DATE - Emprestimo.data_devolucao_prevista
        ELSE 0
    END AS dias_atraso
FROM Emprestimo 

-- JOIN (INNER JOIN) é adequado aqui porque:
-- um empréstimo sem recurso associado não faz sentido no contexto do sistema e não deve aparecer na vista
JOIN Recurso 
    ON Emprestimo.ID_recurso = Recurso.ID_recurso

-- JOIN (INNER JOIN) também é adequado porque:
-- todo o empréstimo tem obrigatoriamente um utilizador (NOT NULL + FK) logo não é necessário LEFT JOIN
JOIN Utilizador 
    ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
WHERE Emprestimo.estado_emprestimo IN ('em curso', 'atrasado') -- Filtra apenas empréstimos que ainda não foram concluídos ,os concluídos não interessam para análise de atrasos
ORDER BY dias_atraso DESC;

SELECT * FROM emprestimos_total;








-- VIEW 2: Ranking de utilizadores com base no número total de empréstimos realizados
-- Inclui também utilizadores que nunca efetuaram empréstimos
CREATE OR REPLACE VIEW ranking_utilizadores AS
SELECT 
    Utilizador.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador, -- CONCAT junta o primeiro e último nome do utilizador
    COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos, -- Conta o número de empréstimos associados a cada utilizador, para utilizadores sem empréstimos, o COUNT devolve 0
    RANK() OVER (ORDER BY COUNT(Emprestimo.ID_emprestimo) DESC) AS posicao_ranking -- RANK() cria uma posição no ranking com base no número de empréstimos
FROM Utilizador

-- LEFT JOIN é essencial neste caso porque:
-- permite incluir utilizadores que ainda não realizaram qualquer empréstimo
-- se fosse JOIN (INNER), esses utilizadores seriam excluídos do ranking
LEFT JOIN Emprestimo 
    ON Utilizador.ID_utilizador = Emprestimo.ID_utilizador

-- GROUP BY necessário devido ao uso de funções de agregação (COUNT)
-- Inclui todos os campos não agregados usados no SELECT
GROUP BY 
    Utilizador.ID_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.segundo_nome, 
    Utilizador.ultimo_nome

ORDER BY total_emprestimos DESC; -- Ordena os utilizadores do mais ativo para o menos ativo

SELECT*FROM ranking_utilizadores;






 
-- VIEW 3: Número total de empréstimos por categoria de recurso
-- Permite analisar quais as categorias mais requisitadas na biblioteca
CREATE OR REPLACE VIEW emprestimos_por_categoria AS
SELECT 
    Categoria.nome_categoria, 
    COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos -- COUNT contabiliza o número de empréstimos associados a cada categoria
FROM Emprestimo 

-- JOIN (INNER JOIN) é adequado porque:
-- todo o empréstimo tem obrigatoriamente um recurso associado
JOIN Recurso 
    ON Emprestimo.ID_recurso = Recurso.ID_recurso

-- JOIN é importante neste caso porque:
-- todos os recursos têm categoria associada
JOIN Categoria 
    ON Recurso.ID_categoria = Categoria.ID_categoria
GROUP BY Categoria.nome_categoria -- Agrupamento por categoria para permitir o uso da função de agregação COUNT, categorias NULL representam recursos sem categoria definida
ORDER BY total_emprestimos DESC; -- Ordena as categorias pelo número total de empréstimos (ordem decrescente)

SELECT*FROM emprestimos_por_categoria;







-- VIEW 4: Estatísticas globais dos recursos da biblioteca
-- Apresenta, por tipo de recurso, o total existente e quantos estão disponíveis
CREATE OR REPLACE VIEW estatisticas_recursos AS

-- BLOCO DOS LIVROS
SELECT 
    'Livros' AS tipo,  

    -- Conta apenas os livros cuja disponibilidade é 'disponível'
    COUNT(Livro.ID_recurso) 
        FILTER (WHERE Recurso.disponibilidade = 'disponível') AS disponiveis,

    COUNT(Livro.ID_recurso) AS total -- Conta o número total de livros existentes
FROM Livro

-- JOIN (INNER JOIN) é adequado porque:
-- todo o livro tem obrigatoriamente um registo correspondente na tabela Recurso
-- não faz sentido contabilizar livros sem recurso associado
JOIN Recurso 
    ON Livro.ID_recurso = Recurso.ID_recurso

UNION ALL  -- UNION ALL é usado para manter todas as linhas (não há risco de duplicados)

-- BLOCO DOS EBOOKS
SELECT 
    'EBooks' AS tipo,  

    -- Conta apenas os ebooks disponíveis
    COUNT(EBook.ID_recurso) 
        FILTER (WHERE Recurso.disponibilidade = 'disponível') AS disponiveis,

    COUNT(EBook.ID_recurso) AS total -- Total de ebooks existentes
FROM EBook

-- JOIN é novamente adequado pelo mesmo motivo:
-- todo o ebook depende de um registo válido em Recurso
JOIN Recurso 
    ON EBook.ID_recurso = Recurso.ID_recurso

UNION ALL

-- BLOCO DOS PERIÓDICOS
SELECT 
    'Periódicos' AS tipo,  

    -- Conta apenas os periódicos que estão disponíveis
    COUNT(Periodico.ID_recurso) 
        FILTER (WHERE Recurso.disponibilidade = 'disponível') AS disponiveis,

    COUNT(Periodico.ID_recurso) AS total -- Total de periódicos existentes

FROM Periodico

-- JOIN é suficiente porque:
-- um periódico só existe se existir previamente um recurso
JOIN Recurso 
    ON Periodico.ID_recurso = Recurso.ID_recurso;


SELECT*FROM estatisticas_recursos;






-- VIEW 5: Lista de utilizadores que tiveram atrasos iguais ou superiores a 5 dias
-- Mostra, para cada utilizador, o maior atraso registado em dias
CREATE OR REPLACE VIEW utilizadores_maior_atraso_5dias AS
SELECT 
    Utilizador.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador, -- CONCAT junta o primeiro e último nome do utilizador
    
    -- MAX calcula o maior atraso (em dias) registado por cada utilizador, diferença entre a data efetiva e a data prevista de devolução
    MAX(Emprestimo.data_devolucao_efetiva - Emprestimo.data_devolucao_prevista) 
        AS maior_atraso_dias
FROM Emprestimo

-- JOIN (INNER JOIN) é adequado porque:
-- o objetivo da view é analisar apenas utilizadores que efetivamente tiveram empréstimos
-- utilizadores sem empréstimos não são relevantes neste contexto
JOIN Utilizador 
    ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
WHERE Emprestimo.data_devolucao_efetiva IS NOT NULL -- Considera apenas empréstimos já devolvidos (é necessário para que a data_devolucao_efetiva exista)
  AND (Emprestimo.data_devolucao_efetiva - Emprestimo.data_devolucao_prevista) >= 5 -- Filtra apenas atrasos iguais ou superiores a 5 dias

  -- Garante que apenas empréstimos em estado de atraso são considerados
  -- cobre tanto empréstimos ainda atrasados como os já concluídos com atraso
  AND (
        Emprestimo.estado_emprestimo = 'concluído com atraso' 
        OR Emprestimo.estado_emprestimo = 'atrasado'
      )

-- Agrupamento por utilizador para permitir o uso da função de agregação MAX
GROUP BY 
    Utilizador.ID_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.segundo_nome, 
    Utilizador.ultimo_nome
ORDER BY maior_atraso_dias DESC; -- Ordena os utilizadores pelo maior atraso registado (ordem decrescente)

SELECT*FROM utilizadores_maior_atraso_5dias






-- VIEW 6: Estatísticas de atividade dos bibliotecários
-- Apresenta, para cada bibliotecário, o número total de empréstimos e reservas registados
CREATE OR REPLACE VIEW bibliotecarios_atividade AS
SELECT 
    Funcionario.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_funcionario,  -- CONCAT junta o primeiro e último nome do funcionário
    Funcionario.cargo,
    COUNT(DISTINCT Emprestimo.ID_emprestimo) AS total_emprestimos,  -- Conta o número total de empréstimos registados por cada bibliotecário, DISTINCT evita contagens duplicadas devido à junção com a tabela Reserva
    COUNT(DISTINCT Reserva.ID_reserva) AS total_reservas -- Conta o número total de reservas registadas por cada bibliotecário, DISTINCT evita contagens duplicadas devido à junção com a tabela Emprestimo
FROM Funcionario

-- JOIN (INNER JOIN) é adequado porque:
-- todo o funcionário é obrigatoriamente um utilizador do sistema
JOIN Utilizador 
    ON Funcionario.ID_utilizador = Utilizador.ID_utilizador

-- LEFT OUTER JOIN é essencial aqui porque:
-- um bibliotecário pode não ter registado qualquer empréstimo
-- permite que esses funcionários apareçam com total_emprestimos = 0
LEFT OUTER JOIN Emprestimo 
    ON Emprestimo.ID_funcionario = Funcionario.ID_utilizador

-- LEFT OUTER JOIN é igualmente necessário porque:
-- um bibliotecário pode não ter registado qualquer reserva
-- garante que o bibliotecário continua a aparecer no resultado
LEFT OUTER JOIN Reserva 
    ON Reserva.ID_funcionario = Funcionario.ID_utilizador
WHERE Funcionario.cargo = 'Bibliotecario' -- Filtra apenas funcionários com cargo de Bibliotecario

-- Agrupamento necessário para permitir o uso das funções de agregação
GROUP BY 
    Funcionario.ID_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.segundo_nome, 
    Utilizador.ultimo_nome, 
    Funcionario.cargo

ORDER BY total_emprestimos DESC, total_reservas DESC; -- Ordena os bibliotecários por nível de atividade

SELECT*FROM bibliotecarios_atividade;





--INTERROGAÇOES


-- INTERROGAÇÃO 1
-- Seleciona o título, o autor e o tipo de todos os recursos que se encontram disponíveis
SELECT 
    Recurso.titulo, 
    CONCAT(Autor.primeiro_nome_autor, ' ', Autor.ultimo_nome_autor) AS nome_autor, -- CONCAT junta o primeiro e último nome do autor
    
    -- Determina dinamicamente o tipo de recurso com base na tabela específica onde o recurso existe
    CASE 
        WHEN Livro.ID_recurso IS NOT NULL THEN 'Livro'  
        WHEN EBook.ID_recurso IS NOT NULL THEN 'EBook'  
        WHEN Periodico.ID_recurso IS NOT NULL THEN 'Periodico' 
    END AS tipo_recurso 
FROM Recurso
-- LEFT OUTER JOIN é essencial porque:
-- um recurso pode ser apenas um livro, um ebook ou um periódico
-- permite identificar corretamente o tipo sem excluir recursos
LEFT OUTER JOIN Livro 
    ON Recurso.ID_recurso = Livro.ID_recurso 
LEFT OUTER JOIN EBook 
    ON Recurso.ID_recurso = EBook.ID_recurso 
LEFT OUTER JOIN Periodico 
    ON Recurso.ID_recurso = Periodico.ID_recurso 
-- JOIN (INNER JOIN) é adequado porque:
-- todo o recurso tem obrigatoriamente um autor associado, um recurso sem autor não faz sentido no contexto do sistema
JOIN Autor 
    ON Recurso.ID_autor = Autor.ID_autor 
WHERE Recurso.disponibilidade = 'disponível' -- Filtra apenas os recursos que se encontram disponíveis para empréstimo
ORDER BY Recurso.titulo; -- Ordena os resultados alfabeticamente pelo título do recurso


-- INTERROGAÇÃO 1 CORREÇÃO

SELECT
    r.titulo,
    -- STRING_AGG é usada porque permite agregar todos os autores do mesmo recurso numa única linha
    STRING_AGG(
        CONCAT(a.primeiro_nome_autor, ' ', a.ultimo_nome_autor),
        ', '
        ORDER BY a.primeiro_nome_autor -- Os nomes dos autores são ordenados pelo primeiro nome
    ) AS autores,
    CASE
        WHEN l.ID_recurso IS NOT NULL THEN 'Livro'
        WHEN e.ID_recurso IS NOT NULL THEN 'EBook'
        WHEN p.ID_recurso IS NOT NULL THEN 'Periodico'
    END AS tipo_recurso
FROM Recurso r
-- Alteração principal:
-- Como a relação entre Recurso e Autor passou de 1:N para N:N,
-- deixou de existir uma ligação direta entre as duas tabelas
-- A tabela intermédia Recurso_Autor é agora necessária para estabelecer essa relação
JOIN Recurso_Autor ar ON r.ID_recurso = ar.ID_recurso
JOIN Autor a ON ar.ID_autor = a.ID_autor
-- LEFT JOIN é mantido porque um recurso pertence apenas a um tipo específico
-- (Livro, EBook ou Periódico), mas não a todos
-- Estes joins permitem identificar corretamente o tipo do recurso
LEFT JOIN Livro l     ON r.ID_recurso = l.ID_recurso
LEFT JOIN EBook e     ON r.ID_recurso = e.ID_recurso
LEFT JOIN Periodico p ON r.ID_recurso = p.ID_recurso
WHERE r.disponibilidade = 'disponível'
-- GROUP BY é obrigatório devido ao uso da função de agregação STRING_AGG
-- Agrupa por recurso, garantindo uma única linha por recurso, mesmo quando existem vários autores associados
GROUP BY
    r.ID_recurso, r.titulo,
    l.ID_recurso, e.ID_recurso, p.ID_recurso
ORDER BY r.titulo;



-- INTERROGAÇÃO 2
-- Recursos disponíveis por categoria
SELECT 
    Categoria.nome_categoria, 
    COUNT(Recurso.ID_recurso) AS disponiveis  -- Conta o número de recursos disponíveis em cada categoria
FROM Recurso 
-- JOIN (INNER JOIN) é adequado porque:
-- qualquer recurso tem categoria
JOIN Categoria 
    ON Recurso.ID_categoria = Categoria.ID_categoria
WHERE Recurso.disponibilidade = 'disponível'  -- Filtra apenas recursos que se encontram disponíveis
GROUP BY Categoria.nome_categoria;  -- Agrupa os resultados por categoria



-- INTERROGAÇÃO 3
-- Mostra os recursos mais emprestados, ordenados do mais para o menos emprestado
SELECT 
    Recurso.titulo, 
    COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos  -- Conta quantos empréstimos cada recurso teve
FROM Recurso 

-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido contar empréstimos para recursos que efetivamente existam
-- recursos sem empréstimos não aparecerão na contagem, mas não há necessidade de LEFT JOIN aqui
JOIN Emprestimo 
    ON Recurso.ID_recurso = Emprestimo.ID_recurso
GROUP BY Recurso.titulo  -- Agrupa os resultados por título do recurso
ORDER BY total_emprestimos DESC;  -- Ordena do recurso mais emprestado para o menos




-- INTERROGAÇÃO 4
-- Mostra todas as multas pendentes e os respetivos utilizadores
SELECT 
    Multa.ID_multa, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS utilizador,  -- Junta o primeiro e último nome do utilizador
    Multa.valor,  -- Valor da multa
    Multa.data_aplicacao  -- Data em que a multa foi aplicada
FROM Multa 
-- JOIN (INNER JOIN) é adequado porque:
-- toda a multa está obrigatoriamente associada a um empréstimo existente
JOIN Emprestimo 
    ON Multa.ID_emprestimo = Emprestimo.ID_emprestimo
-- JOIN (INNER JOIN) é adequado porque:
-- cada empréstimo está obrigatoriamente associado a um utilizador
JOIN Utilizador 
    ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
WHERE Multa.estado_multa = 'pendente';  -- Filtra apenas multas que ainda não foram pagas




-- INTERROGAÇÃO 5
-- Mostra utilizadores com empréstimos devolvidos em atraso, o total de atrasos e o ranking
SELECT 
    Utilizador.id_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome,  -- Junta o primeiro e último nome do utilizador
    COUNT(*) AS total_atrasos,  -- Conta o número de empréstimos devolvidos em atraso
    RANK() OVER (ORDER BY COUNT(*) DESC) AS ranking_atrasados  -- Ranking dos utilizadores pelo total de atrasos
FROM Emprestimo 
-- JOIN (INNER JOIN) é adequado porque:
-- só interessa analisar empréstimos que têm utilizador associado
JOIN Utilizador 
    ON Utilizador.id_utilizador = Emprestimo.id_utilizador
-- Filtra apenas empréstimos já devolvidos com atraso
WHERE Emprestimo.data_devolucao_efetiva IS NOT NULL
  AND Emprestimo.data_devolucao_efetiva > Emprestimo.data_devolucao_prevista
GROUP BY 
    Utilizador.id_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.ultimo_nome;  -- Agrupa por utilizador para permitir COUNT e RANK





-- INTERROGAÇÃO 6
-- Lista os recursos atualmente emprestados e o utilizador que os tem
SELECT 
    Recurso.titulo, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador,  -- Junta o primeiro e último nome do utilizador
    Emprestimo.data_emprestimo,  -- Data em que o recurso foi emprestado
    Emprestimo.data_devolucao_prevista  -- Data prevista para devolução do recurso
FROM Emprestimo 
-- JOIN (INNER JOIN) é adequado porque:
-- todo empréstimo está obrigatoriamente associado a um recurso existente
JOIN Recurso 
    ON Emprestimo.ID_recurso = Recurso.ID_recurso
-- JOIN (INNER JOIN) é adequado porque:
-- todo empréstimo está obrigatoriamente associado a um utilizador
JOIN Utilizador 
    ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
WHERE Emprestimo.estado_emprestimo = 'em curso' -- Filtra apenas empréstimos que estão atualmente em curso
ORDER BY Emprestimo.data_emprestimo DESC; -- Ordena os resultados pela data de empréstimo, do mais recente para o mais antigo



-- INTERROGAÇÃO 7
-- Lista todos os livros e eBooks com o nome do autor, editora, categoria e disponibilidade
SELECT 
    Recurso.titulo, 
    CONCAT(Autor.primeiro_nome_autor, ' ', Autor.ultimo_nome_autor) AS autor,  -- Junta o primeiro e último nome do autor
    Editora.nome_editora,  -- Nome da editora do recurso
    Categoria.nome_categoria,  -- Categoria do recurso
    Recurso.disponibilidade  -- Disponibilidade atual do recurso
FROM Recurso 
-- JOIN é usado porque:
-- não há recursos sem autores
JOIN Autor 
    ON Recurso.ID_autor = Autor.ID_autor
-- LEFT OUTER JOIN é usado porque:
-- alguns recursos podem não ter editora definida
-- garante que todos os recursos com estado 'Bom' aparecem, mesmo sem editora
LEFT OUTER JOIN Editora 
    ON Recurso.ID_editora = Editora.ID_editora
-- JOIN é usado porque:
-- todos os recursos têm uma editora
JOIN Categoria 
    ON Recurso.ID_categoria = Categoria.ID_categoria
WHERE Recurso.estado = 'Bom' -- Filtra apenas recursos em bom estado
ORDER BY Recurso.titulo; -- Ordena os recursos alfabeticamente pelo título



-- INTERROGAÇÃO 7 CORREÇÃO

-- Lista todos os livros e eBooks com os autores, editora, categoria e disponibilidade

SELECT 
    r.titulo,
    -- Como a relação entre Autor e Recurso é agora N:N,
    -- um recurso pode ter vários autores
    -- STRING_AGG permite apresentar todos os autores numa única linha
    STRING_AGG(
        CONCAT(a.primeiro_nome_autor, ' ', a.ultimo_nome_autor),
        ', '
        ORDER BY a.ultimo_nome_autor
    ) AS autores,
    -- Nome da editora do recurso
    e.nome_editora,
    -- Categoria do recurso
    c.nome_categoria,
    -- Disponibilidade atual do recurso
    r.disponibilidade
FROM Recurso r
-- Alteração principal:
-- Já não existe uma ligação direta entre Recurso e Autor
-- A relação N:N é feita através da tabela intermédia Recurso_Autor
JOIN Recurso_Autor ra 
    ON r.ID_recurso = ra.ID_recurso
JOIN Autor a 
    ON ra.ID_autor = a.ID_autor
-- LEFT JOIN é mantido porque:
-- alguns recursos podem não ter editora associada
LEFT JOIN Editora e 
    ON r.ID_editora = e.ID_editora
-- JOIN é usado porque:
-- todos os recursos pertencem obrigatoriamente a uma categoria
JOIN Categoria c 
    ON r.ID_categoria = c.ID_categoria
-- LEFT JOIN às tabelas Livro e EBook
-- são usadas apenas para filtrar os tipos de recurso pretendidos
LEFT JOIN Livro l 
    ON r.ID_recurso = l.ID_recurso
LEFT JOIN EBook eb 
    ON r.ID_recurso = eb.ID_recurso
-- Filtra apenas recursos em bom estado
-- e que sejam do tipo Livro ou EBook
WHERE r.estado = 'Bom'
  AND (l.ID_recurso IS NOT NULL OR eb.ID_recurso IS NOT NULL)
-- GROUP BY é necessário devido ao uso da função STRING_AGG
GROUP BY
    r.ID_recurso,
    r.titulo,
    e.nome_editora,
    c.nome_categoria,
    r.disponibilidade
-- Ordena alfabeticamente pelo título do recurso
ORDER BY r.titulo;





-- INTERROGAÇÃO 8
-- Mostra o último empréstimo de cada utilizador e quantos dias se passaram desde esse empréstimo
SELECT 
    Utilizador.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador,  -- Junta o primeiro e último nome do utilizador
    MAX(Emprestimo.data_emprestimo) AS ultimo_emprestimo,  -- Data do último empréstimo efetuado pelo utilizador
    CURRENT_DATE - MAX(Emprestimo.data_emprestimo) AS dias_desde_ultimo_emprestimo  -- Dias passados desde o último empréstimo
FROM Utilizador
-- LEFT OUTER JOIN é usado porque:
-- alguns utilizadores podem nunca ter efetuado empréstimos
-- garante que todos os utilizadores aparecem na lista, mesmo sem empréstimos
LEFT OUTER JOIN Emprestimo 
    ON Utilizador.ID_utilizador = Emprestimo.ID_utilizador
-- Agrupamento necessário para permitir funções de agregação e manter um registo por utilizador
GROUP BY 
    Utilizador.ID_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.ultimo_nome
ORDER BY dias_desde_ultimo_emprestimo DESC; -- Ordena os utilizadores do que há mais tempo não empresta para o que emprestou mais recentemente




-- INTERROGAÇÃO 9
-- Lista os recursos com maior número de reservas pendentes (ativas)
SELECT 
    Recurso.titulo, 
    COUNT(Reserva.ID_reserva) AS total_reservas_pendentes  -- Conta o número de reservas ativas por recurso
FROM Recurso
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido contar reservas para recursos que existem
-- recursos sem reservas ativas não aparecem
JOIN Reserva 
    ON Recurso.ID_recurso = Reserva.ID_recurso
WHERE Reserva.estado_reserva = 'ativa' -- Filtra apenas reservas que estão atualmente ativas
GROUP BY Recurso.ID_recurso, Recurso.titulo -- Agrupa por recurso para permitir a contagem de reservas
ORDER BY total_reservas_pendentes DESC; -- Ordena do recurso com mais reservas pendentes para o que tem menos




-- INTERROGAÇÃO 10
-- Lista completa de utilizadores e todas as suas atividades (emprestimos e reservas)
-- Inclui apenas utilizadores que têm pelo menos um empréstimo ou reserva
SELECT 
    Utilizador.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador,  -- Junta o primeiro e último nome do utilizador
    COUNT(DISTINCT Emprestimo.ID_emprestimo) AS total_emprestimos,  -- Conta o número total de empréstimos distintos por utilizador
    COUNT(DISTINCT Reserva.ID_reserva) AS total_reservas  -- Conta o número total de reservas distintas por utilizador
FROM Utilizador
-- FULL OUTER JOIN é usado porque:
-- queremos incluir todos os utilizadores que possam ter apenas empréstimos, apenas reservas ou ambos
FULL OUTER JOIN Emprestimo 
    ON Utilizador.ID_utilizador = Emprestimo.ID_utilizador
-- FULL OUTER JOIN é usado porque:
-- permite capturar utilizadores que possam ter apenas reservas mas não empréstimos
FULL OUTER JOIN Reserva 
    ON Utilizador.ID_utilizador = Reserva.ID_utilizador
-- Agrupamento necessário para permitir funções de agregação por utilizador
GROUP BY 
    Utilizador.ID_utilizador, 
    Utilizador.primeiro_nome, 
    Utilizador.ultimo_nome
HAVING COUNT(DISTINCT Emprestimo.ID_emprestimo) > 0 OR COUNT(DISTINCT Reserva.ID_reserva) > 0 -- Filtra apenas utilizadores com pelo menos uma atividade (empréstimo ou reserva)
ORDER BY total_emprestimos DESC, total_reservas DESC; -- Ordena pelo total de empréstimos decrescente, depois pelo total de reservas





-- INTERROGAÇÃO 11
-- Mostra utilizadores com reservas não levantadas após o prazo
SELECT 
    Utilizador.ID_utilizador, 
    CONCAT(Utilizador.primeiro_nome, ' ', Utilizador.ultimo_nome) AS nome_utilizador,  -- Junta o primeiro e último nome do utilizador
    Reserva.ID_reserva,  -- Identificador da reserva
    Reserva.data_reserva,  -- Data em que a reserva foi efetuada
    Reserva.data_limite_levantamento,  -- Data limite para levantar a reserva
    Reserva.data_levantamento  -- Data em que a reserva foi levantada (NULL se não levantada)
FROM Utilizador
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido analisar reservas que têm utilizador associado
JOIN Reserva 
    ON Utilizador.ID_utilizador = Reserva.ID_utilizador
-- Filtra reservas que não foram levantadas e cujo prazo já expirou
WHERE Reserva.data_levantamento IS NULL        
  AND Reserva.data_limite_levantamento < CURRENT_DATE  
ORDER BY Reserva.data_limite_levantamento ASC; -- Ordena pelo prazo de levantamento, do mais antigo para o mais recente





-- INTERROGAÇÃO 12
-- Lista recursos que nunca foram emprestados nem reservados
SELECT 
    Recurso.titulo, 
    CONCAT(Autor.primeiro_nome_autor, ' ', Autor.ultimo_nome_autor) AS autor,  -- Junta o primeiro e último nome do autor
    Categoria.nome_categoria  -- Categoria do recurso
FROM Recurso 
-- LEFT OUTER JOIN é essencial porque:
-- queremos incluir todos os recursos, mesmo os que nunca tiveram empréstimos
LEFT OUTER JOIN Emprestimo 
    ON Recurso.ID_recurso = Emprestimo.ID_recurso
-- LEFT OUTER JOIN é essencial porque:
-- queremos incluir todos os recursos, mesmo os que nunca tiveram reservas
LEFT OUTER JOIN Reserva 
    ON Recurso.ID_recurso = Reserva.ID_recurso
-- JOIN é usado porque:
-- todos os recursos têm autores definidos
JOIN Autor 
    ON Recurso.ID_autor = Autor.ID_autor
-- JOIN é usado porque:
-- todos os recursos têm uma categoria associada
JOIN Categoria 
    ON Recurso.ID_categoria = Categoria.ID_categoria
-- Filtra apenas recursos que nunca foram emprestados nem reservados
WHERE Emprestimo.ID_emprestimo IS NULL 
  AND Reserva.ID_reserva IS NULL
ORDER BY Recurso.titulo; -- Ordena os recursos alfabeticamente pelo título


-- INTERROGAÇÃO 12 (CORRIGIDA)
-- Lista os recursos que nunca foram emprestados nem reservados

SELECT 
    r.titulo,
    -- Como a relação entre Autor e Recurso é agora N:N,
    -- um recurso pode ter vários autores
    -- STRING_AGG permite apresentar todos os autores numa única linha
    STRING_AGG(
        CONCAT(a.primeiro_nome_autor, ' ', a.ultimo_nome_autor),
        ', '
        ORDER BY a.ultimo_nome_autor
    ) AS autores,
    -- Categoria do recurso
    c.nome_categoria
FROM Recurso r
-- LEFT JOIN é essencial porque:
-- queremos incluir todos os recursos, mesmo os que nunca tiveram empréstimos
LEFT JOIN Emprestimo em
    ON r.ID_recurso = em.ID_recurso
-- LEFT JOIN é essencial porque:
-- queremos incluir todos os recursos, mesmo os que nunca tiveram reservas
LEFT JOIN Reserva re
    ON r.ID_recurso = re.ID_recurso
-- Alteração principal:
-- a ligação direta entre Recurso e Autor deixou de existir
-- a relação N:N é feita através da tabela intermédia Recurso_Autor
JOIN Recurso_Autor ra
    ON r.ID_recurso = ra.ID_recurso
JOIN Autor a
    ON ra.ID_autor = a.ID_autor
-- JOIN é usado porque:
-- todos os recursos têm uma categoria associada
JOIN Categoria c
    ON r.ID_categoria = c.ID_categoria
-- Filtra apenas recursos que nunca foram emprestados nem reservados
-- A verificação de valores NULL funciona porque foram usados LEFT JOINs
WHERE em.ID_emprestimo IS NULL
  AND re.ID_reserva IS NULL
-- GROUP BY é obrigatório devido ao uso da função de agregação STRING_AGG
-- Garante uma única linha por recurso
GROUP BY
    r.ID_recurso,
    r.titulo,
    c.nome_categoria
-- Ordena os recursos alfabeticamente pelo título
ORDER BY r.titulo;



-- INTERROGAÇÃO 13
-- Mostra o total de empréstimos por idioma e a percentagem correspondente em relação ao total de empréstimos
SELECT 
    Recurso.idioma, 
    COUNT(Emprestimo.id_emprestimo) AS total_emprestimos,  -- Conta o número de empréstimos por idioma
    ROUND(100.0 * COUNT(Emprestimo.id_emprestimo) / SUM(COUNT(Emprestimo.id_emprestimo)) OVER (), 2) AS percentagem_emprestimos  -- Calcula a percentagem do total de empréstimos
FROM Emprestimo 
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido contar empréstimos que estejam associados a um recurso existente
JOIN Recurso 
    ON Emprestimo.ID_recurso = Recurso.ID_recurso
GROUP BY Recurso.idioma -- Agrupa os resultados por idioma do recurso
ORDER BY total_emprestimos DESC; -- Ordena os idiomas pelo total de empréstimos, do maior para o menor




-- INTERROGAÇÃO 14
-- Conta o número de empréstimos por mês no último ano
SELECT 
    TO_CHAR(date_trunc('month', data_emprestimo), 'YYYY-MM') AS mes,  -- Converte a data do empréstimo para o formato AAAA-MM, truncando ao início do mês
    COUNT(*) AS total_emprestimos  -- Conta o total de empréstimos no mês
FROM Emprestimo
WHERE data_emprestimo >= (CURRENT_DATE - INTERVAL '12 months') -- Filtra apenas empréstimos do último ano
GROUP BY date_trunc('month', data_emprestimo) -- Agrupa por mês (truncado para o primeiro dia do mês)
ORDER BY mes; -- Ordena cronologicamente pelo mês





-- INTERROGAÇÃO 15
-- Mostra o total de empréstimos por autor, do mais para o menos emprestado
SELECT 
    Autor.ID_autor, 
    CONCAT(Autor.primeiro_nome_autor, ' ', Autor.ultimo_nome_autor) AS nome_autor,  -- Junta o primeiro e último nome do autor
    COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos  -- Conta o total de empréstimos de recursos do autor
FROM Autor
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido considerar autores que tenham recursos associados
JOIN Recurso 
    ON Autor.ID_autor = Recurso.ID_autor
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido contar empréstimos de recursos existentes
JOIN Emprestimo 
    ON Recurso.ID_recurso = Emprestimo.ID_recurso
GROUP BY Autor.ID_autor, nome_autor -- Agrupa por autor para permitir contagem dos empréstimos
ORDER BY total_emprestimos DESC; -- Ordena do autor com mais empréstimos para o menos




-- INTERROGAÇÃO 15 (CORRIGIDA)
-- Mostra o total de empréstimos por autor, do mais para o menos emprestado

SELECT 
    a.ID_autor,
    -- Junta o primeiro e último nome do autor
    CONCAT(a.primeiro_nome_autor, ' ', a.ultimo_nome_autor) AS nome_autor,
    -- Conta o total de empréstimos dos recursos associados ao autor
    COUNT(em.ID_emprestimo) AS total_emprestimos
FROM Autor a
-- Alteração principal:
-- A ligação direta entre Autor e Recurso deixou de existir
-- A relação N:N é estabelecida através da tabela intermédia Recurso_Autor
JOIN Recurso_Autor ra
    ON a.ID_autor = ra.ID_autor
JOIN Recurso r
    ON ra.ID_recurso = r.ID_recurso
-- JOIN é adequado porque:
-- apenas empréstimos efetivamente realizados devem ser contabilizados
JOIN Emprestimo em
    ON r.ID_recurso = em.ID_recurso
-- Agrupa por autor para permitir a contagem correta dos empréstimos
GROUP BY
    a.ID_autor,
    nome_autor
-- Ordena do autor com mais empréstimos para o autor com menos empréstimos
ORDER BY total_emprestimos DESC;




-- INTERROGAÇÃO 16
-- Classifica os empréstimos de acordo com a pontualidade da devolução e calcula percentagens
SELECT 
    CASE 
        WHEN Emprestimo.data_devolucao_efetiva < Emprestimo.data_devolucao_prevista THEN 'Adiantado'  -- Empréstimos devolvidos antes da data prevista
        WHEN Emprestimo.data_devolucao_efetiva = Emprestimo.data_devolucao_prevista THEN 'No dia da devolução prevista'  -- Empréstimos devolvidos exatamente na data prevista
        ELSE 'Atrasado'  -- Empréstimos devolvidos após a data prevista
    END AS tipo_devolucao,
    COUNT(*) AS total,  -- Conta o total de empréstimos em cada categoria
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentagem  -- Calcula a percentagem de cada tipo em relação ao total de empréstimos
FROM Emprestimo
WHERE Emprestimo.data_devolucao_efetiva IS NOT NULL -- Filtra apenas empréstimos já devolvidos
GROUP BY tipo_devolucao; -- Agrupa pelo tipo de devolução para permitir contagem e cálculo de percentagem





-- INTERROGAÇÃO 17
-- Mostra os cursos dos alunos com mais empréstimos e a percentagem do total de empréstimos
SELECT 
    Aluno.curso,  -- Curso do aluno
    COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos,  -- Conta o total de empréstimos efetuados por alunos desse curso
    CONCAT(
        ROUND(
            (COUNT(Emprestimo.ID_emprestimo)::DECIMAL / (SELECT COUNT(*) FROM Emprestimo)) * 100, 2
        ), 
        ' %'
    ) AS percentagem_total  -- Calcula a percentagem em relação ao total de empréstimos na biblioteca
FROM Emprestimo
-- JOIN (INNER JOIN) é adequado porque:
-- cada empréstimo deve estar associado a um utilizador existente
JOIN Utilizador 
    ON Emprestimo.ID_utilizador = Utilizador.ID_utilizador
-- JOIN (INNER JOIN) é adequado porque:
-- só faz sentido considerar alunos (não funcionários ou outros tipos de utilizador)
JOIN Aluno 
    ON Aluno.ID_utilizador = Utilizador.ID_utilizador
GROUP BY Aluno.curso -- Agrupa os resultados por curso para permitir contagem
ORDER BY total_emprestimos DESC; -- Ordena do curso com mais empréstimos para o que tem menos






--INTERROGAÇAO 18
--Salários medios dos funcionários por cargo
SELECT cargo, -- Mostra o cargo do funcionário
    ROUND(AVG(salario), 2) AS salario_medio, -- Calcula o salário médio do cargo e arredonda para 2 casas decimais
    ROUND(MIN(salario), 2) AS salario_minimo, -- Calcula o salário mínimo do cargo e arredonda para 2 casas decimais
    ROUND(MAX(salario), 2) AS salario_maximo, -- Calcula o salário máximo do cargo e arredonda para 2 casas decimais
    COUNT(*) AS numero_funcionarios -- Conta o número de funcionários em cada cargo
FROM Funcionario
GROUP BY cargo -- Agrupa os resultados por cargo, para calcular as estatísticas por grup
ORDER BY salario_medio DESC; -- Ordena os cargos do maior para o menor salário médio




--INTERROGAÇAO 19
--utilizadores por faixas de idade
SELECT 
    -- Define a faixa etária de cada utilizador com base na coluna 'idade'
    CASE 
        WHEN idade BETWEEN 15 AND 20 THEN '15-20 anos'
        WHEN idade BETWEEN 21 AND 25 THEN '21-25 anos'
        WHEN idade BETWEEN 26 AND 35 THEN '26-35 anos'
        WHEN idade BETWEEN 36 AND 45 THEN '36-45 anos'
        WHEN idade BETWEEN 46 AND 55 THEN '46-55 anos'
        WHEN idade BETWEEN 56 AND 65 THEN '56-65 anos'
        WHEN idade > 65 THEN '65+ anos'
        ELSE 'Idade desconhecida'  -- Caso a idade esteja NULL ou inválida
    END AS faixa_etaria, 
    COUNT(*) AS total_utilizadores, -- Conta o número de utilizadores em cada faixa etária
    -- Calcula a percentagem de utilizadores de cada faixa em relação ao total
    -- CAST para DECIMAL para evitar arredondamento de inteiro
    -- ROUND para limitar a 2 casas decimais
    -- CONCAT adiciona o símbolo '%'
    CONCAT(ROUND((COUNT(*)::DECIMAL / (SELECT COUNT(*) FROM Utilizador)) * 100, 2),' %') AS percentagem_total
FROM Utilizador
GROUP BY faixa_etaria -- Agrupa os utilizadores por faixa etária
ORDER BY faixa_etaria; -- Ordena os resultados pelas faixas de idade




--INTERROGAÇAO 20 
--recurso com mais emprestimos de cada tipo de rescurso e o total de emprestimos
SELECT tipo_recurso, titulo, total_emprestimos
FROM (
    -- Recursos do tipo 'Livro'
    SELECT 
        'Livro' AS tipo_recurso,  -- Define o tipo do recurso como 'Livro'
        Recurso.titulo,  -- Seleciona o título do recurso
        COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos,  -- Conta o número de empréstimos associados a este recurso
        ROW_NUMBER() OVER (
            PARTITION BY 'Livro'  -- Numera os livros separadamente
            ORDER BY COUNT(Emprestimo.ID_emprestimo) DESC -- Ordena por número de empréstimos, maior primeiro
            ) AS lista 
    FROM Emprestimo
    JOIN Recurso ON Emprestimo.ID_recurso = Recurso.ID_recurso -- JOIN necessário para obter os detalhes do recurso (como título)
    JOIN Livro ON Livro.ID_recurso = Recurso.ID_recurso -- JOIN necessário para filtrar apenas recursos que são livros
    GROUP BY Recurso.titulo

    UNION ALL

    SELECT 
        'EBook' AS tipo_recurso,  -- Define o tipo do recurso como 'EBook'
        Recurso.titulo,  -- Seleciona o título do recurso
        COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos,  -- Conta o número de empréstimos associados a este recurso
        ROW_NUMBER() OVER (
            PARTITION BY 'EBook'  -- Numera os ebooks separadamente
            ORDER BY COUNT(Emprestimo.ID_emprestimo) DESC -- Ordena por número de empréstimos, maior primeiro
            ) AS lista
    FROM Emprestimo
    JOIN Recurso ON Emprestimo.ID_recurso = Recurso.ID_recurso -- JOIN necessário para obter os detalhes do recurso (como título)
    JOIN EBook ON EBook.ID_recurso = Recurso.ID_recurso -- JOIN necessário para filtrar apenas recursos que são ebooks
    GROUP BY Recurso.titulo

    UNION ALL
        -- Recursos do tipo 'Periódico'
    SELECT 
        'Periódico' AS tipo_recurso, -- Define o tipo do recurso como 'Periódico'
        Recurso.titulo, -- Seleciona o título do recurso
        COUNT(Emprestimo.ID_emprestimo) AS total_emprestimos, -- Conta o número de empréstimos associados a este recurso
        ROW_NUMBER() OVER (
            PARTITION BY 'Periódico'  -- Numera os periódicos separadamente
            ORDER BY COUNT(Emprestimo.ID_emprestimo) DESC -- Ordena por número de empréstimos, maior primeiro
            ) AS lista
    FROM Emprestimo
    JOIN Recurso ON Emprestimo.ID_recurso = Recurso.ID_recurso -- JOIN necessário para obter os detalhes do recurso (como título)
    JOIN Periodico ON Periodico.ID_recurso = Recurso.ID_recurso   -- JOIN necessário para filtrar apenas recursos que são periódicos
    GROUP BY Recurso.titulo 
) AS dados
WHERE lista = 1   -- Seleciona apenas o recurso com maior número de reservas, ou seja, a posição 1 no ranking
ORDER BY total_emprestimos DESC; -- Ordena o resultado final pelo número total de reservas do maior para o menor, para o primeiro ser o mais reservado




--INTERROGAÇAO 21
--Percentagem de renovação de empréstimos por tipo de utilizador--
SELECT tipo_utilizador,
    COUNT(*) AS total_emprestimos, -- Total de empréstimos realizados por cada tipo de utilizador
    SUM(CASE WHEN numero_renovacoes > 0 THEN 1 ELSE 0 END) AS emprestimos_renovados,  -- Conta apenas os empréstimos que tiveram pelo menos uma renovação
    -- Calcula a percentagem de empréstimos renovados e formata como string com '%'
    CONCAT(ROUND((SUM(CASE WHEN numero_renovacoes > 0 THEN 1 ELSE 0 END)::DECIMAL / COUNT(*)) * 100, 2),'%') AS percentagem_renovacao 
FROM (
     -- Subquery para identificar o tipo de utilizador de cada empréstimo
    SELECT Emprestimo.ID_emprestimo, Emprestimo.numero_renovacoes,
        CASE 
            WHEN Aluno.ID_utilizador IS NOT NULL THEN 'Aluno'
            WHEN Professor.ID_utilizador IS NOT NULL THEN 'Professor'
            WHEN Funcionario.ID_utilizador IS NOT NULL THEN 'Funcionario'
            ELSE 'Outro'
        END AS tipo_utilizador
    FROM Emprestimo
    LEFT JOIN Aluno ON Emprestimo.ID_utilizador = Aluno.ID_utilizador 
    -- LEFT JOIN utilizado para verificar se o utilizador é um aluno
    -- Mantém todos os empréstimos, mesmo que o utilizador não seja aluno
    LEFT JOIN Professor ON Emprestimo.ID_utilizador = Professor.ID_utilizador
    -- LEFT JOIN utilizado para verificar se o utilizador é professor
    -- Mantém os empréstimos, mesmo que não seja professor
    LEFT JOIN Funcionario ON Emprestimo.ID_utilizador = Funcionario.ID_utilizador
    -- LEFT JOIN utilizado para verificar se o utilizador é funcionário
    -- Mantém os empréstimos, mesmo que não seja funcionário
) AS dados
GROUP BY tipo_utilizador -- Agrupa os resultados por tipo de utilizador para calcular totais e percentagens
ORDER BY tipo_utilizador; -- Ordena alfabeticamente por tipo de utilizador



--INTERROGAÇAO 22
-- Determinar, para cada tipo de recurso (Livro, EBook e Periódico), qual o recurso mais reservado.
-- A interrogação devolve apenas UM recurso por tipo, ou seja, aquele que tem o maior número de reservas.

SELECT tipo_recurso, titulo, total_reservas
FROM (
    -- Recursos do tipo LIVRO
    SELECT 'Livro' AS tipo_recurso, -- Identifica explicitamente o tipo de recurso
        Recurso.titulo,   -- Título do recurso (comum a todos os tipos)
        COUNT(Reserva.ID_reserva) AS total_reservas, -- Número total de reservas do livro
        ROW_NUMBER() OVER (PARTITION BY 'Livro' ORDER BY COUNT(Reserva.ID_reserva) DESC) AS lista -- Atribui uma posição a cada livro e ordena por número de reservas (do maior para o menor)
    FROM Reserva
    JOIN Recurso ON Reserva.ID_recurso = Recurso.ID_recurso -- JOIN com Recurso para obter informação geral do recurso
    JOIN Livro ON Livro.ID_recurso = Recurso.ID_recurso -- JOIN com Livro para garantir que apenas recursos do tipo Livro são considerados neste bloco
    GROUP BY Recurso.titulo -- Agrupamento por título para poder contar o número de reservas

    UNION ALL
     -- Recursos do tipo EBOOK
    SELECT 'EBook' AS tipo_recurso,  -- Identifica o tipo de recurso
        Recurso.titulo,
        COUNT(Reserva.ID_reserva) AS total_reservas,
        ROW_NUMBER() OVER (PARTITION BY 'EBook' ORDER BY COUNT(Reserva.ID_reserva) DESC) AS lista -- Ranking dos ebooks com base no número de reservas
    FROM Reserva 
    JOIN Recurso ON Reserva.ID_recurso = Recurso.ID_recurso  --JOIN com Recurso para obter informação geral do recurso
    JOIN EBook ON EBook.ID_recurso = Recurso.ID_recurso -- JOIN com EBook para garantir que apenas recursos do tipo EBook são considerados neste bloco
    GROUP BY Recurso.titulo

    UNION ALL
    -- Recursos do tipo PERIODICO
    SELECT 
        'Periódico' AS tipo_recurso, -- Identifica o tipo de recurso
        Recurso.titulo,
        COUNT(Reserva.ID_reserva) AS total_reservas,
        ROW_NUMBER() OVER (PARTITION BY 'Periódico' ORDER BY COUNT(Reserva.ID_reserva) DESC) AS lista
    FROM Reserva
    JOIN Recurso ON Reserva.ID_recurso = Recurso.ID_recurso -- JOIN com Recurso para obter informação geral do recurso
    JOIN Periodico ON Periodico.ID_recurso = Recurso.ID_recurso -- JOIN com Periodico para garantir que apenas recursos do tipo Periódico são considerados neste bloco
    GROUP BY Recurso.titulo
) AS dados
WHERE lista = 1 -- Seleciona apenas o recurso com maior número de reservas, ou seja, a posição 1 no ranking
ORDER BY total_reservas DESC; -- Ordena o resultado final pelo número total de reservas do maior para o menor, para o primeiro ser o mais reservado


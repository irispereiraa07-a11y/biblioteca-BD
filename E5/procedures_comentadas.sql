
SET search_path TO bd048_schema, public;


--PROCEDURE 1
-- atualiza o valor da multa
CREATE OR REPLACE PROCEDURE atualizar_valor_multas()
LANGUAGE plpgsql AS $$
BEGIN
    -- Atualização das multas PENDENTES
    UPDATE Multa
    -- O valor da multa é calculado com base na diferença entre a data atual e a data de devolução prevista
    SET valor = (CURRENT_DATE - Emprestimo.data_devolucao_prevista) * 0.50  
    FROM Emprestimo
    WHERE Multa.ID_emprestimo = Emprestimo.ID_emprestimo
      AND Multa.estado_multa = 'pendente'
      AND Emprestimo.data_devolucao_efetiva IS NULL      -- Caso em que o empréstimo ainda NÃO foi devolvido
      AND CURRENT_DATE > Emprestimo.data_devolucao_prevista;

    -- Atualização das multas PAGAS
    UPDATE Multa
      -- O valor da multa é calculado com base na diferença entre a data de devolução efetiva e a data de devolução prevista
    SET valor = (Emprestimo.data_devolucao_efetiva - Emprestimo.data_devolucao_prevista) * 0.50
    FROM Emprestimo
    WHERE Multa.ID_emprestimo = Emprestimo.ID_emprestimo
      AND Multa.estado_multa = 'pago'
      AND Emprestimo.data_devolucao_efetiva IS NOT NULL    -- Caso em que o empréstimo JÁ foi devolvido
      AND Emprestimo.data_devolucao_efetiva > Emprestimo.data_devolucao_prevista;

    RAISE NOTICE 'Multas atualizadas com sucesso.';  -- Mensagem informativa exibida após a execução da procedure
END;
$$;

CALL  atualizar_valor_multas();

--PROCEDURE 2
-- Renova emprestimo e verifica se existem todas as condiçoes para tal

CREATE OR REPLACE PROCEDURE renovar_emprestimo(p_id_emprestimo INT)
LANGUAGE plpgsql AS $$
DECLARE 
    n_renovacoes INT; -- guarda o número atual de renovações do empréstimo
    estado TEXT;  -- guarda o estado atual do empréstimo
BEGIN
    SELECT numero_renovacoes, estado_emprestimo   -- Obtém o número de renovações e o estado do empréstimo
    INTO n_renovacoes, estado
    FROM Emprestimo
    WHERE ID_emprestimo = p_id_emprestimo;
    IF NOT FOUND THEN   -- Verifica se o empréstimo existe
        RAISE NOTICE 'Empréstimo não existe.';
        RETURN;
    END IF;
    IF estado <> 'em curso' THEN   -- Verifica se o empréstimo está em curso
    -- Apenas empréstimos em curso podem ser renovados
        RAISE NOTICE 'Não é possível renovar um empréstimo que não está em curso.';  
        RETURN;
    ELSIF n_renovacoes >= 2 THEN  -- Verifica se o número máximo de renovações (2) já foi atingido
        RAISE NOTICE 'Não é possível renovar mais de 2 vezes.';
        RETURN;
    ELSE
        UPDATE Emprestimo  -- Caso todas as condições sejam satisfeitas, o empréstimo é renovado
        SET data_emprestimo = CURRENT_DATE,  -- A data de empréstimo passa a ser a data atual
            data_devolucao_prevista = CURRENT_DATE + INTERVAL '15 days',  -- A nova data de devolução prevista é 15 dias após a data atual
            numero_renovacoes = numero_renovacoes + 1 -- O número de renovações é incrementado em 1
        WHERE ID_emprestimo = p_id_emprestimo;
        RAISE NOTICE 'Empréstimo renovado com sucesso!';  -- Mensagem informativa exibida após a renovação bem-sucedida
    END IF;
END;
$$;




--PROCEDURE 3
--Realiza um emprestimo. 
-- As condições associadas à realização do empréstimo
-- (ex.: disponibilidade do recurso, funcionário correto, etc.) não são verificadas nesta procedure, pois essa validação
-- é assegurada por uma trigger associada à tabela Emprestimo

CREATE OR REPLACE PROCEDURE fazer_emprestimo(p_id_utilizador INT, p_id_recurso INT, p_id_funcionario INT)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO Emprestimo (ID_utilizador, ID_funcionario, ID_recurso, data_emprestimo) -- Insere um novo registo na tabela Emprestimo
    VALUES (p_id_utilizador, p_id_funcionario, p_id_recurso, CURRENT_DATE);   -- A data do empréstimo é definida automaticamente como a data atual
    RAISE NOTICE 'Empréstimo realizado com sucesso.'; -- Mensagem informativa exibida após a realização do empréstimo
END;
$$;



--PROCEDURE 4
--Cancela reservas automaticamente se não forem levantar o recurso no prazo 
-- Uma reserva é considerada expirada quando:
-- Está ativa
-- A data limite de levantamento já passou
-- O recurso não foi levantado
CREATE OR REPLACE PROCEDURE cancelar_reservas_expiradas()
LANGUAGE plpgsql AS $$
DECLARE
    total_canceladas INT;  -- guarda o número de reservas canceladas
BEGIN
    UPDATE Reserva   -- Atualiza o estado das reservas que se encontram expiradas
    SET estado_reserva = 'cancelado' -- Muda o estado de 'ativa' para 'cancelado'
    WHERE estado_reserva = 'ativa'
      AND data_limite_levantamento < CURRENT_DATE -- prazo expirado
      AND data_levantamento IS NULL;   -- não foi levantada
    GET DIAGNOSTICS total_canceladas = ROW_COUNT; -- Obtém o número de linhas afetadas pelo UPDATE
    IF total_canceladas = 0 THEN
    -- Apresenta uma mensagem informativa consoante o número de reservas canceladas
        RAISE NOTICE 'Não há reservas expiradas para cancelar.';
    ELSE
        RAISE NOTICE '% reserva(s) expiradas foram canceladas.', total_canceladas;
    END IF;
END;
$$;


 
--FUNCTION 1
-- Retorna os emprestimos, os emprestimos atrasados e multas pendentes
CREATE OR REPLACE FUNCTION estatisticas_biblioteca()
RETURNS TABLE (
    total_emprestimos INT,
    emprestimos_atrasados INT,
    total_multas_pendentes INT
) AS $$
BEGIN
    SELECT COUNT(*) INTO total_emprestimos   -- Conta o número total de empréstimos registados na base de dados
    FROM Emprestimo; 

    SELECT COUNT(*) INTO emprestimos_atrasados -- Conta o número de empréstimos em atraso
    FROM Emprestimo
    WHERE data_devolucao_efetiva IS NULL  -- Considera apenas empréstimos que ainda não foram devolvidos
      AND data_devolucao_prevista < CURRENT_DATE; -- e cuja data de devolução prevista já foi ultrapassada

    SELECT COUNT(*) INTO total_multas_pendentes  
    FROM Multa
    WHERE estado_multa = 'pendente';  -- Conta o número total de multas que se encontram pendentes

    RETURN NEXT;  -- Retorna uma única linha com os valores calculados
END;
$$ LANGUAGE plpgsql;





--FUNCTION 2 
-- Regista um novo utilizador no sistema
-- Valida os dados fornecidos e insere a informação nas tabelas adequadas

CREATE OR REPLACE FUNCTION registar_utilizador(
    p_primeiro_nome VARCHAR,
    p_segundo_nome VARCHAR,
    p_ultimo_nome VARCHAR,
    p_email VARCHAR,
    p_numero_telemovel VARCHAR,
    p_nome_rua VARCHAR,
    p_numero_casa VARCHAR,
    p_cidade VARCHAR,
    p_codigo_postal VARCHAR,
    p_data_nascimento DATE,
    p_tipo VARCHAR,
    -- Dados específicos de ALUNO
    p_numero_aluno VARCHAR DEFAULT NULL,
    p_ano INTEGER DEFAULT NULL,
    p_curso VARCHAR DEFAULT NULL,
    p_ano_ingresso INTEGER DEFAULT NULL,
    -- Dados específicos de PROFESSOR
    p_departamento VARCHAR DEFAULT NULL,
    p_especializacao VARCHAR DEFAULT NULL,
    p_disciplinas_lecionadas VARCHAR DEFAULT NULL,
    -- Dados específicos de FUNCIONÁRIO
    p_cargo VARCHAR DEFAULT NULL,
    p_data_contratacao DATE DEFAULT NULL,
    p_salario NUMERIC(10,2) DEFAULT NULL,
    p_horario_trabalho VARCHAR DEFAULT NULL,
    p_pode_emprestar BOOLEAN DEFAULT TRUE
)
RETURNS TEXT AS $$
DECLARE
    v_id INT; -- guarda o ID do utilizador recém-criado

BEGIN
    IF p_tipo NOT IN ('aluno', 'professor', 'funcionario') THEN
        RETURN format('Tipo inválido: %s. Deve ser aluno, professor ou funcionario.', p_tipo);
    END IF;  -- Validação do tipo de utilizador(tem de ser aluno, professor ou funcionário)

    IF p_primeiro_nome IS NULL OR p_ultimo_nome IS NULL OR p_email IS NULL OR p_numero_telemovel IS NULL THEN
        RETURN 'Campos obrigatórios em falta (nome, email ou número de telemóvel).'; 
    END IF;  -- Verifica se os campos obrigatórios estão preenchidos

    IF EXISTS (SELECT 1 FROM Utilizador WHERE email = p_email) THEN
        RETURN format('Já existe um utilizador com o email "%s".', p_email);
    END IF; -- Verifica se o email já está em uso(tems de ser único)

    IF EXISTS (SELECT 1 FROM Utilizador WHERE numero_telemovel = p_numero_telemovel) THEN
        RETURN format('Já existe um utilizador com o número "%s".', p_numero_telemovel);
    END IF; -- Verifica se o telemóvel já está em uso(tem de ser único)

    IF p_tipo = 'aluno' THEN
        IF p_numero_aluno IS NULL OR p_curso IS NULL THEN
            RETURN 'Para alunos é necessário indicar número de aluno e curso.';
        END IF;  -- Validação dos campos específicos para alunos

    ELSIF p_tipo = 'professor' THEN
        IF p_departamento IS NULL THEN
            RETURN 'Para professores é necessário indicar o departamento.';
        END IF; -- Validação dos campos específicos para professores

    ELSIF p_tipo = 'funcionario' THEN
        IF p_cargo IS NULL THEN
            RETURN 'Para funcionários é necessário indicar o cargo.';
        END IF; -- Validação dos campos específicos para funcionários
    END IF;

    INSERT INTO Utilizador (primeiro_nome, segundo_nome, ultimo_nome, email, numero_telemovel, nome_rua, numero_casa, cidade, codigo_postal, data_nascimento)
    VALUES (p_primeiro_nome, p_segundo_nome, p_ultimo_nome, p_email, p_numero_telemovel, p_nome_rua, p_numero_casa, p_cidade, p_codigo_postal, p_data_nascimento)
    RETURNING ID_utilizador INTO v_id;   -- Inserção do utilizador na tabela principal Utilizador

    IF p_tipo = 'aluno' THEN
        INSERT INTO Aluno (ID_utilizador, numero_aluno, ano, curso, ano_ingresso)  -- Inserção dos dados específicos na tabela Aluno
        VALUES (v_id, p_numero_aluno, COALESCE(p_ano, 1), p_curso, COALESCE(p_ano_ingresso, EXTRACT(YEAR FROM CURRENT_DATE))); 

    ELSIF p_tipo = 'professor' THEN -- Inserção dos dados específicos na tabela Professor
        INSERT INTO Professor (ID_utilizador, departamento, especializacao, disciplinas_lecionadas)
        VALUES (v_id, p_departamento, p_especializacao, p_disciplinas_lecionadas); 

    ELSE  -- Inserção dos dados específicos na tabela Funcionario
        INSERT INTO Funcionario (ID_utilizador, cargo, data_contratacao, salario, horario_trabalho, pode_emprestar)
        VALUES (v_id, p_cargo, COALESCE(p_data_contratacao, CURRENT_DATE), COALESCE(p_salario, 0), p_horario_trabalho, COALESCE(p_pode_emprestar, TRUE));
    END IF;

    RETURN format('%s registado com sucesso. ID Utilizador: %s . Nome: %s %s %s',
        INITCAP(p_tipo), v_id, p_primeiro_nome, COALESCE(p_segundo_nome, ''), p_ultimo_nome);  -- Mensagem de sucesso com informação do utilizador criado
END;
$$ LANGUAGE plpgsql;

  


-- FUNCTION 3
--Mostra a prioridade de emprestimos pelo tempo de reserva
-- Quanto mais antiga a reserva, maior a prioridade
CREATE OR REPLACE FUNCTION prioridade_reserva(p_id_recurso INTEGER)
RETURNS TABLE(
    prioridade INTEGER, -- posição do utilizador na fila de prioridade
    nome_utilizador VARCHAR, -- nome completo do utilizador
    titulo_recurso VARCHAR,  -- título do recurso reservado
    data_reserva DATE -- data em que a reserva foi efetuada
) AS $$
BEGIN
    RETURN QUERY  -- Permite devolver diretamente o resultado de um SELECT para funções que retornam uma tabela
    SELECT
        -- Atribui uma prioridade numérica a cada reserva
        -- ROW_NUMBER gera um número sequencial começando em 1
        -- A ordenação é feita pela data da reserva (mais antiga primeiro)
        ROW_NUMBER() OVER (ORDER BY Reserva.data_reserva ASC)::INTEGER AS prioridade, 
        (Utilizador.primeiro_nome || ' ' ||  Utilizador.ultimo_nome)::VARCHAR AS nome_utilizador,  -- Junta o primeiro nome e o último nome do utilizador para formar o nome completo
        Recurso.titulo,
        Reserva.data_reserva
    FROM Reserva 
    JOIN Utilizador ON Reserva.ID_utilizador = Utilizador.ID_utilizador -- Junta a tabela Utilizador para obter os dados do utilizador responsável pela reserva
    JOIN Recurso ON Reserva.ID_recurso = Recurso.ID_recurso  -- Junta a tabela Recurso para obter os dados do recurso reservado
    WHERE Reserva.ID_recurso = p_id_recurso
      AND Reserva.estado_reserva = 'ativa'    -- Filtra apenas as reservas que ainda se encontram ativas
    ORDER BY Reserva.data_reserva ASC;     -- Garante que o resultado final está ordenado da reserva mais antiga para a mais recente
END;
$$ LANGUAGE plpgsql;



--FUNCTION 4
-- Função responsável por:
-- 1) Atualizar o estado dos empréstimos que ultrapassaram a data prevista de devolução
-- 2) Criar automaticamente uma multa associada aos empréstimos em atraso caso ainda não exista uma multa registada

CREATE OR REPLACE FUNCTION atualizar_atrasos_e_multas()
RETURNS VOID AS $$
BEGIN
    UPDATE Emprestimo -- Atualiza o estado dos empréstimos
    SET estado_emprestimo = 'atrasado'
    WHERE estado_emprestimo = 'em curso'
      AND data_devolucao_prevista < CURRENT_DATE;  -- Passa de 'em curso' para 'atrasado' todos os empréstimos cuja data de devolução prevista já foi ultrapassada

    INSERT INTO Multa (ID_emprestimo, data_aplicacao, data_pagamento, estado_multa) 
    SELECT e.ID_emprestimo, e.data_devolucao_prevista, NULL, 'pendente'
    FROM Emprestimo e
    WHERE e.estado_emprestimo = 'atrasado' -- Insere multas para empréstimos que estão em atraso
      AND NOT EXISTS (
          SELECT 1 
          FROM Multa m 
          WHERE m.ID_emprestimo = e.ID_emprestimo
      ); -- Apenas cria a multa se ainda não existir uma multa associada ao respetivo empréstimo
END;
$$ LANGUAGE plpgsql;

SELECT * FROM atualizar_atrasos_e_multas();
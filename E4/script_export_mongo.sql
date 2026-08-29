SET search_path TO bd048_schema, public;

-- Estes SELECTS GERAM UM FICHEIRO JSON COM OS DADOS DAS TABELAS
-- ESTES FICHEIROS ESTÃO INCLUÍDOS NA ENTREGA COMO dados_recurso.json, dados_utilizadores.json, dados_reserva.json, dados_emprestimo.json
-- Depois abra o ficheiro script_import_mongodb.ps1 para importar os dados para o MongoDB e substitua o caminho dos ficheiros pelos corretos no seu computador



-- EXPORTAR RECURSO

SELECT json_build_object(
        '_id', r.ID_recurso,
        'titulo', r.titulo,
        'ano_publicacao', CAST(r.ano_publicacao AS INTEGER),
        'idioma', r.idioma,
        'disponibilidade', COALESCE(r.disponibilidade, 'disponivel'),
        'estado', COALESCE(r.estado, 'Bom'),
        'tipo_recurso', CASE 
            WHEN l.ID_recurso IS NOT NULL THEN 'Livro'
            WHEN e.ID_recurso IS NOT NULL THEN 'EBook'
            WHEN p.ID_recurso IS NOT NULL THEN 'Periodico'
            ELSE 'Livro'
        END,
        'autores', (
            SELECT STRING_AGG(
                a.primeiro_nome_autor || COALESCE(' ' || a.segundo_nome_autor,'') || ' ' || a.ultimo_nome_autor, ', '
            )
            FROM Autor a
            WHERE a.ID_autor = r.ID_autor
        ),
        'categoria', (SELECT c.nome_categoria FROM Categoria c WHERE c.ID_categoria = r.ID_categoria),
        'editora', (SELECT ed.nome_editora FROM Editora ed WHERE ed.ID_editora = r.ID_editora),
        'detalhes_livro', CASE WHEN l.ID_recurso IS NOT NULL THEN 
            json_build_object(
                'ISBN', l.ISBN,
                'edicao', CAST(l.edicao AS INTEGER),
                'volume', CAST(l.volume AS INTEGER),
                'localizacao', l.localizacao
            )
        ELSE NULL END,
        'detalhes_ebook', CASE WHEN e.ID_recurso IS NOT NULL THEN 
            json_build_object(
                'link_acesso', e.link_acesso,
                'formato', e.formato,
                'tamanho_ficheiro', e.tamanho_ficheiro
            )
        ELSE NULL END,
        'detalhes_periodico', CASE WHEN p.ID_recurso IS NOT NULL THEN 
            json_build_object(
                'ISSN', p.ISSN,
                'frequencia_publicacao', p.frequencia_publicacao,
                'numero_edicao', CAST(p.numero_edicao AS INTEGER)
            )
        ELSE NULL END
)
FROM Recurso r
LEFT JOIN Livro l ON l.ID_recurso = r.ID_recurso
LEFT JOIN EBook e ON e.ID_recurso = r.ID_recurso
LEFT JOIN Periodico p ON p.ID_recurso = r.ID_recurso;


-- EXPORTAR EMPRESTIMO

SELECT json_build_object(
    '_id', CAST(e.ID_emprestimo AS int),
    'ID_utilizador', e.ID_utilizador,
    'nome_utilizador', u.primeiro_nome || COALESCE(' ' || u.segundo_nome, '') || ' ' || u.ultimo_nome,
    'email_utilizador', u.email,
    'tipo_utilizador', CASE
        WHEN a.ID_utilizador IS NOT NULL THEN 'Aluno'
        WHEN p.ID_utilizador IS NOT NULL THEN 'Professor'
        WHEN f.ID_utilizador IS NOT NULL THEN 'Funcionario'
        ELSE 'Desconhecido'
    END,
    'ID_recurso', e.ID_recurso,
    'titulo_recurso', r.titulo,
    'tipo_recurso', CASE 
        WHEN l.ID_recurso IS NOT NULL THEN 'Livro'
        WHEN eb.ID_recurso IS NOT NULL THEN 'EBook'
        WHEN pr.ID_recurso IS NOT NULL THEN 'Periodico'
        ELSE 'Livro'
    END,
    'data_emprestimo', e.data_emprestimo,
    'data_devolucao_prevista', e.data_devolucao_prevista,
    'data_devolucao_efetiva', e.data_devolucao_efetiva,
    'estado_emprestimo', e.estado_emprestimo,
    'numero_renovacoes', e.numero_renovacoes,
    'multa', CASE
        WHEN e.estado_emprestimo IN ('atrasado', 'concluído com atraso') THEN
            (SELECT json_build_object(
                'ID_multa', m2.ID_multa,
                'valor', m2.valor,
                'data_aplicacao', m2.data_aplicacao,
                'data_pagamento', m2.data_pagamento,
                'estado_multa', m2.estado_multa
            )
            FROM Multa m2
            WHERE m2.ID_emprestimo = e.ID_emprestimo
            ORDER BY m2.data_aplicacao DESC
            LIMIT 1)
        ELSE NULL
    END,
    'ID_funcionario', e.ID_funcionario,
    'nome_funcionario', CASE 
        WHEN fu.ID_utilizador IS NOT NULL 
        THEN TRIM(fu.primeiro_nome || ' ' || COALESCE(fu.segundo_nome, '') || ' ' || fu.ultimo_nome)
        ELSE NULL 
    END
)
FROM Emprestimo e
INNER JOIN Utilizador u ON u.ID_utilizador = e.ID_utilizador
LEFT JOIN Aluno a ON a.ID_utilizador = u.ID_utilizador
LEFT JOIN Professor p ON p.ID_utilizador = u.ID_utilizador
LEFT JOIN Funcionario f ON f.ID_utilizador = u.ID_utilizador
INNER JOIN Recurso r ON r.ID_recurso = e.ID_recurso
LEFT JOIN Livro l ON l.ID_recurso = r.ID_recurso
LEFT JOIN EBook eb ON eb.ID_recurso = r.ID_recurso
LEFT JOIN Periodico pr ON pr.ID_recurso = r.ID_recurso
LEFT JOIN Utilizador fu ON fu.ID_utilizador = e.ID_funcionario;


-- EXPORTAR RESERVA 

SELECT json_build_object(
    '_id', CAST(rs.ID_reserva AS int),
    'ID_utilizador', rs.ID_utilizador,
    'nome_utilizador', TRIM(u.primeiro_nome || ' ' || COALESCE(u.segundo_nome, '') || ' ' || u.ultimo_nome),
    'email_utilizador', u.email,
    'tipo_utilizador', CASE
        WHEN a.ID_utilizador IS NOT NULL THEN 'Aluno'
        WHEN p.ID_utilizador IS NOT NULL THEN 'Professor'
        WHEN f.ID_utilizador IS NOT NULL THEN 'Funcionario'
        ELSE 'Desconhecido'
    END,
    'ID_recurso', rs.ID_recurso,
    'titulo_recurso', r.titulo,
    'tipo_recurso', CASE 
        WHEN l.ID_recurso IS NOT NULL THEN 'Livro'
        WHEN eb.ID_recurso IS NOT NULL THEN 'EBook'
        WHEN pr.ID_recurso IS NOT NULL THEN 'Periodico'
        ELSE 'Livro'
    END,
    'estado_reserva', rs.estado_reserva,
    'data_reserva', rs.data_reserva,
    'data_notificacao', rs.data_notificacao,
    'data_limite_levantamento', rs.data_limite_levantamento,
    'data_levantamento', rs.data_levantamento,
    'ID_funcionario', rs.ID_funcionario,
    'nome_funcionario', CASE 
        WHEN fu.ID_utilizador IS NOT NULL 
        THEN TRIM(fu.primeiro_nome || ' ' || COALESCE(fu.segundo_nome, '') || ' ' || fu.ultimo_nome)
        ELSE NULL 
    END
)
FROM Reserva rs
INNER JOIN Utilizador u ON u.ID_utilizador = rs.ID_utilizador
LEFT JOIN Aluno a ON a.ID_utilizador = u.ID_utilizador
LEFT JOIN Professor p ON p.ID_utilizador = u.ID_utilizador
LEFT JOIN Funcionario f ON f.ID_utilizador = u.ID_utilizador
INNER JOIN Recurso r ON r.ID_recurso = rs.ID_recurso
LEFT JOIN Livro l ON l.ID_recurso = r.ID_recurso
LEFT JOIN EBook eb ON eb.ID_recurso = r.ID_recurso
LEFT JOIN Periodico pr ON pr.ID_recurso = r.ID_recurso
LEFT JOIN Utilizador fu ON fu.ID_utilizador = rs.ID_funcionario;


-- EXPORTAR UTILIZADOR


SELECT json_build_object(
    '_id', CAST(u.ID_utilizador AS int),
    'nome', u.primeiro_nome || COALESCE(' ' || u.segundo_nome, '') || ' ' || u.ultimo_nome,
    'email', u.email,
    'numero_telemovel', u.numero_telemovel,
    'morada', COALESCE(u.nome_rua || ' ' || u.numero_casa || ', ' || u.cidade, NULL),
    'codigo_postal', u.codigo_postal,
    'data_registo', u.data_registo,
    'data_nascimento', u.data_nascimento,
    'idade', u.idade,
    'tipo_utilizador', CASE
        WHEN a.ID_utilizador IS NOT NULL THEN 'Aluno'
        WHEN p.ID_utilizador IS NOT NULL THEN 'Professor'
        WHEN f.ID_utilizador IS NOT NULL THEN 'Funcionario'
        ELSE 'Desconhecido'
    END,
    'detalhes_professor', CASE
        WHEN p.ID_utilizador IS NOT NULL THEN json_build_object(
            'departamento', p.departamento,
            'especializacao', p.especializacao,
            'disciplinas_lecionadas', p.disciplinas_lecionadas
        )
        ELSE NULL
    END,
    'detalhes_aluno', CASE
        WHEN a.ID_utilizador IS NOT NULL THEN json_build_object(
            'numero_aluno', a.numero_aluno,
            'ano', a.ano,
            'curso', a.curso,
            'ano_ingresso', a.ano_ingresso
        )
        ELSE NULL
    END,
    'detalhes_funcionario', CASE
        WHEN f.ID_utilizador IS NOT NULL THEN json_build_object(
            'cargo', f.cargo,
            'data_contratacao', f.data_contratacao,
            'salario', f.salario,
            'horario_trabalho', f.horario_trabalho,
            'pode_emprestar', f.pode_emprestar
        )
        ELSE NULL
    END
)
FROM Utilizador u
LEFT JOIN Aluno a        ON a.ID_utilizador = u.ID_utilizador
LEFT JOIN Professor p    ON p.ID_utilizador = u.ID_utilizador
LEFT JOIN Funcionario f  ON f.ID_utilizador = u.ID_utilizador;

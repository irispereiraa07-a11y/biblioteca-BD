//Coleção Emprestimo

db.createCollection("Emprestimo", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      description: "Coleção que representa os empréstimos de recursos da biblioteca.",
      required: [
        "_id",
        "data_devolucao_efetiva",
        "data_devolucao_prevista",
        "data_emprestimo",
        "email_utilizador",
        "estado_emprestimo",
        "ID_funcionario",
        "ID_recurso",
        "ID_utilizador",
        "multa",
        "nome_funcionario",
        "nome_utilizador",
        "numero_renovacoes",
        "tipo_recurso",
        "tipo_utilizador",
        "titulo_recurso"
      ],
      properties: {
        _id: {
          bsonType: "int",
          description: "Identificador único do empréstimo."
        },
        data_devolucao_efetiva: {
          bsonType: ["string", "null"],
          description: "Data real da devolução do recurso; null enquanto o empréstimo estiver ativo."
        },
        data_devolucao_prevista: {
          bsonType: "string",
          description: "Data prevista para a devolução do recurso."
        },
        data_emprestimo: {
          bsonType: "string",
          description: "Data em que o empréstimo foi efetuado."
        },
        email_utilizador: {
          bsonType: "string",
          description: "Email do utilizador no momento do empréstimo."
        },
        estado_emprestimo: {
          bsonType: "string",
          description: "Estado atual do empréstimo."
        },
        ID_funcionario: {
          bsonType: "int",
          description: "Identificador do funcionário responsável pelo empréstimo."
        },
        ID_recurso: {
          bsonType: "int",
          description: "Identificador do recurso emprestado."
        },
        ID_utilizador: {
          bsonType: "int",
          description: "Identificador do utilizador que realizou o empréstimo."
        },
        multa: {
          description: "Informação sobre a multa associada ao empréstimo, caso exista.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o empréstimo não tem multa associada."
            },
            {
              bsonType: "object",
              description: "Dados da multa associada ao empréstimo.",
              properties: {
                data_aplicacao: {
                  bsonType: "string",
                  description: "Data em que a multa foi aplicada."
                },
                data_pagamento: {
                  bsonType: ["null", "string"],
                  description: "Data em que a multa foi paga; null se ainda não foi liquidada."
                },
                estado_multa: {
                  bsonType: "string",
                  enum: ["pago", "pendente"],
                  description: "Estado atual da multa."
                },
                ID_multa: {
                  bsonType: "int",
                  description: "Identificador único da multa."
                },
                valor: {
                  bsonType: "double",
                  minimum: 0,
                  description: "Valor monetário da multa."
                }
              },
              required: [
                "data_aplicacao",
                "data_pagamento",
                "estado_multa",
                "ID_multa",
                "valor"
              ]
            }
          ]
        },
        nome_funcionario: {
          bsonType: "string",
          description: "Nome do funcionário que registou o empréstimo."
        },
        nome_utilizador: {
          bsonType: "string",
          description: "Nome do utilizador no momento do empréstimo."
        },
        numero_renovacoes: {
          bsonType: "int",
          minimum: 0,
          maximum: 2,
          description: "Número de renovações efetuadas no empréstimo."
        },
        tipo_recurso: {
          bsonType: "string",
          description: "Tipo do recurso emprestado."
        },
        tipo_utilizador: {
          bsonType: "string",
          description: "Tipo de utilizador que realizou o empréstimo."
        },
        titulo_recurso: {
          bsonType: "string",
          description: "Título do recurso no momento do empréstimo."
        }
      }
    }
  }
});






//Coleção Recurso

db.createCollection("Recurso", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      description: "Coleção que representa os recursos disponíveis na biblioteca.",
      required: [
        "_id",
        "ano_publicacao",
        "autores",
        "categoria",
        "detalhes_ebook",
        "detalhes_livro",
        "detalhes_periodico",
        "disponibilidade",
        "editora",
        "estado",
        "idioma",
        "tipo_recurso",
        "titulo"
      ],
      properties: {
        _id: {
          bsonType: "int",
          description: "Identificador único do recurso."
        },
        ano_publicacao: {
          bsonType: "int",
          description: "Ano de publicação do recurso."
        },
        autores: {
          bsonType: "string",
          description: "Autor ou autores do recurso."
        },
        categoria: {
          bsonType: "string",
          description: "Categoria ou área temática do recurso."
        },
        detalhes_ebook: {
          description: "Informações específicas quando o recurso é um ebook.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o recurso não é um ebook."
            },
            {
              bsonType: "object",
              description: "Dados específicos do ebook.",
              properties: {
                formato: {
                  bsonType: "string",
                  description: "Formato do ficheiro do ebook."
                },
                link_acesso: {
                  bsonType: "string",
                  description: "Link para acesso ao ebook."
                },
                tamanho_ficheiro: {
                  bsonType: "string",
                  description: "Tamanho do ficheiro do ebook."
                }
              },
              required: ["formato", "link_acesso", "tamanho_ficheiro"]
            }
          ]
        },
        detalhes_livro: {
          description: "Informações específicas quando o recurso é um livro.",
          anyOf: [
            {
              bsonType: "object",
              description: "Dados específicos do livro.",
              properties: {
                edicao: {
                  bsonType: "int",
                  minimum: 1,
                  description: "Número da edição do livro."
                },
                ISBN: {
                  bsonType: "string",
                  description: "Identificador ISBN do livro."
                },
                localizacao: {
                  bsonType: "string",
                  description: "Localização física do livro na biblioteca."
                },
                volume: {
                  bsonType: "int",
                  description: "Volume do livro."
                }
              },
              required: ["edicao", "ISBN", "localizacao", "volume"]
            },
            {
              bsonType: "null",
              description: "Indica que o recurso não é um livro."
            }
          ]
        },
        detalhes_periodico: {
          description: "Informações específicas quando o recurso é um periódico.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o recurso não é um periódico."
            },
            {
              bsonType: "object",
              description: "Dados específicos do periódico.",
              properties: {
                frequencia_publicacao: {
                  bsonType: "string",
                  description: "Frequência de publicação do periódico."
                },
                ISSN: {
                  bsonType: "string",
                  description: "Identificador ISSN do periódico."
                },
                numero_edicao: {
                  bsonType: "int",
                  minimum: 1,
                  description: "Número da edição do periódico."
                }
              },
              required: ["frequencia_publicacao", "ISSN", "numero_edicao"]
            }
          ]
        },
        disponibilidade: {
          bsonType: "string",
          enum: ["disponível", "emprestado", "indisponível"],
          description: "Indica se o recurso está disponível para empréstimo."
        },
        editora: {
          bsonType: "string",
          description: "Editora responsável pela publicação do recurso."
        },
        estado: {
          bsonType: "string",
          enum: ["Bom", "Danificado"],
          description: "Estado físico ou lógico do recurso."
        },
        idioma: {
          bsonType: "string",
          description: "Idioma em que o recurso está disponível."
        },
        tipo_recurso: {
          bsonType: "string",
          enum: ["Livro", "EBook", "Periodico"],
          description: "Tipo de recurso (livro, ebook ou periódico)."
        },
        titulo: {
          bsonType: "string",
          description: "Título do recurso."
        }
      }
    }
  }
});








//Coleção Reserva

db.createCollection("Reserva", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      description: "Coleção que representa as reservas de recursos efetuadas pelos utilizadores da biblioteca.",
      required: [
        "_id",
        "data_levantamento",
        "data_limite_levantamento",
        "data_notificacao",
        "data_reserva",
        "email_utilizador",
        "estado_reserva",
        "ID_funcionario",
        "ID_recurso",
        "ID_utilizador",
        "nome_funcionario",
        "nome_utilizador",
        "tipo_recurso",
        "tipo_utilizador",
        "titulo_recurso"
      ],
      properties: {
        _id: {
          bsonType: "int",
          description: "Identificador único da reserva."
        },
        data_levantamento: {
          bsonType: ["string", "null"],
          description: "Data em que o recurso foi levantado pelo utilizador; null se ainda não foi levantado."
        },
        data_limite_levantamento: {
          bsonType: ["string", "null"],
          description: "Data limite para o levantamento do recurso; null enquanto não estiver definida."
        },
        data_notificacao: {
          bsonType: ["string", "null"],
          description: "Data em que o utilizador foi notificado da disponibilidade do recurso."
        },
        data_reserva: {
          bsonType: "string",
          description: "Data em que a reserva foi efetuada."
        },
        email_utilizador: {
          bsonType: "string",
          description: "Email do utilizador no momento da reserva."
        },
        estado_reserva: {
          bsonType: "string",
          description: "Estado atual da reserva."
        },
        ID_funcionario: {
          bsonType: "int",
          description: "Identificador do funcionário associado à reserva."
        },
        ID_recurso: {
          bsonType: "int",
          description: "Identificador do recurso reservado."
        },
        ID_utilizador: {
          bsonType: "int",
          description: "Identificador do utilizador que realizou a reserva."
        },
        nome_funcionario: {
          bsonType: "string",
          description: "Nome do funcionário associado à reserva."
        },
        nome_utilizador: {
          bsonType: "string",
          description: "Nome do utilizador no momento da reserva."
        },
        tipo_recurso: {
          bsonType: "string",
          description: "Tipo do recurso reservado."
        },
        tipo_utilizador: {
          bsonType: "string",
          description: "Tipo de utilizador que efetuou a reserva."
        },
        titulo_recurso: {
          bsonType: "string",
          description: "Título do recurso reservado."
        }
      }
    }
  }
});







//Coleção Utilizador

db.createCollection("Utilizador", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      description: "Coleção que representa os utilizadores do sistema da biblioteca.",
      required: [
        "_id",
        "codigo_postal",
        "data_nascimento",
        "data_registo",
        "detalhes_aluno",
        "detalhes_funcionario",
        "detalhes_professor",
        "email",
        "idade",
        "morada",
        "nome",
        "numero_telemovel",
        "tipo_utilizador"
      ],
      properties: {
        _id: {
          bsonType: "int",
          description: "Identificador único do utilizador."
        },
        codigo_postal: {
          bsonType: "string",
          description: "Código postal da morada do utilizador."
        },
        data_nascimento: {
          bsonType: "string",
          description: "Data de nascimento do utilizador."
        },
        data_registo: {
          bsonType: "string",
          description: "Data em que o utilizador foi registado no sistema."
        },
        detalhes_aluno: {
          description: "Informações específicas quando o utilizador é um aluno.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o utilizador não é aluno."
            },
            {
              bsonType: "object",
              description: "Dados académicos do aluno.",
              properties: {
                ano: {
                  bsonType: "int",
                  description: "Ano letivo atual do aluno."
                },
                ano_ingresso: {
                  bsonType: "int",
                  description: "Ano de ingresso do aluno na instituição."
                },
                curso: {
                  bsonType: "string",
                  description: "Curso frequentado pelo aluno."
                },
                numero_aluno: {
                  bsonType: "string",
                  description: "Número de identificação do aluno."
                }
              },
              required: ["ano", "ano_ingresso", "curso", "numero_aluno"]
            }
          ]
        },
        detalhes_funcionario: {
          description: "Informações específicas quando o utilizador é um funcionário.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o utilizador não é funcionário."
            },
            {
              bsonType: "object",
              description: "Dados profissionais do funcionário.",
              properties: {
                cargo: {
                  bsonType: "string",
                  description: "Cargo ocupado pelo funcionário."
                },
                data_contratacao: {
                  bsonType: "string",
                  description: "Data de contratação do funcionário."
                },
                horario_trabalho: {
                  bsonType: "string",
                  description: "Horário de trabalho do funcionário."
                },
                pode_emprestar: {
                  bsonType: "bool",
                  description: "Indica se o funcionário tem permissão para realizar empréstimos."
                },
                salario: {
                  bsonType: "double",
                  description: "Salário do funcionário.",
                  minimum: 0.00
                }
              },
              required: ["cargo", "data_contratacao", "horario_trabalho", "pode_emprestar", "salario"]
            }
          ]
        },
        detalhes_professor: {
          description: "Informações específicas quando o utilizador é um professor.",
          anyOf: [
            {
              bsonType: "null",
              description: "Indica que o utilizador não é professor."
            },
            {
              bsonType: "object",
              description: "Dados académicos do professor.",
              properties: {
                departamento: {
                  bsonType: "string",
                  description: "Departamento ao qual o professor pertence."
                },
                disciplinas_lecionadas: {
                  bsonType: "string",
                  description: "Disciplinas lecionadas pelo professor."
                },
                especializacao: {
                  bsonType: "string",
                  description: "Área de especialização do professor."
                }
              },
              required: ["departamento", "disciplinas_lecionadas", "especializacao"]
            }
          ]
        },
        email: {
          bsonType: "string",
          description: "Email do utilizador."
        },
        idade: {
          bsonType: "int",
          description: "Idade do utilizador."
        },
        morada: {
          bsonType: "string",
          description: "Morada completa do utilizador."
        },
        nome: {
          bsonType: "string",
          description: "Nome completo do utilizador."
        },
        numero_telemovel: {
          bsonType: "string",
          description: "Número de telemóvel do utilizador."
        },
        tipo_utilizador: {
          bsonType: "string",
          description: "Tipo de utilizador (aluno, professor ou funcionário).",
          enum: ["Aluno", "Professor", "Funcionario"]
        }
      }
    }
  }
});



// ÍNDICES 


// 1. Índice em Recurso por disponibilidade e título
// Query 1 filtra recursos disponíveis e ordena por título.
// O índice permite filtrar e ordenar diretamente, evitando varredura completa da coleção (COLLSCAN), acelerando a execução.
db.Recurso.createIndex(
  { disponibilidade: 1, titulo: 1 },
  { name: "idx_disponibilidade_titulo" }
)

// 2. Índice para recursos em bom estado ordenados por título
// Queries que filtram recursos por estado e ordenam por título.
// Índice acelera filtro e ordenação combinados, útil para listas de recursos disponíveis.
db.Recurso.createIndex(
  { estado: 1, titulo: 1 },
  { name: "idx_estado_titulo" }
)


// 3. Índice multikey para autores
// Query 18 analisa empréstimos por autor.
// Índice multikey permite buscar e agrupar rapidamente em arrays de autores.
db.Recurso.createIndex(
  { autores: 1 },
  { name: "idx_autores" }
)


// 4. Índice para categoria de recursos
// Queries 17 e 18 agrupam por categoria.
// Índice acelera $group, $match e ordenação por categoria.
db.Recurso.createIndex(
  { categoria: 1 },
  { name: "idx_categoria" }
)


// 5. Índice para idioma
// Query 11 analisa empréstimos por idioma do recurso.
// Índice acelera lookup e agrupamento por idioma.
db.Recurso.createIndex(
  { idioma: 1 },
  { name: "idx_idioma" }
)


// 6. Índice em Emprestimo por título do recurso
// Queries que agrupam ou contam empréstimos por título de recurso (ex: Query 2).
// Melhora performance de $group e consultas que filtram por titulo_recurso.
db.Emprestimo.createIndex(
  { titulo_recurso: 1 },
  { name: "idx_titulo_recurso_emprestimo" }
)


// 7. Índice composto para multas pendentes
// Query 4 filtra multas pendentes e ordena por data de aplicação.
// Índice permite filtrar e ordenar diretamente em campos aninhados, evitando scan completo e sort em memória.
db.Emprestimo.createIndex(
  { "multa.estado_multa": 1, "multa.data_aplicacao": -1 },
  { name: "idx_multa_estado_data" }
)


// 8. Índice para empréstimos em curso ordenados por data
// Query 6 vai busca empréstimos 'em curso' e ordena por data de empréstimo descendente.
// Permite ao MongoDB usar o índice para filtrar e ordenar sem sort em memória.
db.Emprestimo.createIndex(
  { estado_emprestimo: 1, data_emprestimo: -1 },
  { name: "idx_estado_data_emprestimo" }
)


// 9. Índice para tipo de utilizador e renovações
// Query 16 calcula total de empréstimos e percentagem de renovações por tipo.
// Índice composto acelera agrupamento e cálculos por tipo de utilizador.
db.Emprestimo.createIndex(
  { tipo_utilizador: 1, numero_renovacoes: 1 },
  { name: "idx_tipo_utilizador_renovacoes" }
)



// 10. Índice composto para estado de empréstimo
// Queries que filtram empréstimos por estado e verificam renovações.
// Índice acelera filtros condicionais e cálculos de percentagem de renovação.
db.Emprestimo.createIndex(
  { estado_emprestimo: 1, numero_renovacoes: 1 },
  { name: "idx_estado_renovacoes" }
)


// 11. Índice para análise temporal
// Query 12 analisa empréstimos por data.
// Índice em data_emprestimo acelera filtros, ordenações e agregações temporais.
db.Emprestimo.createIndex(
  { data_emprestimo: 1 },
  { name: "idx_data_emprestimo" }
)


// 12. Índice para devoluções efetivas
// Queries que verificam devolução antecipada, no dia ou atrasada (Query 13).
// Índice em data_devolucao_efetiva e data_devolucao_prevista acelera filtro e comparação.
db.Emprestimo.createIndex(
  { data_devolucao_efetiva: 1, data_devolucao_prevista: 1 },
  { name: "idx_devolucoes" }
)




// 13. Índice composto para reservas ativas
// Query 8 filtra reservas ativas por recurso.
// Índice composto em estado_reserva e ID_recurso acelera filtro e possíveis joins (lookups) com Emprestimo.
db.Reserva.createIndex(
  { estado_reserva: 1, ID_recurso: 1 },
  { name: "idx_reserva_estado_recurso" }
)


// 14. Índices para agregações por utilizador
// Queries que agrupam empréstimos ou reservas por utilizador (ex: Queries 7, 9, 10).
// Índices em ID_utilizador aceleram $group e $lookup.
db.Emprestimo.createIndex(
  { ID_utilizador: 1 },
  { name: "idx_id_utilizador_emprestimo" }
)
db.Reserva.createIndex(
  { ID_utilizador: 1 },
  { name: "idx_id_utilizador_reserva" }
)


// 15. Índices para lookups de recursos
// Queries que fazem lookup entre Emprestimo/Reserva e Recurso (ex: Queries 8, 15, 16).
// Índices em ID_recurso aceleram o join interno do $lookup.
db.Emprestimo.createIndex(
  { ID_recurso: 1 },
  { name: "idx_id_recurso_emprestimo" }
)
db.Reserva.createIndex(
  { ID_recurso: 1 },
  { name: "idx_id_recurso_reserva" }
)




// 16. Índice para funcionários
// Query 14 analisa salários por cargo.
// Índice composto permite filtrar, agrupar e ordenar rapidamente por cargo e salário.
db.Utilizador.createIndex(
  { "detalhes_funcionario.cargo": 1, "detalhes_funcionario.salario": 1 },
  { name: "idx_funcionario_cargo_salario" }
)


// 17. Índice para análise por idade
// Query 15 agrupa utilizadores por faixa etária.
// Índice em idade acelera filtragem e agrupamento.
db.Utilizador.createIndex(
  { idade: 1 },
  { name: "idx_idade" }
)





// 18. Índice para título de recurso em reservas
// Query 9 e lookups para reservas.
// Índice acelera filtro e ordenação por título de recurso.
db.Reserva.createIndex(
  { titulo_recurso: 1 },
  { name: "idx_titulo_recurso_reserva" }
)


// ÍNDICES DE UNIQUENESS PARA CAMPOS QUE ERAM UNIQUE NAS TABELAS SQL

// 19. email (UNIQUE)
db.Utilizador.createIndex(
    { email: 1 }, 
    { unique: true, name: "idx_unique_email" }
);

// 20. numero_telemovel (UNIQUE)
db.Utilizador.createIndex(
    { numero_telemovel: 1 }, 
    { unique: true, name: "idx_unique_telemovel" }
);

// 21. numero_aluno (UNIQUE, apenas para o subtipo Aluno)
// Usa sparse: true para permitir que documentos de Professor/Funcionário não tenham este campo.
db.Utilizador.createIndex(
    { numero_aluno: 1 }, 
    { unique: true, sparse: true, name: "idx_unique_numero_aluno" }
);

// 22. ISBN (UNIQUE, apenas para Livro)
db.Recurso.createIndex(
    { ISBN: 1 }, 
    { unique: true, sparse: true, name: "idx_unique_isbn" }
);

// 23. ISSN (UNIQUE, apenas para Periódico)
db.Recurso.createIndex(
    { ISSN: 1 }, 
    { unique: true, sparse: true, name: "idx_unique_issn" }
);


// Não havia campos UNIQUE nas tabelas Emprestimo e Reserva.
// Se as IDs não são únicas, estas coleções não precisam de comandos adicionais.
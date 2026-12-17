{
    const banco = db.getSiblingDB("banco_habitos_nosql");
    const nomeColecao = "logs_uso_brutos";
    const inteiroPositivo = { bsonType: "int", minimum: 1 };

    const regras = {
        validator: {
            $and: [
                {
                    $jsonSchema: {
                        bsonType: "object",
                        required: [
                            "_id", "id_usuario", "id_app", "inicio", "fim",
                            "duracao_segundos", "origem", "metadados"
                        ],
                        additionalProperties: false,
                        properties: {
                            _id: { bsonType: "string", minLength: 1, maxLength: 128 },
                            id_usuario: inteiroPositivo,
                            id_app: inteiroPositivo,
                            inicio: { bsonType: "date" },
                            fim: { bsonType: "date" },
                            duracao_segundos: inteiroPositivo,
                            origem: { enum: ["android", "ios", "web"] },
                            metadados: { bsonType: "object" }
                        }
                    }
                },
                {
                    $expr: {
                        $cond: [
                            {
                                $and: [
                                    { $eq: [{ $type: "$inicio" }, "date"] },
                                    { $eq: [{ $type: "$fim" }, "date"] }
                                ]
                            },
                            {
                                $eq: [
                                    "$duracao_segundos",
                                    { $divide: [{ $subtract: ["$fim", "$inicio"] }, 1000] }
                                ]
                            },
                            false
                        ]
                    }
                }
            ]
        },
        validationLevel: "strict",
        validationAction: "error"
    };

    if (banco.getCollectionInfos({ name: nomeColecao }).length === 0) {
        banco.createCollection(nomeColecao, regras);
    } else {
        const resultado = banco.runCommand({ collMod: nomeColecao, ...regras });
        if (resultado.ok !== 1) throw new Error("Falha ao atualizar a validação da coleção.");
    }

    const indice = banco.getCollection(nomeColecao).createIndex(
        { id_usuario: 1, inicio: -1 },
        { name: "usuario_inicio" }
    );

    print("MongoDB " + banco.version());
    print("Coleção configurada: " + banco.getName() + "." + nomeColecao);
    print("Validação: strict / error. Índice: " + indice);
}

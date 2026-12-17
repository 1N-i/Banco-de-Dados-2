{
    const verificar = require("assert").strict;
    const logs = db.getSiblingDB("banco_habitos_nosql").getCollection("logs_uso_brutos");
    const id = "demo-crud-" + new ObjectId().toHexString();

    print("CREATE — registrar uma sessão de Instagram");
    const criado = logs.insertOne({
        _id: id,
        id_usuario: 1,
        id_app: 1,
        inicio: ISODate("2026-09-01T14:00:00Z"),
        fim: ISODate("2026-09-01T14:10:00Z"),
        duracao_segundos: 600,
        origem: "android",
        metadados: { versao_app: "1.0.0", coleta: "manual" }
    });
    verificar.equal(criado.insertedId, id);
    printjson(criado);

    print("READ — buscar pelo ID e listar as sessões do usuário/app no período");
    const sessao = logs.findOne({ _id: id });
    verificar.equal(sessao.duracao_segundos, 600);
    printjson(sessao);

    const historico = logs.find(
        {
            id_usuario: 1,
            id_app: 1,
            inicio: {
                $gte: ISODate("2026-09-01T00:00:00Z"),
                $lt: ISODate("2026-09-02T00:00:00Z")
            }
        },
        { inicio: 1, duracao_segundos: 1, origem: 1 }
    ).sort({ inicio: -1 }).toArray();
    verificar.ok(historico.some(evento => evento._id === id));
    printjson(historico);

    print("UPDATE — corrigir o fim da sessão e recalcular a duração");
    const corrigido = logs.updateOne(
        { _id: id },
        {
            $set: {
                fim: ISODate("2026-09-01T14:12:00Z"),
                duracao_segundos: 720,
                "metadados.coleta": "manual_revisada"
            }
        }
    );
    verificar.equal(corrigido.modifiedCount, 1);
    const aposCorrecao = logs.findOne({ _id: id });
    verificar.equal(aposCorrecao.duracao_segundos, 720);
    printjson(corrigido);
    printjson(aposCorrecao);

    print("DELETE — excluir apenas a sessão demonstrativa");
    const removido = logs.deleteOne({ _id: id });
    verificar.equal(removido.deletedCount, 1);
    printjson(removido);
    const aposExclusao = logs.findOne({ _id: id });
    verificar.equal(aposExclusao, null);
    printjson(aposExclusao);
    print("CRUD verificado.");
}

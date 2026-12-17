{
    const banco = db.getSiblingDB("banco_habitos_nosql");
    const [colecao] = banco.getCollectionInfos({ name: "logs_uso_brutos" });
    if (colecao?.options?.validationAction !== "error" ||
        colecao.options.validationLevel !== "strict" || !colecao.options.validator) {
        throw new Error("Execute 01_configurar.js antes de ingerir os logs.");
    }

    const logs = banco.getCollection(colecao.name);
    const caminho = typeof process.env.APD4_JSON === "undefined"
        ? "scripts/apd4_nosql/logs_exemplo.json"
        : process.env.APD4_JSON;
    const lote = JSON.parse(require("fs").readFileSync(caminho, "utf8"));
    const totais = { lidos: 0, inseridos: 0, duplicados: 0, rejeitados: 0 };

    if (!Array.isArray(lote)) {
        throw new Error("O arquivo de entrada deve conter uma lista JSON de eventos.");
    }

    // Converte o formato UTC usado no JSON e deixa datas inválidas para o validador rejeitar.
    function converterData(valor) {
        if (typeof valor !== "string" || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{3})?Z$/.test(valor)) {
            return null;
        }

        const data = new Date(valor);
        const formatoCompleto = valor.includes(".") ? valor : valor.replace("Z", ".000Z");
        return !Number.isNaN(data.getTime()) && data.toISOString() === formatoCompleto
            ? data
            : null;
    }

    for (const evento of lote) {
        totais.lidos++;

        // O aplicativo fornece um ID estável para identificar reenvios.
        if (evento === null || typeof evento !== "object" || Array.isArray(evento) ||
            typeof evento._id !== "string" || evento._id.length === 0 || evento._id.length > 128) {
            totais.rejeitados++;
            print(`REJEITADO item ${totais.lidos}: informe um objeto com _id de 1 a 128 caracteres.`);
            continue;
        }

        const documento = { ...evento, inicio: converterData(evento.inicio), fim: converterData(evento.fim) };

        try {
            logs.insertOne(documento);
            totais.inseridos++;
            print(`INSERIDO ${documento._id}`);
        } catch (erro) {
            switch (erro.code) {
                case 11000:
                    totais.duplicados++;
                    print(`DUPLICADO ${documento._id} (código ${erro.code}). Evento existente preservado.`);
                    break;
                case 121:
                    totais.rejeitados++;
                    print(`REJEITADO ${documento._id} (código ${erro.code}). Falha na validação.`);
                    if (erro.errInfo?.details) printjson(erro.errInfo.details);
                    break;
                default:
                    throw erro;
            }
        }
    }

    printjson(totais);
}

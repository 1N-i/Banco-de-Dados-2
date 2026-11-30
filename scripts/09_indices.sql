-- APD5 | Indices estrategicos PostgreSQL
-- Rodar apos scripts/01_schema.sql e scripts/02_seeds.sql.
-- Os indices de PK/UNIQUE ja existem, nao sao recriados.
-- Nao executar no meio de uma transacao aberta se for adaptar para CONCURRENTLY.
BEGIN;

-- Consulta Simples 1: filtro por periodo e ordenacao cronologica.
CREATE INDEX IF NOT EXISTS idx_apd5_usuario_data_cadastro
    ON Usuario (data_cadastro);

-- Consulta Simples 2: busca por meta minima e ordenacao decrescente.
CREATE INDEX IF NOT EXISTS idx_apd5_habito_meta_diaria
    ON HabitoDesejado (meta_diaria_minutos DESC);

-- Consulta Simples 3: categoria com ordenacao por nome do aplicativo.
CREATE INDEX IF NOT EXISTS idx_apd5_app_categoria_nome
    ON AppMonitorado (categoria, nome_app);

-- Consulta Simples 4: apenas registros acima do limiar consultado (> 120).
CREATE INDEX IF NOT EXISTS idx_apd5_registro_tempo_alto
    ON RegistroUso (tempo_uso_minutos DESC)
    WHERE tempo_uso_minutos > 120;

-- JOINs e consultas por usuario e data (historicos de uso).
CREATE INDEX IF NOT EXISTS idx_apd5_registro_usuario_data
    ON RegistroUso (id_usuario, data_registro);

-- JOIN entre AppMonitorado e RegistroUso, incluindo filtro por app.
CREATE INDEX IF NOT EXISTS idx_apd5_registro_app
    ON RegistroUso (id_app);

-- JOIN Usuario -> HabitoDesejado.
CREATE INDEX IF NOT EXISTS idx_apd5_habito_usuario
    ON HabitoDesejado (id_usuario);

-- JOIN HabitoDesejado -> ProgressoHabito; EXISTS para concluido=true.
CREATE INDEX IF NOT EXISTS idx_apd5_progresso_habito_concluido
    ON ProgressoHabito (id_habito)
    WHERE concluido = TRUE;

-- JOIN geral HabitoDesejado -> ProgressoHabito (todos os status).
CREATE INDEX IF NOT EXISTS idx_apd5_progresso_habito_data
    ON ProgressoHabito (id_habito, data_registro);

COMMIT;
ANALYZE Usuario;
ANALYZE HabitoDesejado;
ANALYZE AppMonitorado;
ANALYZE RegistroUso;
ANALYZE ProgressoHabito;

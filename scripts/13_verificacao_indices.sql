-- Inspecao dos indices APD5 (sem alteracoes de dados)
SELECT tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = current_schema()
  AND indexname LIKE 'idx_apd5_%'
ORDER BY tablename, indexname;

-- Estatisticas de utilizacao; dependem do historico da instancia.
SELECT relname AS tabela, indexrelname AS indice, idx_scan,
       idx_tup_read, idx_tup_fetch
FROM pg_stat_user_indexes
WHERE schemaname = current_schema()
  AND indexrelname LIKE 'idx_apd5_%'
ORDER BY relname, indexrelname;

SELECT 'Usuario' AS tabela, COUNT(*) AS total FROM Usuario
UNION ALL SELECT 'HabitoDesejado', COUNT(*) FROM HabitoDesejado
UNION ALL SELECT 'AppMonitorado', COUNT(*) FROM AppMonitorado
UNION ALL SELECT 'RegistroUso', COUNT(*) FROM RegistroUso
UNION ALL SELECT 'ProgressoHabito', COUNT(*) FROM ProgressoHabito;

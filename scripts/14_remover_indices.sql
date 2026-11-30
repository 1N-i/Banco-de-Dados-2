-- Rollback opcional: NAO EXECUTE salvo se quiser remover os indices APD5.
DROP INDEX IF EXISTS idx_apd5_usuario_data_cadastro;
DROP INDEX IF EXISTS idx_apd5_habito_meta_diaria;
DROP INDEX IF EXISTS idx_apd5_app_categoria_nome;
DROP INDEX IF EXISTS idx_apd5_registro_tempo_alto;
DROP INDEX IF EXISTS idx_apd5_registro_usuario_data;
DROP INDEX IF EXISTS idx_apd5_registro_app;
DROP INDEX IF EXISTS idx_apd5_habito_usuario;
DROP INDEX IF EXISTS idx_apd5_progresso_habito_concluido;
DROP INDEX IF EXISTS idx_apd5_progresso_habito_data;

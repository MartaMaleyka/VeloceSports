-- Migration 035: índices adicionales para queries críticas de autenticación, búsqueda y autorización
--
-- Idempotente: cada índice se crea solo si no existe, para que la migración pueda
-- reintentarse tras una ejecución parcial (el runner la registra en _schema_migrations
-- únicamente cuando termina completa).
--
-- Notificaciones y preferencias de notificación no necesitan índices nuevos: sus
-- consultas ya están cubiertas por índices existentes.
-- - notifications: WHERE tenant_id = ? AND recipient_user_id = ? [AND read_at IS NULL]
--   ORDER BY created_at → idx_notifications_recipient_unread
--   (tenant_id, recipient_user_id, read_at, created_at)
-- - parent_notification_preferences: WHERE tenant_id = ? AND parent_user_id = ?
--   → uq_parent_notif_pref (tenant_id, parent_user_id)

SET NAMES utf8mb4;
SET @db := DATABASE();

-- Users: búsquedas por email y role
-- - SELECT * FROM users WHERE email = ?
-- - SELECT * FROM users WHERE tenant_id = ? AND role IN (...)
SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'users' AND INDEX_NAME = 'idx_users_email_status'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE users ADD KEY idx_users_email_status (email, status)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'users' AND INDEX_NAME = 'idx_users_tenant_role'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE users ADD KEY idx_users_tenant_role (tenant_id, role)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Player Viewers: queries de control parental y visualización
-- - SELECT * FROM player_viewers WHERE viewer_id = ? AND tenant_id = ?
SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'player_viewers' AND INDEX_NAME = 'idx_player_viewers_viewer_tenant'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE player_viewers ADD KEY idx_player_viewers_viewer_tenant (viewer_id, tenant_id)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Match Attendance: búsquedas por partido
-- - SELECT * FROM match_attendance WHERE match_id = ? AND tenant_id = ?
SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'match_attendance' AND INDEX_NAME = 'idx_match_attendance_match_tenant'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE match_attendance ADD KEY idx_match_attendance_match_tenant (match_id, tenant_id)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Game Actions: queries de captura de acciones
-- - SELECT * FROM game_actions WHERE tenant_id = ? AND match_id = ?
-- - SELECT * FROM game_actions WHERE player_id = ? AND match_id = ?
SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'game_actions' AND INDEX_NAME = 'idx_game_actions_match_tenant'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE game_actions ADD KEY idx_game_actions_match_tenant (match_id, tenant_id)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'game_actions' AND INDEX_NAME = 'idx_game_actions_player'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE game_actions ADD KEY idx_game_actions_player (player_id, match_id)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Action Catalog: búsquedas por código
-- - SELECT * FROM action_catalog WHERE tenant_id = ? AND code = ?
SET @exists := (
  SELECT COUNT(*) FROM information_schema.STATISTICS
  WHERE TABLE_SCHEMA = @db AND TABLE_NAME = 'action_catalog' AND INDEX_NAME = 'idx_action_catalog_code'
);
SET @sql := IF(@exists = 0, 'ALTER TABLE action_catalog ADD KEY idx_action_catalog_code (code, tenant_id)', 'SELECT 1');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

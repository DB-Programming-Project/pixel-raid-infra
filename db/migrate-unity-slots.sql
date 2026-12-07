-- Stop game-server writes before migrating an existing database.
DROP PROCEDURE IF EXISTS raid_migrate_unity_slots;
DELIMITER //
CREATE PROCEDURE raid_migrate_unity_slots()
BEGIN
  DECLARE current_slots VARCHAR(100);
  SELECT column_type INTO current_slots
    FROM information_schema.columns
    WHERE table_schema = DATABASE() AND table_name = 'player_skills' AND column_name = 'slot';

  IF current_slots = 'enum(''Q'',''W'',''E'',''R'')' THEN
    IF NOT EXISTS (
      SELECT 1 FROM information_schema.columns
      WHERE table_schema = DATABASE() AND table_name = 'player_skills' AND column_name = 'slot_unity'
    ) THEN
      ALTER TABLE player_skills ADD COLUMN slot_unity ENUM('Q','E','C','R') NULL DEFAULT NULL;
    END IF;

    UPDATE player_skills
      SET slot_unity = CASE slot WHEN 'W' THEN 'E' WHEN 'E' THEN 'C' ELSE slot END;

    ALTER TABLE player_skills
      DROP INDEX run_player_id_2,
      DROP COLUMN slot,
      CHANGE COLUMN slot_unity slot ENUM('Q','E','C','R') NULL DEFAULT NULL,
      ADD UNIQUE INDEX uq_player_skill_slot (run_player_id, slot);
  ELSEIF current_slots IS NULL OR current_slots <> 'enum(''Q'',''E'',''C'',''R'')' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unexpected player_skills.slot schema';
  END IF;
END//
DELIMITER ;
CALL raid_migrate_unity_slots();
DROP PROCEDURE raid_migrate_unity_slots;

START TRANSACTION;
UPDATE monster_families SET boss_name = '해골 군주' WHERE tier = 1;
UPDATE monsters SET name = CASE id
  WHEN 1 THEN '해골 검사'
  WHEN 2 THEN '해골 방패병'
  WHEN 3 THEN '해골 궁수'
  WHEN 4 THEN '해골 마법사'
  WHEN 5 THEN '해골 돌격병'
  WHEN 6 THEN '해골 폭탄병'
  WHEN 7 THEN '해골 사제'
  WHEN 8 THEN '해골 기사'
  WHEN 9 THEN '해골 암살자'
  WHEN 10 THEN '해골 군주'
END WHERE tier = 1 AND id BETWEEN 1 AND 10;
COMMIT;

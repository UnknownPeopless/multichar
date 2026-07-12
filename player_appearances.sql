-- Run this once in your database to create the missing table.
-- Covers both bl_appearance (model + skin) and illenium-appearance (appearance).

CREATE TABLE IF NOT EXISTS `player_appearances` (
  `citizenid`  varchar(50)  NOT NULL,
  `model`      varchar(50)  DEFAULT NULL,
  `skin`       longtext     DEFAULT NULL,
  `appearance` longtext     DEFAULT NULL,
  PRIMARY KEY (`citizenid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

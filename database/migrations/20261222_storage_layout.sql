-- Storage layout additions. Safe to run more than once.
SET @bp_money_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='backpack_bags' AND COLUMN_NAME='money'),
    'SELECT 1',
    'ALTER TABLE `backpack_bags` ADD COLUMN `money` INT NOT NULL DEFAULT 0');
PREPARE bp_money_stmt FROM @bp_money_ddl;
EXECUTE bp_money_stmt;
DEALLOCATE PREPARE bp_money_stmt;

SET @house_storage_x_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_x'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_x` FLOAT NOT NULL DEFAULT 0');
PREPARE house_storage_x_stmt FROM @house_storage_x_ddl;
EXECUTE house_storage_x_stmt;
DEALLOCATE PREPARE house_storage_x_stmt;

SET @house_storage_y_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_y'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_y` FLOAT NOT NULL DEFAULT 0');
PREPARE house_storage_y_stmt FROM @house_storage_y_ddl;
EXECUTE house_storage_y_stmt;
DEALLOCATE PREPARE house_storage_y_stmt;

SET @house_storage_z_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_z'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_z` FLOAT NOT NULL DEFAULT 0');
PREPARE house_storage_z_stmt FROM @house_storage_z_ddl;
EXECUTE house_storage_z_stmt;
DEALLOCATE PREPARE house_storage_z_stmt;

SET @house_storage_a_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_a'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_a` FLOAT NOT NULL DEFAULT 0');
PREPARE house_storage_a_stmt FROM @house_storage_a_ddl;
EXECUTE house_storage_a_stmt;
DEALLOCATE PREPARE house_storage_a_stmt;

SET @house_storage_int_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_int'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_int` INT NOT NULL DEFAULT 0');
PREPARE house_storage_int_stmt FROM @house_storage_int_ddl;
EXECUTE house_storage_int_stmt;
DEALLOCATE PREPARE house_storage_int_stmt;

SET @house_storage_vw_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='houses' AND COLUMN_NAME='storage_vw'),
    'SELECT 1', 'ALTER TABLE `houses` ADD COLUMN `storage_vw` INT NOT NULL DEFAULT 0');
PREPARE house_storage_vw_stmt FROM @house_storage_vw_ddl;
EXECUTE house_storage_vw_stmt;
DEALLOCATE PREPARE house_storage_vw_stmt;

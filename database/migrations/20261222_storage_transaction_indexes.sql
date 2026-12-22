-- Storage query indexes. Conditional DDL keeps this migration safe when
-- applied after importing the complete s9_vedusa.sql dump.

SET @carstorage_vehicle_index_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='carstorage'
          AND INDEX_NAME='idx_carstorage_vehicle'),
    'SELECT 1',
    'ALTER TABLE `carstorage` ADD KEY `idx_carstorage_vehicle` (`itemVehicle`)');
PREPARE carstorage_vehicle_index_stmt FROM @carstorage_vehicle_index_ddl;
EXECUTE carstorage_vehicle_index_stmt;
DEALLOCATE PREPARE carstorage_vehicle_index_stmt;

SET @inventory_owner_item_index_ddl = IF(
    EXISTS(SELECT 1 FROM information_schema.STATISTICS
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='inventory'
          AND INDEX_NAME='idx_inventory_owner_item'),
    'SELECT 1',
    'ALTER TABLE `inventory` ADD KEY `idx_inventory_owner_item` (`ID`, `invItem`)');
PREPARE inventory_owner_item_index_stmt FROM @inventory_owner_item_index_ddl;
EXECUTE inventory_owner_item_index_stmt;
DEALLOCATE PREPARE inventory_owner_item_index_stmt;

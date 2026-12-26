-- phpMyAdmin SQL Dump
-- version 5.2.1deb3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 26, 2026 at 06:39 AM
-- Server version: 10.11.14-MariaDB-0ubuntu0.24.04.1
-- PHP Version: 8.3.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `s9_vedusa`
--

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Bill_AutoPay` (IN `p_bill` INT UNSIGNED)   BEGIN
    DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Bill_Pay` (IN `p_receiver` INT UNSIGNED, IN `p_bill` INT UNSIGNED)   BEGIN
    DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `FactionBankTransfer` (IN `p_reg_id` INT UNSIGNED, IN `p_faction_id` TINYINT UNSIGNED, IN `p_amount` BIGINT UNSIGNED, IN `p_deposit` TINYINT UNSIGNED)   proc: BEGIN
    DECLARE v_money BIGINT DEFAULT NULL$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_AcceptInvoice` (IN `p_receiver` INT UNSIGNED, IN `p_invoice` BIGINT UNSIGNED)   BEGIN
 UPDATE faction_invoices SET status=1,accepted_at=NOW() WHERE id=p_invoice AND receiver_id=p_receiver AND status=0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_AutoPayInvoice` (IN `p_invoice` BIGINT UNSIGNED)   BEGIN
    DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_BankTransfer` (IN `p_faction` INT UNSIGNED, IN `p_player` INT UNSIGNED, IN `p_amount` BIGINT UNSIGNED, IN `p_direction` TINYINT UNSIGNED)   BEGIN
 DECLARE v_type VARCHAR(8) DEFAULT ''$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_ClaimVehicle` (IN `p_faction` INT UNSIGNED, IN `p_asset` BIGINT UNSIGNED, IN `p_garage` BIGINT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_repair` TINYINT UNSIGNED)   BEGIN
 DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_CraftConfigured` (IN `p_faction` INT UNSIGNED, IN `p_recipe_id` BIGINT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
    DECLARE v_count INT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_CraftDrug` (IN `p_faction` INT UNSIGNED, IN `p_recipe` VARCHAR(48), IN `p_actor` INT UNSIGNED)   BEGIN
 DECLARE v_exists INT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_CraftGun` (IN `p_faction` INT UNSIGNED, IN `p_recipe` VARCHAR(48), IN `p_actor` INT UNSIGNED)   BEGIN
 DECLARE v_exists INT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_CreateInvoice` (IN `p_sender` INT UNSIGNED, IN `p_receiver` INT UNSIGNED, IN `p_faction` INT UNSIGNED, IN `p_amount` BIGINT UNSIGNED, IN `p_service` VARCHAR(64))   BEGIN
    DECLARE v_slots INT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_CreditGovTreasury` (IN `p_amount` BIGINT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_source` VARCHAR(48))   BEGIN
 DECLARE v_faction INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_DepositComponent` (IN `p_faction` INT UNSIGNED, IN `p_player` INT UNSIGNED, IN `p_amount` INT UNSIGNED)   BEGIN
 DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_DepositStorageItem` (IN `p_faction` INT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_item_type` VARCHAR(32), IN `p_item_key` VARCHAR(48), IN `p_amount` INT UNSIGNED, IN `p_unit_weight` DECIMAL(12,3))   BEGIN
    DECLARE v_not_found TINYINT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_GovBuybackProperty` (IN `p_player` INT UNSIGNED, IN `p_type` TINYINT UNSIGNED, IN `p_asset` INT UNSIGNED, IN `p_business_name` VARCHAR(128))   BEGIN
 DECLARE v_missing TINYINT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_ImportMarijuana` (IN `p_faction` INT UNSIGNED, IN `p_grams` INT UNSIGNED, IN `p_total` BIGINT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
 DECLARE v_gov INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_PayInvoice` (IN `p_receiver` INT UNSIGNED, IN `p_invoice` BIGINT UNSIGNED)   BEGIN
 DECLARE v_faction INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_PayPublicService` (IN `p_player` INT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_service` VARCHAR(40))   BEGIN
 DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RefundPublicService` (IN `p_player` INT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_amount` BIGINT UNSIGNED, IN `p_service` VARCHAR(40))   BEGIN
 DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RepairVehicle` (IN `p_faction` INT UNSIGNED, IN `p_asset` BIGINT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
    DECLARE v_cost INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RestoCraft` (IN `p_faction` INT UNSIGNED, IN `p_actor` INT UNSIGNED, IN `p_recipe` VARCHAR(32))   BEGIN
 DECLARE v_missing TINYINT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RestoDeposit` (IN `p_faction` INT UNSIGNED, IN `p_player` INT UNSIGNED, IN `p_item` VARCHAR(48), IN `p_amount` INT UNSIGNED)   BEGIN
 DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RestoPurchase` (IN `p_faction` INT UNSIGNED, IN `p_player` INT UNSIGNED, IN `p_recipe` VARCHAR(32), IN `p_actor` INT UNSIGNED, IN `p_staff` TINYINT UNSIGNED)   BEGIN
 DECLARE v_missing TINYINT DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_RestoRefundPurchase` (IN `p_player` INT UNSIGNED, IN `p_faction` INT UNSIGNED, IN `p_recipe` VARCHAR(32), IN `p_amount` BIGINT UNSIGNED, IN `p_quantity` INT UNSIGNED)   BEGIN
 DECLARE v_gov INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_ReturnArmor` (IN `p_faction` INT UNSIGNED, IN `p_amount` INT UNSIGNED, IN `p_issued` INT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
    IF p_amount > 0 THEN
        INSERT INTO faction_storage (faction_id, item_type, item_key, quantity, unit_weight, updated_at)
        VALUES (p_faction, 'ARMOR', 'ARMOR', p_amount, 0, NOW())
        ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), updated_at = NOW()$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_ReturnMedicine` (IN `p_faction` INT UNSIGNED, IN `p_item` VARCHAR(48), IN `p_amount` INT UNSIGNED)   BEGIN
 INSERT INTO faction_storage(faction_id,item_type,item_key,quantity,unit_weight,updated_at)
  VALUES(p_faction,'MEDICINE',p_item,p_amount,5,NOW())
  ON DUPLICATE KEY UPDATE quantity=quantity+VALUES(quantity),updated_at=NOW()$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_ReturnStorageItem` (IN `p_faction` INT UNSIGNED, IN `p_type` VARCHAR(32), IN `p_item` VARCHAR(48), IN `p_amount` INT UNSIGNED, IN `p_weight` DECIMAL(12,3))   BEGIN
    IF p_amount > 0 AND p_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage (faction_id, item_type, item_key, quantity, unit_weight, updated_at)
        VALUES (p_faction, p_type, p_item, p_amount, p_weight, NOW())
        ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity),
            unit_weight = VALUES(unit_weight), updated_at = NOW()$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_SyncRankTiers` (IN `p_faction` INT UNSIGNED, IN `p_rank` SMALLINT UNSIGNED)   BEGIN
    INSERT IGNORE INTO faction_permission_tiers(faction_id,tier_name,sort_order)
    SELECT faction_id,CONCAT('Rank ',rank_level),rank_level
    FROM faction_ranks
    WHERE faction_id=p_faction AND (p_rank=0 OR rank_level=p_rank)$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_TakeArmor` (IN `p_faction` INT UNSIGNED, IN `p_amount` INT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
    START TRANSACTION$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_TakeMedicine` (IN `p_faction` INT UNSIGNED, IN `p_item` VARCHAR(48), IN `p_amount` INT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
 START TRANSACTION$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_TakeStorageItem` (IN `p_faction` INT UNSIGNED, IN `p_type` VARCHAR(32), IN `p_item` VARCHAR(48), IN `p_amount` INT UNSIGNED, IN `p_actor` INT UNSIGNED)   BEGIN
    START TRANSACTION$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Faction_TakeWeapon` (IN `p_faction` INT UNSIGNED, IN `p_weapon` VARCHAR(48), IN `p_actor` INT UNSIGNED)   BEGIN
    DECLARE v_ammo INT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Paycheck_Add` (IN `p_owner` INT UNSIGNED, IN `p_info` VARCHAR(64), IN `p_amount` BIGINT UNSIGNED)   BEGIN
    DECLARE v_net BIGINT UNSIGNED DEFAULT 0$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Paycheck_AddSalary` (IN `p_owner` INT UNSIGNED, IN `p_salary_id` BIGINT UNSIGNED)   BEGIN
    DECLARE v_found TINYINT DEFAULT 1$$

CREATE DEFINER=`u9_oAi0VWYk2I`@`%` PROCEDURE `Paycheck_Claim` (IN `p_owner` INT UNSIGNED, IN `p_paycheck` BIGINT UNSIGNED)   BEGIN
    DECLARE v_found TINYINT DEFAULT 1$$

--
-- Functions
--
CREATE DEFINER=`u9_oAi0VWYk2I`@`%` FUNCTION `Faction_HasPermission` (`p_faction` INT UNSIGNED, `p_rank` SMALLINT UNSIGNED, `p_permission` VARCHAR(48)) RETURNS TINYINT(4) READS SQL DATA BEGIN
    DECLARE v_tier BIGINT UNSIGNED DEFAULT NULL$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `911calls`
--

CREATE TABLE `911calls` (
  `ID` int(11) NOT NULL,
  `IssuerName` varchar(24) NOT NULL,
  `IssuerID` int(12) NOT NULL DEFAULT 0,
  `Reason` varchar(64) NOT NULL,
  `Type` int(3) NOT NULL DEFAULT 0,
  `Sector` int(3) NOT NULL DEFAULT 0,
  `Number` int(5) NOT NULL DEFAULT 0,
  `Time` int(12) NOT NULL DEFAULT 0,
  `Location` varchar(32) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `actors`
--

CREATE TABLE `actors` (
  `id` int(11) NOT NULL,
  `name` varchar(54) NOT NULL DEFAULT 'None',
  `skinid` int(11) NOT NULL DEFAULT 10,
  `bizid` tinyint(3) NOT NULL DEFAULT -1,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `vuln` int(11) NOT NULL DEFAULT 10,
  `interior` int(11) NOT NULL DEFAULT 10,
  `world` int(11) NOT NULL DEFAULT 10,
  `anim` int(11) NOT NULL DEFAULT 10
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `actors`
--

INSERT INTO `actors` (`id`, `name`, `skinid`, `bizid`, `posx`, `posy`, `posz`, `posa`, `vuln`, `interior`, `world`, `anim`) VALUES
(1, 'Business Cashier', 172, 1, 2.38, -30.7, 1003.54, 356.98, 1, 10, 1, 0),
(2, 'Business Cashier', 155, 2, 374.68, -117.06, 1001.49, 184.93, 1, 5, 2, 0),
(3, 'Business Cashier', 155, 3, 374.68, -117.06, 1001.49, 184.93, 1, 5, 3, 0),
(4, 'Business Cashier', 240, 4, 207.6, -98.7, 1005.25, 183.06, 1, 15, 4, 0),
(5, 'Business Cashier', 168, 5, 311.95, -167.95, 999.59, 358.81, 1, 6, 5, 0),
(6, 'Business Cashier', 172, 6, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 6, 0),
(7, 'Business Cashier', 205, 7, 376.53, -65.5, 1001.5, 180.41, 1, 10, 7, 0),
(8, 'Business Cashier', 172, 8, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 8, 0),
(9, 'Business Cashier', 172, 9, 2.38, -30.7, 1003.54, 356.98, 1, 10, 9, 0),
(10, 'Business Cashier', 240, 10, 204.45, -157.83, 1000.52, 177.71, 1, 14, 10, 0),
(11, 'Business Cashier', 172, 11, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 11, 0),
(12, 'Business Cashier', 172, 12, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 12, 0),
(13, 'Business Cashier', 205, 13, 376.53, -65.5, 1001.5, 180.41, 1, 10, 13, 0),
(14, 'Business Cashier', 240, 14, 207.6, -98.7, 1005.25, 183.06, 1, 15, 14, 0),
(15, 'Business Cashier', 172, 15, 2.38, -30.7, 1003.54, 356.98, 1, 10, 15, 0),
(16, 'Business Cashier', 155, 16, 374.68, -117.06, 1001.49, 184.93, 1, 5, 16, 0),
(17, 'Business Cashier', 205, 17, 376.53, -65.5, 1001.5, 180.41, 1, 10, 17, 0),
(18, 'Business Cashier', 168, 18, 311.95, -167.95, 999.59, 358.81, 1, 6, 18, 0),
(19, 'Business Cashier', 155, 19, 374.68, -117.06, 1001.49, 184.93, 1, 5, 19, 0),
(20, 'Business Cashier', 172, 20, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 20, 0),
(21, 'Business Cashier', 172, 21, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 21, 0),
(22, 'Business Cashier', 172, 22, 2.38, -30.7, 1003.54, 356.98, 1, 10, 22, 0),
(23, 'Business Cashier', 168, 23, 311.95, -167.95, 999.59, 358.81, 1, 6, 23, 0),
(24, 'Business Cashier', 172, 24, 2.38, -30.7, 1003.54, 356.98, 1, 10, 24, 0),
(25, 'Business Cashier', 205, 25, 376.53, -65.5, 1001.5, 180.41, 1, 10, 25, 0),
(26, 'Business Cashier', 80, 26, 756.55, 7.71, 1000.7, 219.86, 1, 5, 26, 0),
(27, 'Business Cashier', 172, 27, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 27, 0),
(28, 'Business Cashier', 240, 28, 204.45, -157.83, 1000.52, 177.71, 1, 14, 28, 0),
(29, 'Business Cashier', 172, 29, 2.38, -30.7, 1003.54, 356.98, 1, 10, 29, 0),
(30, 'Business Cashier', 155, 30, 374.68, -117.06, 1001.49, 184.93, 1, 5, 30, 0),
(31, 'Business Cashier', 155, 31, 374.68, -117.06, 1001.49, 184.93, 1, 5, 31, 0),
(32, 'Business Cashier', 172, 32, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 32, 0),
(33, 'Business Cashier', 168, 33, 311.95, -167.95, 999.59, 358.81, 1, 6, 33, 0),
(34, 'Business Cashier', 240, 35, 204.45, -157.83, 1000.52, 177.71, 1, 14, 35, 0),
(35, 'Business Cashier', 205, 36, 376.53, -65.5, 1001.5, 180.41, 1, 10, 36, 0),
(36, 'Business Cashier', 179, 37, 295.62, -40.6, 1001.51, 359.27, 1, 1, 37, 0),
(37, 'Business Cashier', 172, 38, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 38, 0),
(38, 'Business Cashier', 205, 39, 376.53, -65.5, 1001.5, 180.41, 1, 10, 39, 0),
(39, 'Business Cashier', 205, 40, 376.53, -65.5, 1001.5, 180.41, 1, 10, 40, 0),
(40, 'Mask_28273', 254, -1, 251.149, -54.8284, 1.57031, 176.888, 1, 0, 0, 6),
(41, 'Business Cashier', 155, 34, 374.68, -117.06, 1001.49, 184.93, 1, 5, 34, 0),
(42, 'Business Cashier', 172, 41, 2.38, -30.7, 1003.54, 356.98, 1, 10, 41, 0),
(43, 'Business Cashier', 155, 42, 374.68, -117.06, 1001.49, 184.93, 1, 5, 42, 0),
(44, 'Business Cashier', 240, 43, 207.6, -98.7, 1005.25, 183.06, 1, 15, 43, 0),
(45, 'Bebel', 150, -1, 207.708, -98.7052, 1005.26, 177.634, 1, 15, 2, 0),
(46, 'Bebel', 150, -1, 293.545, -84.2853, 1001.52, 91.3339, 1, 4, 5, 11),
(51, 'Male Actor', 264, -1, 1826.07, -1380.04, 14.4219, 14.9952, 1, 0, 0, 15),
(52, 'Male Actor', 203, -1, 1824.01, -1380.18, 14.4219, 7.32801, 1, 0, 0, 15),
(53, 'Male Actor', 180, -1, 1822.67, -1379.97, 14.4219, 348.549, 1, 0, 0, 15),
(54, 'Male Actor', 144, -1, 1820.89, -1380.16, 14.4219, 328.267, 1, 0, 0, 15),
(55, 'Male Actor', 127, -1, 817.466, -1340.3, 13.5269, 177.53, 1, 0, 0, 15),
(56, 'Male Actor', 123, -1, 818.984, -1340.18, 13.5243, 143.261, 1, 0, 0, 15),
(57, 'Male Actor', 121, -1, 810.337, -1348.28, 13.5391, 248.58, 1, 0, 0, 15),
(58, 'Male Actor', 101, -1, 810.309, -1349.55, 13.5392, 276.044, 1, 0, 0, 15),
(59, 'Business Cashier', 172, 44, 2.38, -30.7, 1003.54, 356.98, 1, 10, 44, 0),
(0, 'Business Cashier', 168, 0, 293.54, -83.38, 1001.51, 88.49, 1, 4, 0, 0),
(48, 'Nana', 150, -1, -23.4901, -57.3204, 1003.55, 347.597, 1, 6, 0, 5),
(47, 'None', 35, -1, 768.85, 10.382, 1000.71, 172.252, 1, 5, 4, 0),
(49, 'Join Job Otot Y', 71, -1, 905.101, 256.458, 1289.98, 265.467, 1, 0, 0, 0),
(50, 'Open Menu Pencet Y', 71, -1, 913.63, 256.45, 1289.98, 98.9777, 1, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `atms`
--

CREATE TABLE `atms` (
  `id` int(11) NOT NULL,
  `posx` float NOT NULL,
  `posy` float NOT NULL,
  `posz` float NOT NULL,
  `posrx` float NOT NULL,
  `posry` float NOT NULL,
  `posrz` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `stock` int(11) NOT NULL DEFAULT 50000,
  `status` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `atms`
--

INSERT INTO `atms` (`id`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`, `interior`, `world`, `stock`, `status`) VALUES
(0, 2106.82, -1790.72, 13.1708, 0, 0, 180, 0, 0, 1000000, 0),
(1, 1763.56, -1867.31, 13.2123, 0, 0, -179.6, 0, 0, 0, 1),
(2, 1547.47, -1679.54, 13.1591, 0, 0, 0, 0, 0, 1000000, 0),
(3, 1496.07, -1749.89, 15.0653, 0, 0, -179.7, 0, 0, 0, 1),
(4, 1172.55, -1328.56, 15.0082, 0, 0, -179.5, 0, 0, 481935, 0),
(5, -79.2775, -1171.91, 1.73866, 0, 0, -113.1, 0, 0, 0, 1),
(6, -77.2093, -1558.16, 2.26302, 0, 0, 44.1, 0, 0, 999650, 0),
(7, 564.138, -1293.99, 16.8482, 0, 0, -179.9, 0, 0, 1000000, 0),
(8, 1033.21, -1339.5, 13.3465, 0, 0, -179.9, 0, 0, 1000000, 0),
(9, 378.571, -2058.65, 7.48593, 0, 0, 90.1, 0, 0, 0, 1),
(10, 1229.04, -1741.09, 13.2059, 0, 0, -90, 0, 0, 1000000, 0),
(11, 1001.03, -923.832, 41.8997, 0, 0, -82.0001, 0, 0, 0, 1),
(12, 1833.16, -1845.93, 13.2181, 0, 0, -89.5, 0, 0, 1000000, 0),
(13, -222.088, -2266.05, 28.91, 0, 0, -56.7, 0, 0, 0, 1),
(14, 1928.59, -1779.03, 13.2269, 0, 0, 90.2, 0, 0, 1000000, 0),
(15, 325.462, -1514.86, 35.6591, 0, 0, 51.3, 0, 0, 1000000, 0),
(17, 327.305, 923.695, 20.0163, 0, 0, 121.5, 0, 0, 0, 1),
(18, 822.952, 859.601, 11.6781, 0, 0, 21.9, 0, 0, 0, 1),
(21, 827.082, -1347.18, 13.1437, 0, 0, -89.9, 0, 0, 998500, 0),
(22, 1808.33, -1371.55, 14.6881, 0, 0, 90.1, 0, 0, 999500, 0);

-- --------------------------------------------------------

--
-- Table structure for table `backpack_bags`
--

CREATE TABLE `backpack_bags` (
  `id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `state` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=carried, 1=dropped, 2=empty drop removed',
  `created_at` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `backpack_bags`
--

INSERT INTO `backpack_bags` (`id`, `owner_id`, `state`, `created_at`, `money`) VALUES
(161, 1, 0, 1797928498, 0);

-- --------------------------------------------------------

--
-- Table structure for table `backpack_inventory_legacy_backup`
--

CREATE TABLE `backpack_inventory_legacy_backup` (
  `inv_id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL DEFAULT 0,
  `legacy_name` varchar(32) NOT NULL,
  `legacy_quantity` int(11) NOT NULL DEFAULT 0,
  `captured_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `backpack_storage_items`
--

CREATE TABLE `backpack_storage_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `backpack_id` int(11) NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `backpack_weapons`
--

CREATE TABLE `backpack_weapons` (
  `id` int(10) UNSIGNED NOT NULL,
  `backpack_id` int(11) NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL COMMENT '0=melee, 1-2=firearms',
  `weapon_id` smallint(5) UNSIGNED NOT NULL,
  `ammo` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `backpack_weapons`
--

INSERT INTO `backpack_weapons` (`id`, `backpack_id`, `slot_id`, `weapon_id`, `ammo`) VALUES
(1, 161, 0, 6, 250);

-- --------------------------------------------------------

--
-- Table structure for table `banneds`
--

CREATE TABLE `banneds` (
  `id` int(11) UNSIGNED NOT NULL,
  `name` varchar(24) DEFAULT 'None',
  `ip` varchar(24) DEFAULT 'None',
  `longip` int(11) DEFAULT 0,
  `ban_expire` bigint(16) DEFAULT 0,
  `ban_date` bigint(16) DEFAULT 0,
  `last_activity_timestamp` bigint(16) DEFAULT 0,
  `admin` varchar(40) DEFAULT 'Server',
  `reason` varchar(128) DEFAULT 'None'
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bill`
--

CREATE TABLE `bill` (
  `bid` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT -1,
  `name` varchar(128) NOT NULL DEFAULT 'None',
  `oname` varchar(128) NOT NULL DEFAULT 'None',
  `targetname` varchar(128) NOT NULL DEFAULT 'None',
  `target` int(11) NOT NULL DEFAULT -1,
  `ammount` int(11) NOT NULL DEFAULT 0,
  `time` int(12) NOT NULL DEFAULT 0,
  `phonetarget` int(5) NOT NULL DEFAULT 0,
  `status` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `due_time` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `paid_at` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `bill`
--

INSERT INTO `bill` (`bid`, `type`, `name`, `oname`, `targetname`, `target`, `ammount`, `time`, `phonetarget`, `status`, `due_time`, `paid_at`) VALUES
(0, 1, 'gery', 'Logan_Hernandez', 'Gery_Vito', 321, 1, 0, 0, 0, 1798431478, 0),
(1, 3, 'Low User Drugs', 'Ajel_Kenword', 'Abraham_Cocchiss', 207, 150, 0, 0, 0, 1798431478, 0),
(2, 1, 'tidak ak mempunyai SIM saat berkendara ', 'Logan_Hernandez', 'Valkrie_Cunny', 661, 200, 0, 0, 0, 1798431478, 0),
(4, 1, 'tidak ada plate', 'Logan_Hernandez', 'Diego_Declaruz', 622, 500, 0, 0, 0, 1798431478, 0),
(5, 1, 'Speeding and no plate', 'Deavon_Harell', 'Robert_Vaqruezz', 940, 500, 1674895687, 5239, 0, 1798431478, 0),
(3, 1, 'tes', 'Edgardo_Vicentte', 'Lennz', 1, 1000, 1683989801, 4229, 0, 1798431478, 0);

-- --------------------------------------------------------

--
-- Table structure for table `bisnis`
--

CREATE TABLE `bisnis` (
  `ID` int(11) NOT NULL,
  `owner` varchar(40) NOT NULL DEFAULT '-',
  `name` varchar(40) NOT NULL DEFAULT 'Bisnis',
  `price` int(11) NOT NULL DEFAULT 500000,
  `type` int(11) NOT NULL DEFAULT 1,
  `locked` int(11) NOT NULL DEFAULT 1,
  `money` int(11) NOT NULL DEFAULT 0,
  `prod` int(11) NOT NULL DEFAULT 50,
  `bprice0` int(11) NOT NULL DEFAULT 500,
  `bprice1` int(11) NOT NULL DEFAULT 500,
  `bprice2` int(11) NOT NULL DEFAULT 500,
  `bprice3` int(11) NOT NULL DEFAULT 500,
  `bprice4` int(11) NOT NULL DEFAULT 500,
  `bprice5` int(11) NOT NULL DEFAULT 500,
  `bprice6` int(11) NOT NULL DEFAULT 500,
  `bprice7` int(11) NOT NULL DEFAULT 500,
  `bprice8` int(11) NOT NULL DEFAULT 500,
  `bprice9` int(11) NOT NULL DEFAULT 500,
  `bint` int(11) NOT NULL DEFAULT 0,
  `extposx` float NOT NULL DEFAULT 0,
  `extposy` float NOT NULL DEFAULT 0,
  `extposz` float NOT NULL DEFAULT 0,
  `extposa` float NOT NULL DEFAULT 0,
  `intposx` float NOT NULL DEFAULT 0,
  `intposy` float NOT NULL DEFAULT 0,
  `intposz` float NOT NULL DEFAULT 0,
  `intposa` float NOT NULL DEFAULT 0,
  `pointx` float DEFAULT 0,
  `pointy` float DEFAULT 0,
  `pointz` float DEFAULT 0,
  `visit` bigint(16) NOT NULL DEFAULT 0,
  `song_url` varchar(254) NOT NULL DEFAULT '-'
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `bisnis`
--

INSERT INTO `bisnis` (`ID`, `owner`, `name`, `price`, `type`, `locked`, `money`, `prod`, `bprice0`, `bprice1`, `bprice2`, `bprice3`, `bprice4`, `bprice5`, `bprice6`, `bprice7`, `bprice8`, `bprice9`, `bint`, `extposx`, `extposy`, `extposz`, `extposa`, `intposx`, `intposy`, `intposz`, `intposa`, `pointx`, `pointy`, `pointz`, `visit`, `song_url`) VALUES
(0, 'Thomas_Buscetta', 'Market', 0, 2, 0, 33, 97, 2, 2, 15, 18, 10, 10, 4, 8, 9, 5, 10, 816.178, -1386.36, 13.6092, 357.293, 5.73, -31.04, 1003.54, 355.73, 2.08358, -29.011, 1003.55, 1799932600, '-'),
(1, 'Thomas_Buscetta', 'Santa Maria Beach', 0, 4, 0, 32, 76, 10, 12, 13, 13, 17, 10, 11, 1, 0, 0, 4, 394.117, -2070.05, 7.83594, 273.525, 285.93, -86, 1001.52, 352.95, 291.828, -84.1761, 1001.52, 1799943819, '-'),
(2, 'Thomas_Buscetta', 'Santa Maria Beach', 0, 2, 0, 0, 100, 2, 2, 15, 18, 0, 6, 4, 8, 9, 5, 6, 393.057, -2067.34, 7.83594, 280.874, -26.68, -57.92, 1003.54, 357.58, -22.9806, -55.6368, 1003.55, 1799948119, '-');

-- --------------------------------------------------------

--
-- Table structure for table `box_item_items`
--

CREATE TABLE `box_item_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `box_id` int(10) UNSIGNED NOT NULL,
  `owner_id` int(11) NOT NULL,
  `item_type` enum('inventory','fish','junk') NOT NULL DEFAULT 'inventory',
  `source_type` varchar(16) NOT NULL DEFAULT 'normal',
  `item_name` varchar(32) NOT NULL DEFAULT '',
  `item_model` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `item_quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `species_key` varchar(32) NOT NULL DEFAULT '',
  `total_weight` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `junk_key` varchar(24) NOT NULL DEFAULT '',
  `created_at` int(10) UNSIGNED NOT NULL,
  `expires_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `box_item_locations`
--

CREATE TABLE `box_item_locations` (
  `id` int(10) UNSIGNED NOT NULL,
  `box_name` varchar(48) NOT NULL DEFAULT 'Public Box Item',
  `retrieval_fee` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `pos_x` float NOT NULL,
  `pos_y` float NOT NULL,
  `pos_z` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `virtual_world` int(11) NOT NULL DEFAULT 0,
  `created_by` varchar(24) NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL,
  `updated_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `box_item_locations`
--

INSERT INTO `box_item_locations` (`id`, `box_name`, `retrieval_fee`, `pos_x`, `pos_y`, `pos_z`, `interior`, `virtual_world`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 'tes', 100, 371.117, -2051.75, 8.01562, 0, 0, 'Thomas_Buscetta', 1797403415, 1797403520),
(2, 'mek', 10, 388.527, -2058.45, 10.7155, 0, 0, 'Thomas_Buscetta', 1797449829, 1797449895),
(3, 'a', 20, 365.22, -2056.97, 15.4065, 0, 0, 'Thomas_Buscetta', 1797482198, 1797482198);

-- --------------------------------------------------------

--
-- Table structure for table `carstorage`
--

CREATE TABLE `carstorage` (
  `itemID` int(11) NOT NULL,
  `itemVehicle` int(12) NOT NULL,
  `itemName` varchar(32) DEFAULT NULL,
  `itemModel` int(12) UNSIGNED DEFAULT 0,
  `itemQuantity` int(12) UNSIGNED DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `dealer`
--

CREATE TABLE `dealer` (
  `id` int(11) NOT NULL,
  `owner` varchar(40) NOT NULL DEFAULT '-',
  `name` varchar(40) NOT NULL DEFAULT 'None',
  `price` int(11) NOT NULL DEFAULT 0,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `posint` int(11) NOT NULL DEFAULT 0,
  `posvw` int(11) NOT NULL DEFAULT 0,
  `vehx` float DEFAULT 0,
  `vehy` float DEFAULT 0,
  `vehz` float DEFAULT 0,
  `veha` float DEFAULT 0,
  `vehint` bigint(11) NOT NULL DEFAULT 0,
  `vehvw` int(11) NOT NULL DEFAULT 0,
  `locked` int(11) NOT NULL DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `stock` int(11) NOT NULL DEFAULT 0,
  `visit` bigint(16) NOT NULL DEFAULT 0,
  `vehprice0` int(11) NOT NULL DEFAULT 0,
  `vehprice1` int(11) NOT NULL DEFAULT 0,
  `vehprice2` int(11) NOT NULL DEFAULT 0,
  `vehprice3` int(11) NOT NULL DEFAULT 0,
  `vehprice4` int(11) NOT NULL DEFAULT 0,
  `vehprice5` int(11) NOT NULL DEFAULT 0,
  `vehprice6` int(11) NOT NULL DEFAULT 0,
  `vehprice7` int(11) NOT NULL DEFAULT 0,
  `vehprice8` int(11) NOT NULL DEFAULT 0,
  `vehprice9` int(11) NOT NULL DEFAULT 0,
  `vehprice10` int(11) NOT NULL DEFAULT 0,
  `vehprice11` int(11) NOT NULL DEFAULT 0,
  `vehprice12` int(11) NOT NULL DEFAULT 0,
  `vehprice13` int(11) NOT NULL DEFAULT 0,
  `vehprice14` int(11) NOT NULL DEFAULT 0,
  `vehprice15` int(11) NOT NULL DEFAULT 0,
  `vehprice16` int(11) NOT NULL DEFAULT 0,
  `vehprice17` int(11) NOT NULL DEFAULT 0,
  `vehprice18` int(11) NOT NULL DEFAULT 0,
  `vehprice19` int(11) NOT NULL DEFAULT 0,
  `vehprice20` int(11) NOT NULL DEFAULT 0,
  `vehprice21` int(11) NOT NULL DEFAULT 0,
  `vehprice22` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `doors`
--

CREATE TABLE `doors` (
  `ID` int(11) NOT NULL,
  `name` varchar(50) DEFAULT 'None',
  `password` varchar(50) DEFAULT '',
  `icon` int(11) DEFAULT 19130,
  `locked` int(11) NOT NULL DEFAULT 0,
  `admin` int(11) NOT NULL DEFAULT 0,
  `vip` int(11) NOT NULL DEFAULT 0,
  `faction` int(11) NOT NULL DEFAULT 0,
  `family` int(11) NOT NULL DEFAULT -1,
  `garage` tinyint(3) NOT NULL DEFAULT 0,
  `custom` int(11) NOT NULL DEFAULT 0,
  `extvw` int(11) DEFAULT 0,
  `extint` int(11) DEFAULT 0,
  `extposx` float DEFAULT 0,
  `extposy` float DEFAULT 0,
  `extposz` float DEFAULT 0,
  `extposa` float DEFAULT 0,
  `intvw` int(11) DEFAULT 0,
  `intint` int(11) NOT NULL DEFAULT 0,
  `intposx` float DEFAULT 0,
  `intposy` float DEFAULT 0,
  `intposz` float DEFAULT 0,
  `intposa` float DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `doors`
--

INSERT INTO `doors` (`ID`, `name`, `password`, `icon`, `locked`, `admin`, `vip`, `faction`, `family`, `garage`, `custom`, `extvw`, `extint`, `extposx`, `extposy`, `extposz`, `extposa`, `intvw`, `intint`, `intposx`, `intposy`, `intposz`, `intposa`) VALUES
(0, 'Arch Police Center', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1555.27, -1675.8, 16.1953, 293.398, 1500000001, 10, 246.163, 107.388, 1003.22, 102.909),
(1, 'Basement Arch Police', '', 19130, 0, 0, 0, 1, -1, 0, 0, 1500000001, 10, 227.008, 117.628, 999.03, 276.616, 0, 0, 1524.95, -1677.84, 5.89062, 94.7505);

-- --------------------------------------------------------

--
-- Table structure for table `factions`
--

CREATE TABLE `factions` (
  `id` int(10) UNSIGNED NOT NULL,
  `type` enum('PD','MD','GOV','NEWS','RESTO') NOT NULL,
  `name` varchar(48) NOT NULL,
  `gps_name` varchar(48) NOT NULL DEFAULT '',
  `color` int(10) UNSIGNED NOT NULL DEFAULT 16777215,
  `paycheck_interval` smallint(5) UNSIGNED NOT NULL DEFAULT 60,
  `paycheck_amount` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `bank_balance` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `is_active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `created_by` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL,
  `deleted_at` datetime DEFAULT NULL,
  `storage_slots` tinyint(3) UNSIGNED NOT NULL DEFAULT 10,
  `storage_max` int(10) UNSIGNED NOT NULL DEFAULT 100000
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `factions`
--

INSERT INTO `factions` (`id`, `type`, `name`, `gps_name`, `color`, `paycheck_interval`, `paycheck_amount`, `bank_balance`, `is_active`, `created_by`, `created_at`, `deleted_at`, `storage_slots`, `storage_max`) VALUES
(1, 'PD', 'San Andreas Police Department', '', 6, 60, 1000, 0, 1, 0, '2026-12-24 00:51:00', NULL, 10, 100000),
(2, 'GOV', 'San Andreas Government', '', 16776960, 60, 0, 0, 1, 0, '2026-12-24 00:51:00', NULL, 10, 100000),
(3, 'MD', 'San Andreas Medical Department', '', 16711935, 60, 0, 0, 1, 0, '2026-12-24 00:51:00', NULL, 10, 100000),
(4, 'NEWS', 'San Andreas News Agency', '', 16753920, 60, 0, 0, 1, 0, '2026-12-24 00:51:00', NULL, 10, 100000),
(5, 'RESTO', 'San Andreas Restaurant', '', 65280, 60, 0, 0, 1, 0, '2026-12-24 00:51:00', NULL, 10, 100000),
(6, 'PD', 'San Andreas Police Department', '', 16777215, 60, 0, 0, 0, 1, '2026-12-24 18:20:10', '2026-12-24 19:26:55', 10, 100000);

-- --------------------------------------------------------

--
-- Table structure for table `faction_armor_stock`
--

CREATE TABLE `faction_armor_stock` (
  `faction_id` int(10) UNSIGNED NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_regen` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_bank_points`
--

CREATE TABLE `faction_bank_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `point_type` enum('TREASURY','PUBLIC') NOT NULL,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `posa` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_crafting`
--

CREATE TABLE `faction_crafting` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `recipe_key` varchar(48) NOT NULL,
  `cooldown_until` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `stock` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_craft_ingredients`
--

CREATE TABLE `faction_craft_ingredients` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `recipe_id` bigint(20) UNSIGNED NOT NULL,
  `item_type` varchar(32) NOT NULL,
  `item_key` varchar(48) NOT NULL,
  `quantity` bigint(20) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_craft_ingredients`
--

INSERT INTO `faction_craft_ingredients` (`id`, `recipe_id`, `item_type`, `item_key`, `quantity`) VALUES
(1, 18, 'FOOD_MATERIAL', 'Fish', 1),
(2, 19, 'FOOD_MATERIAL', 'Fish', 1),
(4, 16, 'FOOD_MATERIAL', 'Beef', 1),
(5, 17, 'FOOD_MATERIAL', 'Beef', 1),
(7, 16, 'FOOD_MATERIAL', 'Water', 1),
(8, 17, 'FOOD_MATERIAL', 'Water', 1),
(9, 18, 'FOOD_MATERIAL', 'Water', 1),
(10, 17, 'FOOD_MATERIAL', 'Milk', 1),
(11, 19, 'FOOD_MATERIAL', 'Milk', 1),
(13, 16, 'FOOD_MATERIAL', 'Bread', 1),
(14, 18, 'FOOD_MATERIAL', 'Bread', 1),
(15, 19, 'FOOD_MATERIAL', 'Bread', 1);

-- --------------------------------------------------------

--
-- Table structure for table `faction_craft_recipes`
--

CREATE TABLE `faction_craft_recipes` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `table_type` varchar(16) NOT NULL COMMENT 'GUN, DRUG, FOOD',
  `output_kind` varchar(12) NOT NULL COMMENT 'ITEM, WEAPON, ARMOR',
  `storage_type` varchar(32) NOT NULL DEFAULT '',
  `output_key` varchar(48) NOT NULL DEFAULT '',
  `output_quantity` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `output_model` int(11) NOT NULL DEFAULT 0,
  `output_weight` decimal(12,3) NOT NULL DEFAULT 0.000,
  `ammo_quantity` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `cooldown_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Dumping data for table `faction_craft_recipes`
--

INSERT INTO `faction_craft_recipes` (`id`, `faction_id`, `table_type`, `output_kind`, `storage_type`, `output_key`, `output_quantity`, `output_model`, `output_weight`, `ammo_quantity`, `cooldown_seconds`, `enabled`, `created_at`, `updated_at`) VALUES
(1, 1, 'GUN', 'WEAPON', 'WEAPON', '22', 1, 0, 900.000, 100, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(2, 1, 'GUN', 'WEAPON', 'WEAPON', '24', 1, 0, 1000.000, 100, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(3, 1, 'GUN', 'WEAPON', 'WEAPON', '29', 1, 0, 3000.000, 120, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(4, 1, 'GUN', 'WEAPON', 'WEAPON', '3', 1, 0, 500.000, 0, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(5, 1, 'GUN', 'WEAPON', 'WEAPON', '31', 1, 0, 3500.000, 120, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(6, 1, 'GUN', 'WEAPON', 'WEAPON', '34', 1, 0, 6000.000, 30, 3600, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(7, 3, 'DRUG', 'ITEM', 'MEDICINE', 'Antidepressant', 5, 0, 5.000, 0, 1, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(8, 3, 'DRUG', 'ITEM', 'MEDICINE', 'Bandage', 5, 0, 5.000, 0, 1, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(9, 3, 'DRUG', 'ITEM', 'MEDICINE', 'Medicine', 5, 0, 5.000, 0, 1, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(16, 5, 'FOOD', 'ITEM', 'FOOD_READY', 'Big Burger', 1, 2703, 400.000, 0, 5, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(17, 5, 'FOOD', 'ITEM', 'FOOD_READY', 'Steak', 1, 19882, 450.000, 0, 5, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(18, 5, 'FOOD', 'ITEM', 'FOOD_READY', 'Patty Burger', 1, 2703, 300.000, 0, 5, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44'),
(19, 5, 'FOOD', 'ITEM', 'FOOD_READY', 'Pizza Stack', 1, 19580, 500.000, 0, 5, 1, '2026-12-26 09:54:44', '2026-12-26 09:54:44');

-- --------------------------------------------------------

--
-- Table structure for table `faction_finance`
--

CREATE TABLE `faction_finance` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `actor_id` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `direction` enum('IN','OUT') NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `source` varchar(48) NOT NULL,
  `reference_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_food_recipes`
--

CREATE TABLE `faction_food_recipes` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `recipe_key` varchar(32) NOT NULL,
  `food_name` varchar(48) NOT NULL,
  `output_item` varchar(32) NOT NULL,
  `output_model` smallint(5) UNSIGNED NOT NULL,
  `output_quantity` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `fish_cost` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `beef_cost` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `water_cost` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `milk_cost` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `bread_cost` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `price` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `output_weight` smallint(5) UNSIGNED NOT NULL DEFAULT 400,
  `cooldown_seconds` smallint(5) UNSIGNED NOT NULL DEFAULT 5,
  `active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_food_recipes`
--

INSERT INTO `faction_food_recipes` (`id`, `faction_id`, `recipe_key`, `food_name`, `output_item`, `output_model`, `output_quantity`, `fish_cost`, `beef_cost`, `water_cost`, `milk_cost`, `bread_cost`, `price`, `output_weight`, `cooldown_seconds`, `active`) VALUES
(1, 5, 'BIG_BURGER', 'Big Burger', 'Big Burger', 2703, 1, 0, 1, 1, 0, 1, 500, 400, 5, 1),
(2, 5, 'STEAK', 'Steak', 'Steak', 19882, 1, 0, 1, 1, 1, 0, 650, 450, 5, 1),
(3, 5, 'PATTY_BURGER', 'Patty Burger', 'Patty Burger', 2703, 1, 1, 0, 1, 0, 1, 450, 300, 5, 1),
(4, 5, 'PIZZA_STACK', 'Pizza Stack', 'Pizza Stack', 19580, 1, 1, 0, 0, 1, 1, 550, 500, 5, 1);

-- --------------------------------------------------------

--
-- Table structure for table `faction_garages`
--

CREATE TABLE `faction_garages` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `garage_type` enum('MAIN','BROKE') NOT NULL,
  `name` varchar(48) NOT NULL DEFAULT '',
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `posa` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `spawnx` float NOT NULL DEFAULT 0,
  `spawny` float NOT NULL DEFAULT 0,
  `spawnz` float NOT NULL DEFAULT 0,
  `spawna` float NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_garages`
--

INSERT INTO `faction_garages` (`id`, `faction_id`, `garage_type`, `name`, `posx`, `posy`, `posz`, `posa`, `world`, `interior`, `active`, `spawnx`, `spawny`, `spawnz`, `spawna`) VALUES
(1, 1, 'MAIN', 'main', 1531.55, -1667.9, 6.21875, 9.8508, 0, 0, 1, 1535.69, -1663.91, 5.89062, 294.183),
(2, 1, 'BROKE', 'broke', 1531.35, -1639.75, 6.21875, 193.594, 0, 0, 1, 1531.48, -1642.24, 5.89062, 173.144);

-- --------------------------------------------------------

--
-- Table structure for table `faction_invoices`
--

CREATE TABLE `faction_invoices` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `sender_id` int(10) UNSIGNED NOT NULL,
  `receiver_id` int(10) UNSIGNED NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL,
  `service` varchar(64) NOT NULL,
  `status` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=pending acceptance,1=accepted,2=paid,3=cancelled',
  `created_at` datetime NOT NULL,
  `due_at` datetime NOT NULL,
  `accepted_at` datetime DEFAULT NULL,
  `paid_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_locker_access`
--

CREATE TABLE `faction_locker_access` (
  `faction_id` int(10) UNSIGNED NOT NULL,
  `category_key` varchar(16) NOT NULL,
  `enabled` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_locker_access`
--

INSERT INTO `faction_locker_access` (`faction_id`, `category_key`, `enabled`, `updated_at`) VALUES
(1, 'ARMOR', 1, '2026-12-26 09:44:25'),
(1, 'ITEMS', 1, '2026-12-26 09:44:25'),
(1, 'MEDICAL', 0, '2026-12-26 09:44:25'),
(1, 'WEAPONS', 1, '2026-12-26 09:44:25'),
(2, 'ARMOR', 0, '2026-12-26 09:44:25'),
(2, 'ITEMS', 1, '2026-12-26 09:44:25'),
(2, 'MEDICAL', 0, '2026-12-26 09:44:25'),
(2, 'WEAPONS', 0, '2026-12-26 09:44:25'),
(3, 'ARMOR', 0, '2026-12-26 09:44:25'),
(3, 'ITEMS', 1, '2026-12-26 09:44:25'),
(3, 'MEDICAL', 1, '2026-12-26 09:44:25'),
(3, 'WEAPONS', 0, '2026-12-26 09:44:25'),
(4, 'ARMOR', 0, '2026-12-26 09:44:25'),
(4, 'ITEMS', 1, '2026-12-26 09:44:25'),
(4, 'MEDICAL', 0, '2026-12-26 09:44:25'),
(4, 'WEAPONS', 0, '2026-12-26 09:44:25'),
(5, 'ARMOR', 0, '2026-12-26 09:44:25'),
(5, 'ITEMS', 1, '2026-12-26 09:44:25'),
(5, 'MEDICAL', 0, '2026-12-26 09:44:25'),
(5, 'WEAPONS', 0, '2026-12-26 09:44:25');

-- --------------------------------------------------------

--
-- Table structure for table `faction_logs`
--

CREATE TABLE `faction_logs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `actor_id` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `action` varchar(32) NOT NULL,
  `detail` varchar(255) NOT NULL DEFAULT '',
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_logs`
--

INSERT INTO `faction_logs` (`id`, `faction_id`, `actor_id`, `action`, `detail`, `created_at`) VALUES
(1, 6, 1, 'FACTION_CREATE', 'Faction baru dibuat', '2026-12-24 18:20:10'),
(3, 6, 1, 'FACTION_ARCHIVE', 'Faction diarsipkan', '2026-12-24 19:26:55'),
(4, 1, 1, 'POINT_EDIT', 'type', '2026-12-25 10:23:21'),
(5, 1, 1, 'POINT_EDIT', 'service', '2026-12-25 10:23:31'),
(6, 1, 1, 'FACTION_COLOR', '#FF00FF', '2026-12-25 10:26:35'),
(7, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 10:30:50'),
(8, 1, 1, 'PAYCHECK_EDIT', '60 1000', '2026-12-25 10:31:24'),
(9, 1, 1, 'POINT_EDIT', 'service', '2026-12-25 10:31:45'),
(10, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 10:32:00'),
(11, 1, 1, 'POINT_EDIT', 'managemen', '2026-12-25 10:32:11'),
(12, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 10:32:21'),
(13, 1, 1, 'POINT_EDIT', 'locker', '2026-12-25 10:32:30'),
(14, 1, 1, 'POINT_EDIT', 'service', '2026-12-25 10:37:19'),
(15, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-25 10:38:01'),
(16, 1, 1, 'POINT_EDIT', 'service', '2026-12-25 16:18:22'),
(17, 1, 1, 'GPS_CHECKPOINT_EDIT', 'Lokasi checkpoint GPS faction diperbarui', '2026-12-25 16:21:39'),
(18, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 16:23:51'),
(19, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-25 16:50:36'),
(20, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-25 17:52:15'),
(21, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-25 18:22:27'),
(22, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:37:57'),
(23, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:38:27'),
(24, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:41:26'),
(25, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:41:33'),
(26, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:41:40'),
(27, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:42:02'),
(28, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:42:16'),
(29, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:42:49'),
(30, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:43:00'),
(31, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:43:26'),
(32, 1, 1, 'RANK_EDIT', 'Konfigurasi rank diperbarui', '2026-12-25 19:43:36'),
(33, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 19:43:51'),
(34, 1, 1, 'POINT_EDIT', 'management', '2026-12-25 19:44:20'),
(35, 1, 1, 'LOCKER_MOVE', 'Point ID 15 dipindahkan', '2026-12-25 19:46:37'),
(36, 1, 1, 'ON_DUTY', 'Member mulai duty', '2026-12-25 19:47:16'),
(37, 1, 1, 'UNIFORM_SET', '311', '2026-12-25 19:47:31'),
(38, 1, 1, 'VEHICLE_TAKE', 'Kendaraan dikeluarkan dari garage', '2026-12-25 19:50:56'),
(39, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-25 19:55:30'),
(40, 1, 1, 'ON_DUTY', 'Member mulai duty', '2026-12-26 10:25:06'),
(41, 1, 1, 'FACTION_EDIT', '10 100', '2026-12-26 10:27:38'),
(42, 1, 1, 'POINT_EDIT', 'management', '2026-12-26 10:27:54'),
(43, 1, 1, 'POINT_EDIT', 'management', '2026-12-26 10:28:13'),
(44, 1, 1, 'UNIFORM_SET', 'Skin rank diperbarui melalui TextDraw 2D', '2026-12-26 10:29:29'),
(45, 1, 1, 'UNIFORM_SET', '310', '2026-12-26 10:30:03'),
(46, 1, 1, 'UNIFORM_SET', 'Skin rank diperbarui melalui TextDraw 2D', '2026-12-26 10:30:40'),
(47, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-26 10:35:04'),
(48, 1, 1, 'ON_DUTY', 'Member mulai duty', '2026-12-26 11:50:46'),
(49, 1, 1, 'OFF_DUTY', 'Member mengakhiri duty', '2026-12-26 11:50:49'),
(50, 1, 1, 'ON_DUTY', 'Member mulai duty', '2026-12-26 11:50:52'),
(51, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-26 11:58:27'),
(52, 1, 1, 'VEHICLE_COLOR', 'Warna kendaraan faction diperbarui melalui admin editor', '2026-12-26 14:28:56'),
(53, 1, 1, 'VEHICLE_DELETE', 'Asset #3 dihapus dari fleet', '2026-12-26 14:29:59'),
(54, 1, 1, 'VEHICLE_DELETE', 'Asset #2 dihapus dari fleet', '2026-12-26 14:30:02'),
(55, 1, 1, 'ON_DUTY', 'Member mulai duty', '2026-12-26 14:30:33'),
(56, 1, 1, 'FACTION_EDIT', '6', '2026-12-26 14:34:30'),
(57, 1, 1, 'OFF_DUTY', 'Duty ditutup otomatis', '2026-12-26 14:36:29');

-- --------------------------------------------------------

--
-- Table structure for table `faction_mdc_points`
--

CREATE TABLE `faction_mdc_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_mdc_points`
--

INSERT INTO `faction_mdc_points` (`id`, `faction_id`, `posx`, `posy`, `posz`, `world`, `interior`, `active`) VALUES
(1, 1, 234.145, 111.758, 1003.22, 1500000001, 10, 1);

-- --------------------------------------------------------

--
-- Table structure for table `faction_permissions`
--

CREATE TABLE `faction_permissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `rank_level` smallint(5) UNSIGNED NOT NULL,
  `permission_key` varchar(48) NOT NULL,
  `allowed` tinyint(3) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_permissions`
--

INSERT INTO `faction_permissions` (`id`, `faction_id`, `rank_level`, `permission_key`, `allowed`) VALUES
(1, 1, 10, 'management.access', 1),
(2, 2, 10, 'management.access', 1),
(3, 3, 10, 'management.access', 1),
(4, 4, 10, 'management.access', 1),
(5, 5, 10, 'management.access', 1),
(8, 1, 1, 'management.access', 0),
(9, 1, 1, 'member.manage', 0),
(10, 1, 1, 'finance.manage', 0),
(11, 1, 1, 'rank.manage', 0),
(12, 1, 1, 'logs.view', 0),
(13, 1, 1, 'service.manage', 0),
(14, 1, 1, 'locker.manage', 0),
(15, 1, 1, 'vehicle.manage', 0),
(16, 1, 2, 'management.access', 0),
(17, 1, 2, 'member.manage', 0),
(18, 1, 2, 'finance.manage', 0),
(19, 1, 2, 'rank.manage', 0),
(20, 1, 2, 'logs.view', 0),
(21, 1, 2, 'service.manage', 0),
(22, 1, 2, 'locker.manage', 0),
(23, 1, 2, 'vehicle.manage', 0),
(24, 1, 3, 'management.access', 0),
(25, 1, 3, 'member.manage', 0),
(26, 1, 3, 'finance.manage', 0),
(27, 1, 3, 'rank.manage', 0),
(28, 1, 3, 'logs.view', 0),
(29, 1, 3, 'service.manage', 0),
(30, 1, 3, 'locker.manage', 0),
(31, 1, 3, 'vehicle.manage', 0),
(32, 1, 4, 'management.access', 0),
(33, 1, 4, 'member.manage', 0),
(34, 1, 4, 'finance.manage', 0),
(35, 1, 4, 'rank.manage', 0),
(36, 1, 4, 'logs.view', 0),
(37, 1, 4, 'service.manage', 0),
(38, 1, 4, 'locker.manage', 0),
(39, 1, 4, 'vehicle.manage', 0),
(40, 1, 5, 'management.access', 0),
(41, 1, 5, 'member.manage', 0),
(42, 1, 5, 'finance.manage', 0),
(43, 1, 5, 'rank.manage', 0),
(44, 1, 5, 'logs.view', 0),
(45, 1, 5, 'service.manage', 0),
(46, 1, 5, 'locker.manage', 0),
(47, 1, 5, 'vehicle.manage', 0),
(48, 1, 6, 'management.access', 0),
(49, 1, 6, 'member.manage', 0),
(50, 1, 6, 'finance.manage', 0),
(51, 1, 6, 'rank.manage', 0),
(52, 1, 6, 'logs.view', 0),
(53, 1, 6, 'service.manage', 0),
(54, 1, 6, 'locker.manage', 0),
(55, 1, 6, 'vehicle.manage', 0),
(56, 1, 7, 'management.access', 0),
(57, 1, 7, 'member.manage', 0),
(58, 1, 7, 'finance.manage', 0),
(59, 1, 7, 'rank.manage', 0),
(60, 1, 7, 'logs.view', 0),
(61, 1, 7, 'service.manage', 0),
(62, 1, 7, 'locker.manage', 0),
(63, 1, 7, 'vehicle.manage', 0),
(64, 1, 8, 'management.access', 0),
(65, 1, 8, 'member.manage', 0),
(66, 1, 8, 'finance.manage', 0),
(67, 1, 8, 'rank.manage', 0),
(68, 1, 8, 'logs.view', 0),
(69, 1, 8, 'service.manage', 0),
(70, 1, 8, 'locker.manage', 0),
(71, 1, 8, 'vehicle.manage', 0),
(72, 1, 9, 'management.access', 0),
(73, 1, 9, 'member.manage', 0),
(74, 1, 9, 'finance.manage', 0),
(75, 1, 9, 'rank.manage', 0),
(76, 1, 9, 'logs.view', 0),
(77, 1, 9, 'service.manage', 0),
(78, 1, 9, 'locker.manage', 0),
(79, 1, 9, 'vehicle.manage', 0),
(80, 1, 10, 'member.manage', 1),
(81, 1, 10, 'finance.manage', 1),
(82, 1, 10, 'rank.manage', 1),
(83, 1, 10, 'logs.view', 1),
(84, 1, 10, 'service.manage', 1),
(85, 1, 10, 'locker.manage', 1),
(86, 1, 10, 'vehicle.manage', 1),
(87, 2, 1, 'management.access', 0),
(88, 2, 1, 'member.manage', 0),
(89, 2, 1, 'finance.manage', 0),
(90, 2, 1, 'rank.manage', 0),
(91, 2, 1, 'logs.view', 0),
(92, 2, 1, 'service.manage', 0),
(93, 2, 1, 'locker.manage', 0),
(94, 2, 1, 'vehicle.manage', 0),
(95, 2, 2, 'management.access', 0),
(96, 2, 2, 'member.manage', 0),
(97, 2, 2, 'finance.manage', 0),
(98, 2, 2, 'rank.manage', 0),
(99, 2, 2, 'logs.view', 0),
(100, 2, 2, 'service.manage', 0),
(101, 2, 2, 'locker.manage', 0),
(102, 2, 2, 'vehicle.manage', 0),
(103, 2, 3, 'management.access', 0),
(104, 2, 3, 'member.manage', 0),
(105, 2, 3, 'finance.manage', 0),
(106, 2, 3, 'rank.manage', 0),
(107, 2, 3, 'logs.view', 0),
(108, 2, 3, 'service.manage', 0),
(109, 2, 3, 'locker.manage', 0),
(110, 2, 3, 'vehicle.manage', 0),
(111, 2, 4, 'management.access', 0),
(112, 2, 4, 'member.manage', 0),
(113, 2, 4, 'finance.manage', 0),
(114, 2, 4, 'rank.manage', 0),
(115, 2, 4, 'logs.view', 0),
(116, 2, 4, 'service.manage', 0),
(117, 2, 4, 'locker.manage', 0),
(118, 2, 4, 'vehicle.manage', 0),
(119, 2, 5, 'management.access', 0),
(120, 2, 5, 'member.manage', 0),
(121, 2, 5, 'finance.manage', 0),
(122, 2, 5, 'rank.manage', 0),
(123, 2, 5, 'logs.view', 0),
(124, 2, 5, 'service.manage', 0),
(125, 2, 5, 'locker.manage', 0),
(126, 2, 5, 'vehicle.manage', 0),
(127, 2, 6, 'management.access', 0),
(128, 2, 6, 'member.manage', 0),
(129, 2, 6, 'finance.manage', 0),
(130, 2, 6, 'rank.manage', 0),
(131, 2, 6, 'logs.view', 0),
(132, 2, 6, 'service.manage', 0),
(133, 2, 6, 'locker.manage', 0),
(134, 2, 6, 'vehicle.manage', 0),
(135, 2, 7, 'management.access', 0),
(136, 2, 7, 'member.manage', 0),
(137, 2, 7, 'finance.manage', 0),
(138, 2, 7, 'rank.manage', 0),
(139, 2, 7, 'logs.view', 0),
(140, 2, 7, 'service.manage', 0),
(141, 2, 7, 'locker.manage', 0),
(142, 2, 7, 'vehicle.manage', 0),
(143, 2, 8, 'management.access', 0),
(144, 2, 8, 'member.manage', 0),
(145, 2, 8, 'finance.manage', 0),
(146, 2, 8, 'rank.manage', 0),
(147, 2, 8, 'logs.view', 0),
(148, 2, 8, 'service.manage', 0),
(149, 2, 8, 'locker.manage', 0),
(150, 2, 8, 'vehicle.manage', 0),
(151, 2, 9, 'management.access', 0),
(152, 2, 9, 'member.manage', 0),
(153, 2, 9, 'finance.manage', 0),
(154, 2, 9, 'rank.manage', 0),
(155, 2, 9, 'logs.view', 0),
(156, 2, 9, 'service.manage', 0),
(157, 2, 9, 'locker.manage', 0),
(158, 2, 9, 'vehicle.manage', 0),
(159, 2, 10, 'member.manage', 1),
(160, 2, 10, 'finance.manage', 1),
(161, 2, 10, 'rank.manage', 1),
(162, 2, 10, 'logs.view', 1),
(163, 2, 10, 'service.manage', 1),
(164, 2, 10, 'locker.manage', 1),
(165, 2, 10, 'vehicle.manage', 1),
(166, 3, 1, 'management.access', 0),
(167, 3, 1, 'member.manage', 0),
(168, 3, 1, 'finance.manage', 0),
(169, 3, 1, 'rank.manage', 0),
(170, 3, 1, 'logs.view', 0),
(171, 3, 1, 'service.manage', 0),
(172, 3, 1, 'locker.manage', 0),
(173, 3, 1, 'vehicle.manage', 0),
(174, 3, 2, 'management.access', 0),
(175, 3, 2, 'member.manage', 0),
(176, 3, 2, 'finance.manage', 0),
(177, 3, 2, 'rank.manage', 0),
(178, 3, 2, 'logs.view', 0),
(179, 3, 2, 'service.manage', 0),
(180, 3, 2, 'locker.manage', 0),
(181, 3, 2, 'vehicle.manage', 0),
(182, 3, 3, 'management.access', 0),
(183, 3, 3, 'member.manage', 0),
(184, 3, 3, 'finance.manage', 0),
(185, 3, 3, 'rank.manage', 0),
(186, 3, 3, 'logs.view', 0),
(187, 3, 3, 'service.manage', 0),
(188, 3, 3, 'locker.manage', 0),
(189, 3, 3, 'vehicle.manage', 0),
(190, 3, 4, 'management.access', 0),
(191, 3, 4, 'member.manage', 0),
(192, 3, 4, 'finance.manage', 0),
(193, 3, 4, 'rank.manage', 0),
(194, 3, 4, 'logs.view', 0),
(195, 3, 4, 'service.manage', 0),
(196, 3, 4, 'locker.manage', 0),
(197, 3, 4, 'vehicle.manage', 0),
(198, 3, 5, 'management.access', 0),
(199, 3, 5, 'member.manage', 0),
(200, 3, 5, 'finance.manage', 0),
(201, 3, 5, 'rank.manage', 0),
(202, 3, 5, 'logs.view', 0),
(203, 3, 5, 'service.manage', 0),
(204, 3, 5, 'locker.manage', 0),
(205, 3, 5, 'vehicle.manage', 0),
(206, 3, 6, 'management.access', 0),
(207, 3, 6, 'member.manage', 0),
(208, 3, 6, 'finance.manage', 0),
(209, 3, 6, 'rank.manage', 0),
(210, 3, 6, 'logs.view', 0),
(211, 3, 6, 'service.manage', 0),
(212, 3, 6, 'locker.manage', 0),
(213, 3, 6, 'vehicle.manage', 0),
(214, 3, 7, 'management.access', 0),
(215, 3, 7, 'member.manage', 0),
(216, 3, 7, 'finance.manage', 0),
(217, 3, 7, 'rank.manage', 0),
(218, 3, 7, 'logs.view', 0),
(219, 3, 7, 'service.manage', 0),
(220, 3, 7, 'locker.manage', 0),
(221, 3, 7, 'vehicle.manage', 0),
(222, 3, 8, 'management.access', 0),
(223, 3, 8, 'member.manage', 0),
(224, 3, 8, 'finance.manage', 0),
(225, 3, 8, 'rank.manage', 0),
(226, 3, 8, 'logs.view', 0),
(227, 3, 8, 'service.manage', 0),
(228, 3, 8, 'locker.manage', 0),
(229, 3, 8, 'vehicle.manage', 0),
(230, 3, 9, 'management.access', 0),
(231, 3, 9, 'member.manage', 0),
(232, 3, 9, 'finance.manage', 0),
(233, 3, 9, 'rank.manage', 0),
(234, 3, 9, 'logs.view', 0),
(235, 3, 9, 'service.manage', 0),
(236, 3, 9, 'locker.manage', 0),
(237, 3, 9, 'vehicle.manage', 0),
(238, 3, 10, 'member.manage', 1),
(239, 3, 10, 'finance.manage', 1),
(240, 3, 10, 'rank.manage', 1),
(241, 3, 10, 'logs.view', 1),
(242, 3, 10, 'service.manage', 1),
(243, 3, 10, 'locker.manage', 1),
(244, 3, 10, 'vehicle.manage', 1),
(245, 4, 1, 'management.access', 0),
(246, 4, 1, 'member.manage', 0),
(247, 4, 1, 'finance.manage', 0),
(248, 4, 1, 'rank.manage', 0),
(249, 4, 1, 'logs.view', 0),
(250, 4, 1, 'service.manage', 0),
(251, 4, 1, 'locker.manage', 0),
(252, 4, 1, 'vehicle.manage', 0),
(253, 4, 2, 'management.access', 0),
(254, 4, 2, 'member.manage', 0),
(255, 4, 2, 'finance.manage', 0),
(256, 4, 2, 'rank.manage', 0),
(257, 4, 2, 'logs.view', 0),
(258, 4, 2, 'service.manage', 0),
(259, 4, 2, 'locker.manage', 0),
(260, 4, 2, 'vehicle.manage', 0),
(261, 4, 3, 'management.access', 0),
(262, 4, 3, 'member.manage', 0),
(263, 4, 3, 'finance.manage', 0),
(264, 4, 3, 'rank.manage', 0),
(265, 4, 3, 'logs.view', 0),
(266, 4, 3, 'service.manage', 0),
(267, 4, 3, 'locker.manage', 0),
(268, 4, 3, 'vehicle.manage', 0),
(269, 4, 4, 'management.access', 0),
(270, 4, 4, 'member.manage', 0),
(271, 4, 4, 'finance.manage', 0),
(272, 4, 4, 'rank.manage', 0),
(273, 4, 4, 'logs.view', 0),
(274, 4, 4, 'service.manage', 0),
(275, 4, 4, 'locker.manage', 0),
(276, 4, 4, 'vehicle.manage', 0),
(277, 4, 5, 'management.access', 0),
(278, 4, 5, 'member.manage', 0),
(279, 4, 5, 'finance.manage', 0),
(280, 4, 5, 'rank.manage', 0),
(281, 4, 5, 'logs.view', 0),
(282, 4, 5, 'service.manage', 0),
(283, 4, 5, 'locker.manage', 0),
(284, 4, 5, 'vehicle.manage', 0),
(285, 4, 6, 'management.access', 0),
(286, 4, 6, 'member.manage', 0),
(287, 4, 6, 'finance.manage', 0),
(288, 4, 6, 'rank.manage', 0),
(289, 4, 6, 'logs.view', 0),
(290, 4, 6, 'service.manage', 0),
(291, 4, 6, 'locker.manage', 0),
(292, 4, 6, 'vehicle.manage', 0),
(293, 4, 7, 'management.access', 0),
(294, 4, 7, 'member.manage', 0),
(295, 4, 7, 'finance.manage', 0),
(296, 4, 7, 'rank.manage', 0),
(297, 4, 7, 'logs.view', 0),
(298, 4, 7, 'service.manage', 0),
(299, 4, 7, 'locker.manage', 0),
(300, 4, 7, 'vehicle.manage', 0),
(301, 4, 8, 'management.access', 0),
(302, 4, 8, 'member.manage', 0),
(303, 4, 8, 'finance.manage', 0),
(304, 4, 8, 'rank.manage', 0),
(305, 4, 8, 'logs.view', 0),
(306, 4, 8, 'service.manage', 0),
(307, 4, 8, 'locker.manage', 0),
(308, 4, 8, 'vehicle.manage', 0),
(309, 4, 9, 'management.access', 0),
(310, 4, 9, 'member.manage', 0),
(311, 4, 9, 'finance.manage', 0),
(312, 4, 9, 'rank.manage', 0),
(313, 4, 9, 'logs.view', 0),
(314, 4, 9, 'service.manage', 0),
(315, 4, 9, 'locker.manage', 0),
(316, 4, 9, 'vehicle.manage', 0),
(317, 4, 10, 'member.manage', 1),
(318, 4, 10, 'finance.manage', 1),
(319, 4, 10, 'rank.manage', 1),
(320, 4, 10, 'logs.view', 1),
(321, 4, 10, 'service.manage', 1),
(322, 4, 10, 'locker.manage', 1),
(323, 4, 10, 'vehicle.manage', 1),
(324, 5, 1, 'management.access', 0),
(325, 5, 1, 'member.manage', 0),
(326, 5, 1, 'finance.manage', 0),
(327, 5, 1, 'rank.manage', 0),
(328, 5, 1, 'logs.view', 0),
(329, 5, 1, 'service.manage', 0),
(330, 5, 1, 'locker.manage', 0),
(331, 5, 1, 'vehicle.manage', 0),
(332, 5, 2, 'management.access', 0),
(333, 5, 2, 'member.manage', 0),
(334, 5, 2, 'finance.manage', 0),
(335, 5, 2, 'rank.manage', 0),
(336, 5, 2, 'logs.view', 0),
(337, 5, 2, 'service.manage', 0),
(338, 5, 2, 'locker.manage', 0),
(339, 5, 2, 'vehicle.manage', 0),
(340, 5, 3, 'management.access', 0),
(341, 5, 3, 'member.manage', 0),
(342, 5, 3, 'finance.manage', 0),
(343, 5, 3, 'rank.manage', 0),
(344, 5, 3, 'logs.view', 0),
(345, 5, 3, 'service.manage', 0),
(346, 5, 3, 'locker.manage', 0),
(347, 5, 3, 'vehicle.manage', 0),
(348, 5, 4, 'management.access', 0),
(349, 5, 4, 'member.manage', 0),
(350, 5, 4, 'finance.manage', 0),
(351, 5, 4, 'rank.manage', 0),
(352, 5, 4, 'logs.view', 0),
(353, 5, 4, 'service.manage', 0),
(354, 5, 4, 'locker.manage', 0),
(355, 5, 4, 'vehicle.manage', 0),
(356, 5, 5, 'management.access', 0),
(357, 5, 5, 'member.manage', 0),
(358, 5, 5, 'finance.manage', 0),
(359, 5, 5, 'rank.manage', 0),
(360, 5, 5, 'logs.view', 0),
(361, 5, 5, 'service.manage', 0),
(362, 5, 5, 'locker.manage', 0),
(363, 5, 5, 'vehicle.manage', 0),
(364, 5, 6, 'management.access', 0),
(365, 5, 6, 'member.manage', 0),
(366, 5, 6, 'finance.manage', 0),
(367, 5, 6, 'rank.manage', 0),
(368, 5, 6, 'logs.view', 0),
(369, 5, 6, 'service.manage', 0),
(370, 5, 6, 'locker.manage', 0),
(371, 5, 6, 'vehicle.manage', 0),
(372, 5, 7, 'management.access', 0),
(373, 5, 7, 'member.manage', 0),
(374, 5, 7, 'finance.manage', 0),
(375, 5, 7, 'rank.manage', 0),
(376, 5, 7, 'logs.view', 0),
(377, 5, 7, 'service.manage', 0),
(378, 5, 7, 'locker.manage', 0),
(379, 5, 7, 'vehicle.manage', 0),
(380, 5, 8, 'management.access', 0),
(381, 5, 8, 'member.manage', 0),
(382, 5, 8, 'finance.manage', 0),
(383, 5, 8, 'rank.manage', 0),
(384, 5, 8, 'logs.view', 0),
(385, 5, 8, 'service.manage', 0),
(386, 5, 8, 'locker.manage', 0),
(387, 5, 8, 'vehicle.manage', 0),
(388, 5, 9, 'management.access', 0),
(389, 5, 9, 'member.manage', 0),
(390, 5, 9, 'finance.manage', 0),
(391, 5, 9, 'rank.manage', 0),
(392, 5, 9, 'logs.view', 0),
(393, 5, 9, 'service.manage', 0),
(394, 5, 9, 'locker.manage', 0),
(395, 5, 9, 'vehicle.manage', 0),
(396, 5, 10, 'member.manage', 1),
(397, 5, 10, 'finance.manage', 1),
(398, 5, 10, 'rank.manage', 1),
(399, 5, 10, 'logs.view', 1),
(400, 5, 10, 'service.manage', 1),
(401, 5, 10, 'locker.manage', 1),
(402, 5, 10, 'vehicle.manage', 1),
(519, 1, 1, 'service.staff', 1),
(520, 1, 1, 'locker.access', 1),
(521, 1, 1, 'locker.duty', 1),
(522, 1, 1, 'locker.uniform', 1),
(523, 1, 1, 'locker.weapon', 1),
(524, 1, 1, 'locker.armor', 1),
(525, 1, 1, 'locker.medical', 1),
(526, 1, 1, 'locker.items', 1),
(527, 1, 1, 'vehicle.access', 1),
(528, 1, 1, 'vehicle.repair', 1),
(529, 1, 2, 'service.staff', 1),
(530, 1, 2, 'locker.access', 1),
(531, 1, 2, 'locker.duty', 1),
(532, 1, 2, 'locker.uniform', 1),
(533, 1, 2, 'locker.weapon', 1),
(534, 1, 2, 'locker.armor', 1),
(535, 1, 2, 'locker.medical', 1),
(536, 1, 2, 'locker.items', 1),
(537, 1, 2, 'vehicle.access', 1),
(538, 1, 2, 'vehicle.repair', 1),
(539, 1, 3, 'service.staff', 1),
(540, 1, 3, 'locker.access', 1),
(541, 1, 3, 'locker.duty', 1),
(542, 1, 3, 'locker.uniform', 1),
(543, 1, 3, 'locker.weapon', 1),
(544, 1, 3, 'locker.armor', 1),
(545, 1, 3, 'locker.medical', 1),
(546, 1, 3, 'locker.items', 1),
(547, 1, 3, 'vehicle.access', 1),
(548, 1, 3, 'vehicle.repair', 1),
(549, 1, 4, 'service.staff', 1),
(550, 1, 4, 'locker.access', 1),
(551, 1, 4, 'locker.duty', 1),
(552, 1, 4, 'locker.uniform', 1),
(553, 1, 4, 'locker.weapon', 1),
(554, 1, 4, 'locker.armor', 1),
(555, 1, 4, 'locker.medical', 1),
(556, 1, 4, 'locker.items', 1),
(557, 1, 4, 'vehicle.access', 1),
(558, 1, 4, 'vehicle.repair', 1),
(559, 1, 5, 'service.staff', 1),
(560, 1, 5, 'locker.access', 1),
(561, 1, 5, 'locker.duty', 1),
(562, 1, 5, 'locker.uniform', 1),
(563, 1, 5, 'locker.weapon', 1),
(564, 1, 5, 'locker.armor', 1),
(565, 1, 5, 'locker.medical', 1),
(566, 1, 5, 'locker.items', 1),
(567, 1, 5, 'vehicle.access', 1),
(568, 1, 5, 'vehicle.repair', 1),
(569, 1, 6, 'service.staff', 1),
(570, 1, 6, 'locker.access', 1),
(571, 1, 6, 'locker.duty', 1),
(572, 1, 6, 'locker.uniform', 1),
(573, 1, 6, 'locker.weapon', 1),
(574, 1, 6, 'locker.armor', 1),
(575, 1, 6, 'locker.medical', 1),
(576, 1, 6, 'locker.items', 1),
(577, 1, 6, 'vehicle.access', 1),
(578, 1, 6, 'vehicle.repair', 1),
(579, 1, 7, 'service.staff', 1),
(580, 1, 7, 'locker.access', 1),
(581, 1, 7, 'locker.duty', 1),
(582, 1, 7, 'locker.uniform', 1),
(583, 1, 7, 'locker.weapon', 1),
(584, 1, 7, 'locker.armor', 1),
(585, 1, 7, 'locker.medical', 1),
(586, 1, 7, 'locker.items', 1),
(587, 1, 7, 'vehicle.access', 1),
(588, 1, 7, 'vehicle.repair', 1),
(589, 1, 8, 'service.staff', 1),
(590, 1, 8, 'locker.access', 1),
(591, 1, 8, 'locker.duty', 1),
(592, 1, 8, 'locker.uniform', 1),
(593, 1, 8, 'locker.weapon', 1),
(594, 1, 8, 'locker.armor', 1),
(595, 1, 8, 'locker.medical', 1),
(596, 1, 8, 'locker.items', 1),
(597, 1, 8, 'vehicle.access', 1),
(598, 1, 8, 'vehicle.repair', 1),
(599, 1, 9, 'service.staff', 1),
(600, 1, 9, 'locker.access', 1),
(601, 1, 9, 'locker.duty', 1),
(602, 1, 9, 'locker.uniform', 1),
(603, 1, 9, 'locker.weapon', 1),
(604, 1, 9, 'locker.armor', 1),
(605, 1, 9, 'locker.medical', 1),
(606, 1, 9, 'locker.items', 1),
(607, 1, 9, 'vehicle.access', 1),
(608, 1, 9, 'vehicle.repair', 1),
(609, 1, 10, 'service.staff', 1),
(610, 1, 10, 'locker.access', 1),
(611, 1, 10, 'locker.duty', 1),
(612, 1, 10, 'locker.uniform', 1),
(613, 1, 10, 'locker.weapon', 1),
(614, 1, 10, 'locker.armor', 1),
(615, 1, 10, 'locker.medical', 1),
(616, 1, 10, 'locker.items', 1),
(617, 1, 10, 'vehicle.access', 1),
(618, 1, 10, 'vehicle.repair', 1),
(619, 2, 1, 'service.staff', 1),
(620, 2, 1, 'locker.access', 1),
(621, 2, 1, 'locker.duty', 1),
(622, 2, 1, 'locker.uniform', 1),
(623, 2, 1, 'locker.weapon', 1),
(624, 2, 1, 'locker.armor', 1),
(625, 2, 1, 'locker.medical', 1),
(626, 2, 1, 'locker.items', 1),
(627, 2, 1, 'vehicle.access', 1),
(628, 2, 1, 'vehicle.repair', 1),
(629, 2, 2, 'service.staff', 1),
(630, 2, 2, 'locker.access', 1),
(631, 2, 2, 'locker.duty', 1),
(632, 2, 2, 'locker.uniform', 1),
(633, 2, 2, 'locker.weapon', 1),
(634, 2, 2, 'locker.armor', 1),
(635, 2, 2, 'locker.medical', 1),
(636, 2, 2, 'locker.items', 1),
(637, 2, 2, 'vehicle.access', 1),
(638, 2, 2, 'vehicle.repair', 1),
(639, 2, 3, 'service.staff', 1),
(640, 2, 3, 'locker.access', 1),
(641, 2, 3, 'locker.duty', 1),
(642, 2, 3, 'locker.uniform', 1),
(643, 2, 3, 'locker.weapon', 1),
(644, 2, 3, 'locker.armor', 1),
(645, 2, 3, 'locker.medical', 1),
(646, 2, 3, 'locker.items', 1),
(647, 2, 3, 'vehicle.access', 1),
(648, 2, 3, 'vehicle.repair', 1),
(649, 2, 4, 'service.staff', 1),
(650, 2, 4, 'locker.access', 1),
(651, 2, 4, 'locker.duty', 1),
(652, 2, 4, 'locker.uniform', 1),
(653, 2, 4, 'locker.weapon', 1),
(654, 2, 4, 'locker.armor', 1),
(655, 2, 4, 'locker.medical', 1),
(656, 2, 4, 'locker.items', 1),
(657, 2, 4, 'vehicle.access', 1),
(658, 2, 4, 'vehicle.repair', 1),
(659, 2, 5, 'service.staff', 1),
(660, 2, 5, 'locker.access', 1),
(661, 2, 5, 'locker.duty', 1),
(662, 2, 5, 'locker.uniform', 1),
(663, 2, 5, 'locker.weapon', 1),
(664, 2, 5, 'locker.armor', 1),
(665, 2, 5, 'locker.medical', 1),
(666, 2, 5, 'locker.items', 1),
(667, 2, 5, 'vehicle.access', 1),
(668, 2, 5, 'vehicle.repair', 1),
(669, 2, 6, 'service.staff', 1),
(670, 2, 6, 'locker.access', 1),
(671, 2, 6, 'locker.duty', 1),
(672, 2, 6, 'locker.uniform', 1),
(673, 2, 6, 'locker.weapon', 1),
(674, 2, 6, 'locker.armor', 1),
(675, 2, 6, 'locker.medical', 1),
(676, 2, 6, 'locker.items', 1),
(677, 2, 6, 'vehicle.access', 1),
(678, 2, 6, 'vehicle.repair', 1),
(679, 2, 7, 'service.staff', 1),
(680, 2, 7, 'locker.access', 1),
(681, 2, 7, 'locker.duty', 1),
(682, 2, 7, 'locker.uniform', 1),
(683, 2, 7, 'locker.weapon', 1),
(684, 2, 7, 'locker.armor', 1),
(685, 2, 7, 'locker.medical', 1),
(686, 2, 7, 'locker.items', 1),
(687, 2, 7, 'vehicle.access', 1),
(688, 2, 7, 'vehicle.repair', 1),
(689, 2, 8, 'service.staff', 1),
(690, 2, 8, 'locker.access', 1),
(691, 2, 8, 'locker.duty', 1),
(692, 2, 8, 'locker.uniform', 1),
(693, 2, 8, 'locker.weapon', 1),
(694, 2, 8, 'locker.armor', 1),
(695, 2, 8, 'locker.medical', 1),
(696, 2, 8, 'locker.items', 1),
(697, 2, 8, 'vehicle.access', 1),
(698, 2, 8, 'vehicle.repair', 1),
(699, 2, 9, 'service.staff', 1),
(700, 2, 9, 'locker.access', 1),
(701, 2, 9, 'locker.duty', 1),
(702, 2, 9, 'locker.uniform', 1),
(703, 2, 9, 'locker.weapon', 1),
(704, 2, 9, 'locker.armor', 1),
(705, 2, 9, 'locker.medical', 1),
(706, 2, 9, 'locker.items', 1),
(707, 2, 9, 'vehicle.access', 1),
(708, 2, 9, 'vehicle.repair', 1),
(709, 2, 10, 'service.staff', 1),
(710, 2, 10, 'locker.access', 1),
(711, 2, 10, 'locker.duty', 1),
(712, 2, 10, 'locker.uniform', 1),
(713, 2, 10, 'locker.weapon', 1),
(714, 2, 10, 'locker.armor', 1),
(715, 2, 10, 'locker.medical', 1),
(716, 2, 10, 'locker.items', 1),
(717, 2, 10, 'vehicle.access', 1),
(718, 2, 10, 'vehicle.repair', 1),
(719, 3, 1, 'service.staff', 1),
(720, 3, 1, 'locker.access', 1),
(721, 3, 1, 'locker.duty', 1),
(722, 3, 1, 'locker.uniform', 1),
(723, 3, 1, 'locker.weapon', 1),
(724, 3, 1, 'locker.armor', 1),
(725, 3, 1, 'locker.medical', 1),
(726, 3, 1, 'locker.items', 1),
(727, 3, 1, 'vehicle.access', 1),
(728, 3, 1, 'vehicle.repair', 1),
(729, 3, 2, 'service.staff', 1),
(730, 3, 2, 'locker.access', 1),
(731, 3, 2, 'locker.duty', 1),
(732, 3, 2, 'locker.uniform', 1),
(733, 3, 2, 'locker.weapon', 1),
(734, 3, 2, 'locker.armor', 1),
(735, 3, 2, 'locker.medical', 1),
(736, 3, 2, 'locker.items', 1),
(737, 3, 2, 'vehicle.access', 1),
(738, 3, 2, 'vehicle.repair', 1),
(739, 3, 3, 'service.staff', 1),
(740, 3, 3, 'locker.access', 1),
(741, 3, 3, 'locker.duty', 1),
(742, 3, 3, 'locker.uniform', 1),
(743, 3, 3, 'locker.weapon', 1),
(744, 3, 3, 'locker.armor', 1),
(745, 3, 3, 'locker.medical', 1),
(746, 3, 3, 'locker.items', 1),
(747, 3, 3, 'vehicle.access', 1),
(748, 3, 3, 'vehicle.repair', 1),
(749, 3, 4, 'service.staff', 1),
(750, 3, 4, 'locker.access', 1),
(751, 3, 4, 'locker.duty', 1),
(752, 3, 4, 'locker.uniform', 1),
(753, 3, 4, 'locker.weapon', 1),
(754, 3, 4, 'locker.armor', 1),
(755, 3, 4, 'locker.medical', 1),
(756, 3, 4, 'locker.items', 1),
(757, 3, 4, 'vehicle.access', 1),
(758, 3, 4, 'vehicle.repair', 1),
(759, 3, 5, 'service.staff', 1),
(760, 3, 5, 'locker.access', 1),
(761, 3, 5, 'locker.duty', 1),
(762, 3, 5, 'locker.uniform', 1),
(763, 3, 5, 'locker.weapon', 1),
(764, 3, 5, 'locker.armor', 1),
(765, 3, 5, 'locker.medical', 1),
(766, 3, 5, 'locker.items', 1),
(767, 3, 5, 'vehicle.access', 1),
(768, 3, 5, 'vehicle.repair', 1),
(769, 3, 6, 'service.staff', 1),
(770, 3, 6, 'locker.access', 1),
(771, 3, 6, 'locker.duty', 1),
(772, 3, 6, 'locker.uniform', 1),
(773, 3, 6, 'locker.weapon', 1),
(774, 3, 6, 'locker.armor', 1),
(775, 3, 6, 'locker.medical', 1),
(776, 3, 6, 'locker.items', 1),
(777, 3, 6, 'vehicle.access', 1),
(778, 3, 6, 'vehicle.repair', 1),
(779, 3, 7, 'service.staff', 1),
(780, 3, 7, 'locker.access', 1),
(781, 3, 7, 'locker.duty', 1),
(782, 3, 7, 'locker.uniform', 1),
(783, 3, 7, 'locker.weapon', 1),
(784, 3, 7, 'locker.armor', 1),
(785, 3, 7, 'locker.medical', 1),
(786, 3, 7, 'locker.items', 1),
(787, 3, 7, 'vehicle.access', 1),
(788, 3, 7, 'vehicle.repair', 1),
(789, 3, 8, 'service.staff', 1),
(790, 3, 8, 'locker.access', 1),
(791, 3, 8, 'locker.duty', 1),
(792, 3, 8, 'locker.uniform', 1),
(793, 3, 8, 'locker.weapon', 1),
(794, 3, 8, 'locker.armor', 1),
(795, 3, 8, 'locker.medical', 1),
(796, 3, 8, 'locker.items', 1),
(797, 3, 8, 'vehicle.access', 1),
(798, 3, 8, 'vehicle.repair', 1),
(799, 3, 9, 'service.staff', 1),
(800, 3, 9, 'locker.access', 1),
(801, 3, 9, 'locker.duty', 1),
(802, 3, 9, 'locker.uniform', 1),
(803, 3, 9, 'locker.weapon', 1),
(804, 3, 9, 'locker.armor', 1),
(805, 3, 9, 'locker.medical', 1),
(806, 3, 9, 'locker.items', 1),
(807, 3, 9, 'vehicle.access', 1),
(808, 3, 9, 'vehicle.repair', 1),
(809, 3, 10, 'service.staff', 1),
(810, 3, 10, 'locker.access', 1),
(811, 3, 10, 'locker.duty', 1),
(812, 3, 10, 'locker.uniform', 1),
(813, 3, 10, 'locker.weapon', 1),
(814, 3, 10, 'locker.armor', 1),
(815, 3, 10, 'locker.medical', 1),
(816, 3, 10, 'locker.items', 1),
(817, 3, 10, 'vehicle.access', 1),
(818, 3, 10, 'vehicle.repair', 1),
(819, 4, 1, 'service.staff', 1),
(820, 4, 1, 'locker.access', 1),
(821, 4, 1, 'locker.duty', 1),
(822, 4, 1, 'locker.uniform', 1),
(823, 4, 1, 'locker.weapon', 1),
(824, 4, 1, 'locker.armor', 1),
(825, 4, 1, 'locker.medical', 1),
(826, 4, 1, 'locker.items', 1),
(827, 4, 1, 'vehicle.access', 1),
(828, 4, 1, 'vehicle.repair', 1),
(829, 4, 2, 'service.staff', 1),
(830, 4, 2, 'locker.access', 1),
(831, 4, 2, 'locker.duty', 1),
(832, 4, 2, 'locker.uniform', 1),
(833, 4, 2, 'locker.weapon', 1),
(834, 4, 2, 'locker.armor', 1),
(835, 4, 2, 'locker.medical', 1),
(836, 4, 2, 'locker.items', 1),
(837, 4, 2, 'vehicle.access', 1),
(838, 4, 2, 'vehicle.repair', 1),
(839, 4, 3, 'service.staff', 1),
(840, 4, 3, 'locker.access', 1),
(841, 4, 3, 'locker.duty', 1),
(842, 4, 3, 'locker.uniform', 1),
(843, 4, 3, 'locker.weapon', 1),
(844, 4, 3, 'locker.armor', 1),
(845, 4, 3, 'locker.medical', 1),
(846, 4, 3, 'locker.items', 1),
(847, 4, 3, 'vehicle.access', 1),
(848, 4, 3, 'vehicle.repair', 1),
(849, 4, 4, 'service.staff', 1),
(850, 4, 4, 'locker.access', 1),
(851, 4, 4, 'locker.duty', 1),
(852, 4, 4, 'locker.uniform', 1),
(853, 4, 4, 'locker.weapon', 1),
(854, 4, 4, 'locker.armor', 1),
(855, 4, 4, 'locker.medical', 1),
(856, 4, 4, 'locker.items', 1),
(857, 4, 4, 'vehicle.access', 1),
(858, 4, 4, 'vehicle.repair', 1),
(859, 4, 5, 'service.staff', 1),
(860, 4, 5, 'locker.access', 1),
(861, 4, 5, 'locker.duty', 1),
(862, 4, 5, 'locker.uniform', 1),
(863, 4, 5, 'locker.weapon', 1),
(864, 4, 5, 'locker.armor', 1),
(865, 4, 5, 'locker.medical', 1),
(866, 4, 5, 'locker.items', 1),
(867, 4, 5, 'vehicle.access', 1),
(868, 4, 5, 'vehicle.repair', 1),
(869, 4, 6, 'service.staff', 1),
(870, 4, 6, 'locker.access', 1),
(871, 4, 6, 'locker.duty', 1),
(872, 4, 6, 'locker.uniform', 1),
(873, 4, 6, 'locker.weapon', 1),
(874, 4, 6, 'locker.armor', 1),
(875, 4, 6, 'locker.medical', 1),
(876, 4, 6, 'locker.items', 1),
(877, 4, 6, 'vehicle.access', 1),
(878, 4, 6, 'vehicle.repair', 1),
(879, 4, 7, 'service.staff', 1),
(880, 4, 7, 'locker.access', 1),
(881, 4, 7, 'locker.duty', 1),
(882, 4, 7, 'locker.uniform', 1),
(883, 4, 7, 'locker.weapon', 1),
(884, 4, 7, 'locker.armor', 1),
(885, 4, 7, 'locker.medical', 1),
(886, 4, 7, 'locker.items', 1),
(887, 4, 7, 'vehicle.access', 1),
(888, 4, 7, 'vehicle.repair', 1),
(889, 4, 8, 'service.staff', 1),
(890, 4, 8, 'locker.access', 1),
(891, 4, 8, 'locker.duty', 1),
(892, 4, 8, 'locker.uniform', 1),
(893, 4, 8, 'locker.weapon', 1),
(894, 4, 8, 'locker.armor', 1),
(895, 4, 8, 'locker.medical', 1),
(896, 4, 8, 'locker.items', 1),
(897, 4, 8, 'vehicle.access', 1),
(898, 4, 8, 'vehicle.repair', 1),
(899, 4, 9, 'service.staff', 1),
(900, 4, 9, 'locker.access', 1),
(901, 4, 9, 'locker.duty', 1),
(902, 4, 9, 'locker.uniform', 1),
(903, 4, 9, 'locker.weapon', 1),
(904, 4, 9, 'locker.armor', 1),
(905, 4, 9, 'locker.medical', 1),
(906, 4, 9, 'locker.items', 1),
(907, 4, 9, 'vehicle.access', 1),
(908, 4, 9, 'vehicle.repair', 1),
(909, 4, 10, 'service.staff', 1),
(910, 4, 10, 'locker.access', 1),
(911, 4, 10, 'locker.duty', 1),
(912, 4, 10, 'locker.uniform', 1),
(913, 4, 10, 'locker.weapon', 1),
(914, 4, 10, 'locker.armor', 1),
(915, 4, 10, 'locker.medical', 1),
(916, 4, 10, 'locker.items', 1),
(917, 4, 10, 'vehicle.access', 1),
(918, 4, 10, 'vehicle.repair', 1),
(919, 5, 1, 'service.staff', 1),
(920, 5, 1, 'locker.access', 1),
(921, 5, 1, 'locker.duty', 1),
(922, 5, 1, 'locker.uniform', 1),
(923, 5, 1, 'locker.weapon', 1),
(924, 5, 1, 'locker.armor', 1),
(925, 5, 1, 'locker.medical', 1),
(926, 5, 1, 'locker.items', 1),
(927, 5, 1, 'vehicle.access', 1),
(928, 5, 1, 'vehicle.repair', 1),
(929, 5, 2, 'service.staff', 1),
(930, 5, 2, 'locker.access', 1),
(931, 5, 2, 'locker.duty', 1),
(932, 5, 2, 'locker.uniform', 1),
(933, 5, 2, 'locker.weapon', 1),
(934, 5, 2, 'locker.armor', 1),
(935, 5, 2, 'locker.medical', 1),
(936, 5, 2, 'locker.items', 1),
(937, 5, 2, 'vehicle.access', 1),
(938, 5, 2, 'vehicle.repair', 1),
(939, 5, 3, 'service.staff', 1),
(940, 5, 3, 'locker.access', 1),
(941, 5, 3, 'locker.duty', 1),
(942, 5, 3, 'locker.uniform', 1),
(943, 5, 3, 'locker.weapon', 1),
(944, 5, 3, 'locker.armor', 1),
(945, 5, 3, 'locker.medical', 1),
(946, 5, 3, 'locker.items', 1),
(947, 5, 3, 'vehicle.access', 1),
(948, 5, 3, 'vehicle.repair', 1),
(949, 5, 4, 'service.staff', 1),
(950, 5, 4, 'locker.access', 1),
(951, 5, 4, 'locker.duty', 1),
(952, 5, 4, 'locker.uniform', 1),
(953, 5, 4, 'locker.weapon', 1),
(954, 5, 4, 'locker.armor', 1),
(955, 5, 4, 'locker.medical', 1),
(956, 5, 4, 'locker.items', 1),
(957, 5, 4, 'vehicle.access', 1),
(958, 5, 4, 'vehicle.repair', 1),
(959, 5, 5, 'service.staff', 1),
(960, 5, 5, 'locker.access', 1),
(961, 5, 5, 'locker.duty', 1),
(962, 5, 5, 'locker.uniform', 1),
(963, 5, 5, 'locker.weapon', 1),
(964, 5, 5, 'locker.armor', 1),
(965, 5, 5, 'locker.medical', 1),
(966, 5, 5, 'locker.items', 1),
(967, 5, 5, 'vehicle.access', 1),
(968, 5, 5, 'vehicle.repair', 1),
(969, 5, 6, 'service.staff', 1),
(970, 5, 6, 'locker.access', 1),
(971, 5, 6, 'locker.duty', 1),
(972, 5, 6, 'locker.uniform', 1),
(973, 5, 6, 'locker.weapon', 1),
(974, 5, 6, 'locker.armor', 1),
(975, 5, 6, 'locker.medical', 1),
(976, 5, 6, 'locker.items', 1),
(977, 5, 6, 'vehicle.access', 1),
(978, 5, 6, 'vehicle.repair', 1),
(979, 5, 7, 'service.staff', 1),
(980, 5, 7, 'locker.access', 1),
(981, 5, 7, 'locker.duty', 1),
(982, 5, 7, 'locker.uniform', 1),
(983, 5, 7, 'locker.weapon', 1),
(984, 5, 7, 'locker.armor', 1),
(985, 5, 7, 'locker.medical', 1),
(986, 5, 7, 'locker.items', 1),
(987, 5, 7, 'vehicle.access', 1),
(988, 5, 7, 'vehicle.repair', 1),
(989, 5, 8, 'service.staff', 1),
(990, 5, 8, 'locker.access', 1),
(991, 5, 8, 'locker.duty', 1),
(992, 5, 8, 'locker.uniform', 1),
(993, 5, 8, 'locker.weapon', 1),
(994, 5, 8, 'locker.armor', 1),
(995, 5, 8, 'locker.medical', 1),
(996, 5, 8, 'locker.items', 1),
(997, 5, 8, 'vehicle.access', 1),
(998, 5, 8, 'vehicle.repair', 1),
(999, 5, 9, 'service.staff', 1),
(1000, 5, 9, 'locker.access', 1),
(1001, 5, 9, 'locker.duty', 1),
(1002, 5, 9, 'locker.uniform', 1),
(1003, 5, 9, 'locker.weapon', 1),
(1004, 5, 9, 'locker.armor', 1),
(1005, 5, 9, 'locker.medical', 1),
(1006, 5, 9, 'locker.items', 1),
(1007, 5, 9, 'vehicle.access', 1),
(1008, 5, 9, 'vehicle.repair', 1),
(1009, 5, 10, 'service.staff', 1),
(1010, 5, 10, 'locker.access', 1),
(1011, 5, 10, 'locker.duty', 1),
(1012, 5, 10, 'locker.uniform', 1),
(1013, 5, 10, 'locker.weapon', 1),
(1014, 5, 10, 'locker.armor', 1),
(1015, 5, 10, 'locker.medical', 1),
(1016, 5, 10, 'locker.items', 1),
(1017, 5, 10, 'vehicle.access', 1),
(1018, 5, 10, 'vehicle.repair', 1),
(1031, 6, 1, 'management.access', 0),
(1032, 6, 2, 'management.access', 0),
(1033, 6, 3, 'management.access', 0),
(1034, 6, 4, 'management.access', 0),
(1035, 6, 5, 'management.access', 0),
(1036, 6, 6, 'management.access', 0),
(1037, 6, 7, 'management.access', 0),
(1038, 6, 8, 'management.access', 0),
(1039, 6, 9, 'management.access', 0),
(1040, 6, 10, 'management.access', 1),
(1041, 6, 1, 'member.manage', 0),
(1042, 6, 2, 'member.manage', 0),
(1043, 6, 3, 'member.manage', 0),
(1044, 6, 4, 'member.manage', 0),
(1045, 6, 5, 'member.manage', 0),
(1046, 6, 6, 'member.manage', 0),
(1047, 6, 7, 'member.manage', 0),
(1048, 6, 8, 'member.manage', 0),
(1049, 6, 9, 'member.manage', 0),
(1050, 6, 10, 'member.manage', 1),
(1051, 6, 1, 'finance.manage', 0),
(1052, 6, 2, 'finance.manage', 0),
(1053, 6, 3, 'finance.manage', 0),
(1054, 6, 4, 'finance.manage', 0),
(1055, 6, 5, 'finance.manage', 0),
(1056, 6, 6, 'finance.manage', 0),
(1057, 6, 7, 'finance.manage', 0),
(1058, 6, 8, 'finance.manage', 0),
(1059, 6, 9, 'finance.manage', 0),
(1060, 6, 10, 'finance.manage', 1),
(1061, 6, 1, 'rank.manage', 0),
(1062, 6, 2, 'rank.manage', 0),
(1063, 6, 3, 'rank.manage', 0),
(1064, 6, 4, 'rank.manage', 0),
(1065, 6, 5, 'rank.manage', 0),
(1066, 6, 6, 'rank.manage', 0),
(1067, 6, 7, 'rank.manage', 0),
(1068, 6, 8, 'rank.manage', 0),
(1069, 6, 9, 'rank.manage', 0),
(1070, 6, 10, 'rank.manage', 1),
(1071, 6, 1, 'logs.view', 0),
(1072, 6, 2, 'logs.view', 0),
(1073, 6, 3, 'logs.view', 0),
(1074, 6, 4, 'logs.view', 0),
(1075, 6, 5, 'logs.view', 0),
(1076, 6, 6, 'logs.view', 0),
(1077, 6, 7, 'logs.view', 0),
(1078, 6, 8, 'logs.view', 0),
(1079, 6, 9, 'logs.view', 0),
(1080, 6, 10, 'logs.view', 1),
(1081, 6, 1, 'service.manage', 0),
(1082, 6, 2, 'service.manage', 0),
(1083, 6, 3, 'service.manage', 0),
(1084, 6, 4, 'service.manage', 0),
(1085, 6, 5, 'service.manage', 0),
(1086, 6, 6, 'service.manage', 0),
(1087, 6, 7, 'service.manage', 0),
(1088, 6, 8, 'service.manage', 0),
(1089, 6, 9, 'service.manage', 0),
(1090, 6, 10, 'service.manage', 1),
(1091, 6, 1, 'service.staff', 1),
(1092, 6, 2, 'service.staff', 1),
(1093, 6, 3, 'service.staff', 1),
(1094, 6, 4, 'service.staff', 1),
(1095, 6, 5, 'service.staff', 1),
(1096, 6, 6, 'service.staff', 1),
(1097, 6, 7, 'service.staff', 1),
(1098, 6, 8, 'service.staff', 1),
(1099, 6, 9, 'service.staff', 1),
(1100, 6, 10, 'service.staff', 1),
(1101, 6, 1, 'locker.manage', 0),
(1102, 6, 2, 'locker.manage', 0),
(1103, 6, 3, 'locker.manage', 0),
(1104, 6, 4, 'locker.manage', 0),
(1105, 6, 5, 'locker.manage', 0),
(1106, 6, 6, 'locker.manage', 0),
(1107, 6, 7, 'locker.manage', 0),
(1108, 6, 8, 'locker.manage', 0),
(1109, 6, 9, 'locker.manage', 0),
(1110, 6, 10, 'locker.manage', 1),
(1111, 6, 1, 'locker.access', 1),
(1112, 6, 2, 'locker.access', 1),
(1113, 6, 3, 'locker.access', 1),
(1114, 6, 4, 'locker.access', 1),
(1115, 6, 5, 'locker.access', 1),
(1116, 6, 6, 'locker.access', 1),
(1117, 6, 7, 'locker.access', 1),
(1118, 6, 8, 'locker.access', 1),
(1119, 6, 9, 'locker.access', 1),
(1120, 6, 10, 'locker.access', 1),
(1121, 6, 1, 'locker.duty', 1),
(1122, 6, 2, 'locker.duty', 1),
(1123, 6, 3, 'locker.duty', 1),
(1124, 6, 4, 'locker.duty', 1),
(1125, 6, 5, 'locker.duty', 1),
(1126, 6, 6, 'locker.duty', 1),
(1127, 6, 7, 'locker.duty', 1),
(1128, 6, 8, 'locker.duty', 1),
(1129, 6, 9, 'locker.duty', 1),
(1130, 6, 10, 'locker.duty', 1),
(1131, 6, 1, 'locker.uniform', 1),
(1132, 6, 2, 'locker.uniform', 1),
(1133, 6, 3, 'locker.uniform', 1),
(1134, 6, 4, 'locker.uniform', 1),
(1135, 6, 5, 'locker.uniform', 1),
(1136, 6, 6, 'locker.uniform', 1),
(1137, 6, 7, 'locker.uniform', 1),
(1138, 6, 8, 'locker.uniform', 1),
(1139, 6, 9, 'locker.uniform', 1),
(1140, 6, 10, 'locker.uniform', 1),
(1141, 6, 1, 'locker.weapon', 1),
(1142, 6, 2, 'locker.weapon', 1),
(1143, 6, 3, 'locker.weapon', 1),
(1144, 6, 4, 'locker.weapon', 1),
(1145, 6, 5, 'locker.weapon', 1),
(1146, 6, 6, 'locker.weapon', 1),
(1147, 6, 7, 'locker.weapon', 1),
(1148, 6, 8, 'locker.weapon', 1),
(1149, 6, 9, 'locker.weapon', 1),
(1150, 6, 10, 'locker.weapon', 1),
(1151, 6, 1, 'locker.armor', 1),
(1152, 6, 2, 'locker.armor', 1),
(1153, 6, 3, 'locker.armor', 1),
(1154, 6, 4, 'locker.armor', 1),
(1155, 6, 5, 'locker.armor', 1),
(1156, 6, 6, 'locker.armor', 1),
(1157, 6, 7, 'locker.armor', 1),
(1158, 6, 8, 'locker.armor', 1),
(1159, 6, 9, 'locker.armor', 1),
(1160, 6, 10, 'locker.armor', 1),
(1161, 6, 1, 'locker.medical', 1),
(1162, 6, 2, 'locker.medical', 1),
(1163, 6, 3, 'locker.medical', 1),
(1164, 6, 4, 'locker.medical', 1),
(1165, 6, 5, 'locker.medical', 1),
(1166, 6, 6, 'locker.medical', 1),
(1167, 6, 7, 'locker.medical', 1),
(1168, 6, 8, 'locker.medical', 1),
(1169, 6, 9, 'locker.medical', 1),
(1170, 6, 10, 'locker.medical', 1),
(1171, 6, 1, 'locker.items', 1),
(1172, 6, 2, 'locker.items', 1),
(1173, 6, 3, 'locker.items', 1),
(1174, 6, 4, 'locker.items', 1),
(1175, 6, 5, 'locker.items', 1),
(1176, 6, 6, 'locker.items', 1),
(1177, 6, 7, 'locker.items', 1),
(1178, 6, 8, 'locker.items', 1),
(1179, 6, 9, 'locker.items', 1),
(1180, 6, 10, 'locker.items', 1),
(1181, 6, 1, 'vehicle.manage', 0),
(1182, 6, 2, 'vehicle.manage', 0),
(1183, 6, 3, 'vehicle.manage', 0),
(1184, 6, 4, 'vehicle.manage', 0),
(1185, 6, 5, 'vehicle.manage', 0),
(1186, 6, 6, 'vehicle.manage', 0),
(1187, 6, 7, 'vehicle.manage', 0),
(1188, 6, 8, 'vehicle.manage', 0),
(1189, 6, 9, 'vehicle.manage', 0),
(1190, 6, 10, 'vehicle.manage', 1),
(1191, 6, 1, 'vehicle.access', 1),
(1192, 6, 2, 'vehicle.access', 1),
(1193, 6, 3, 'vehicle.access', 1),
(1194, 6, 4, 'vehicle.access', 1),
(1195, 6, 5, 'vehicle.access', 1),
(1196, 6, 6, 'vehicle.access', 1),
(1197, 6, 7, 'vehicle.access', 1),
(1198, 6, 8, 'vehicle.access', 1),
(1199, 6, 9, 'vehicle.access', 1),
(1200, 6, 10, 'vehicle.access', 1),
(1201, 6, 1, 'vehicle.repair', 1),
(1202, 6, 2, 'vehicle.repair', 1),
(1203, 6, 3, 'vehicle.repair', 1),
(1204, 6, 4, 'vehicle.repair', 1),
(1205, 6, 5, 'vehicle.repair', 1),
(1206, 6, 6, 'vehicle.repair', 1),
(1207, 6, 7, 'vehicle.repair', 1),
(1208, 6, 8, 'vehicle.repair', 1),
(1209, 6, 9, 'vehicle.repair', 1),
(1210, 6, 10, 'vehicle.repair', 1),
(1288, 1, 1, 'arrest.use', 1),
(1289, 1, 2, 'arrest.use', 1),
(1290, 1, 3, 'arrest.use', 1),
(1291, 1, 4, 'arrest.use', 1),
(1292, 1, 5, 'arrest.use', 1),
(1293, 1, 6, 'arrest.use', 1),
(1294, 1, 7, 'arrest.use', 1),
(1295, 1, 8, 'arrest.use', 1),
(1296, 1, 9, 'arrest.use', 1),
(1297, 1, 10, 'arrest.use', 1);

-- --------------------------------------------------------

--
-- Table structure for table `faction_permission_presence`
--

CREATE TABLE `faction_permission_presence` (
  `player_id` int(10) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `rank_level` smallint(5) UNSIGNED NOT NULL,
  `tier_id` bigint(20) UNSIGNED DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_permission_tiers`
--

CREATE TABLE `faction_permission_tiers` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `tier_name` varchar(32) NOT NULL,
  `sort_order` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_permission_tiers`
--

INSERT INTO `faction_permission_tiers` (`id`, `faction_id`, `tier_name`, `sort_order`, `created_at`) VALUES
(1, 1, 'Rank 1', 1, '2026-12-26 09:44:25'),
(2, 1, 'Rank 2', 2, '2026-12-26 09:44:25'),
(3, 1, 'Rank 3', 3, '2026-12-26 09:44:25'),
(4, 1, 'Rank 4', 4, '2026-12-26 09:44:25'),
(5, 1, 'Rank 5', 5, '2026-12-26 09:44:25'),
(6, 1, 'Rank 6', 6, '2026-12-26 09:44:25'),
(7, 1, 'Rank 7', 7, '2026-12-26 09:44:25'),
(8, 1, 'Rank 8', 8, '2026-12-26 09:44:25'),
(9, 1, 'Rank 9', 9, '2026-12-26 09:44:25'),
(10, 1, 'Rank 10', 10, '2026-12-26 09:44:25'),
(11, 2, 'Rank 1', 1, '2026-12-26 09:44:25'),
(12, 2, 'Rank 2', 2, '2026-12-26 09:44:25'),
(13, 2, 'Rank 3', 3, '2026-12-26 09:44:25'),
(14, 2, 'Rank 4', 4, '2026-12-26 09:44:25'),
(15, 2, 'Rank 5', 5, '2026-12-26 09:44:25'),
(16, 2, 'Rank 6', 6, '2026-12-26 09:44:25'),
(17, 2, 'Rank 7', 7, '2026-12-26 09:44:25'),
(18, 2, 'Rank 8', 8, '2026-12-26 09:44:25'),
(19, 2, 'Rank 9', 9, '2026-12-26 09:44:25'),
(20, 2, 'Rank 10', 10, '2026-12-26 09:44:25'),
(21, 3, 'Rank 1', 1, '2026-12-26 09:44:25'),
(22, 3, 'Rank 2', 2, '2026-12-26 09:44:25'),
(23, 3, 'Rank 3', 3, '2026-12-26 09:44:25'),
(24, 3, 'Rank 4', 4, '2026-12-26 09:44:25'),
(25, 3, 'Rank 5', 5, '2026-12-26 09:44:25'),
(26, 3, 'Rank 6', 6, '2026-12-26 09:44:25'),
(27, 3, 'Rank 7', 7, '2026-12-26 09:44:25'),
(28, 3, 'Rank 8', 8, '2026-12-26 09:44:25'),
(29, 3, 'Rank 9', 9, '2026-12-26 09:44:25'),
(30, 3, 'Rank 10', 10, '2026-12-26 09:44:25'),
(31, 4, 'Rank 1', 1, '2026-12-26 09:44:25'),
(32, 4, 'Rank 2', 2, '2026-12-26 09:44:25'),
(33, 4, 'Rank 3', 3, '2026-12-26 09:44:25'),
(34, 4, 'Rank 4', 4, '2026-12-26 09:44:25'),
(35, 4, 'Rank 5', 5, '2026-12-26 09:44:25'),
(36, 4, 'Rank 6', 6, '2026-12-26 09:44:25'),
(37, 4, 'Rank 7', 7, '2026-12-26 09:44:25'),
(38, 4, 'Rank 8', 8, '2026-12-26 09:44:25'),
(39, 4, 'Rank 9', 9, '2026-12-26 09:44:25'),
(40, 4, 'Rank 10', 10, '2026-12-26 09:44:25'),
(41, 5, 'Rank 1', 1, '2026-12-26 09:44:25'),
(42, 5, 'Rank 2', 2, '2026-12-26 09:44:25'),
(43, 5, 'Rank 3', 3, '2026-12-26 09:44:25'),
(44, 5, 'Rank 4', 4, '2026-12-26 09:44:25'),
(45, 5, 'Rank 5', 5, '2026-12-26 09:44:25'),
(46, 5, 'Rank 6', 6, '2026-12-26 09:44:25'),
(47, 5, 'Rank 7', 7, '2026-12-26 09:44:25'),
(48, 5, 'Rank 8', 8, '2026-12-26 09:44:25'),
(49, 5, 'Rank 9', 9, '2026-12-26 09:44:25'),
(50, 5, 'Rank 10', 10, '2026-12-26 09:44:25'),
(51, 6, 'Rank 1', 1, '2026-12-26 09:44:25'),
(52, 6, 'Rank 2', 2, '2026-12-26 09:44:25'),
(53, 6, 'Rank 3', 3, '2026-12-26 09:44:25'),
(54, 6, 'Rank 4', 4, '2026-12-26 09:44:25'),
(55, 6, 'Rank 5', 5, '2026-12-26 09:44:25'),
(56, 6, 'Rank 6', 6, '2026-12-26 09:44:25'),
(57, 6, 'Rank 7', 7, '2026-12-26 09:44:25'),
(58, 6, 'Rank 8', 8, '2026-12-26 09:44:25'),
(59, 6, 'Rank 9', 9, '2026-12-26 09:44:25'),
(60, 6, 'Rank 10', 10, '2026-12-26 09:44:25');

-- --------------------------------------------------------

--
-- Table structure for table `faction_points`
--

CREATE TABLE `faction_points` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `point_type` varchar(24) NOT NULL,
  `point_code` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `posa` float NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_points`
--

INSERT INTO `faction_points` (`id`, `faction_id`, `point_type`, `point_code`, `posx`, `posy`, `posz`, `posa`, `world`, `interior`, `created_at`) VALUES
(1, 1, 'gps', 0, 1554.71, -1675.72, 16.1953, 8.19908, 0, 0, '2026-12-24 19:14:54'),
(2, 3, 'gps', 0, 1184.55, -1323.8, 13.57, 0, 0, 0, '2026-12-24 19:14:54'),
(3, 2, 'gps', 0, 1481.16, -1771.32, 18.79, 0, 0, 0, '2026-12-24 19:14:54'),
(4, 4, 'gps', 0, 645.63, -1356.65, 13.56, 0, 0, 0, '2026-12-24 19:14:54'),
(5, 5, 'gps', 0, 333.95, -1809.59, 4.48, 0, 0, 0, '2026-12-24 19:14:54'),
(9, 1, 'service', 0, 246.78, 118.538, 1003.24, 352.871, 1500000001, 10, '2026-12-25 10:23:31'),
(10, 1, 'management', 0, 222.586, 108.269, 1003.22, 36.0502, 1500000001, 10, '2026-12-25 10:30:50'),
(15, 1, 'locker', 0, 261.743, 110.633, 1004.62, 102.685, 1500000001, 10, '2026-12-25 10:32:30'),
(23, 1, 'gun_table', 0, 226.314, 122.189, 999.047, 286.111, 1500000001, 10, '2026-12-25 16:26:28'),
(26, 1, 'public_service', 0, 246.78, 118.538, 1003.24, 352.871, 1500000001, 10, '2026-12-25 10:23:31'),
(27, 1, 'faction_service', 0, 246.78, 118.538, 1003.24, 352.871, 1500000001, 10, '2026-12-25 10:23:31');

-- --------------------------------------------------------

--
-- Table structure for table `faction_ranks`
--

CREATE TABLE `faction_ranks` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `rank_level` smallint(5) UNSIGNED NOT NULL,
  `rank_name` varchar(32) NOT NULL,
  `access_tier` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `permission_tier_id` bigint(20) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_ranks`
--

INSERT INTO `faction_ranks` (`id`, `faction_id`, `rank_level`, `rank_name`, `access_tier`, `permission_tier_id`) VALUES
(1, 1, 1, 'Internship', 1, 1),
(2, 2, 1, 'Trainee', 1, 11),
(3, 3, 1, 'Trainee', 1, 21),
(4, 4, 1, 'Trainee', 1, 31),
(5, 5, 1, 'Trainee', 1, 41),
(8, 1, 2, 'Police Officer I', 1, 2),
(9, 2, 2, 'Junior', 1, 12),
(10, 3, 2, 'Junior', 1, 22),
(11, 4, 2, 'Junior', 1, 32),
(12, 5, 2, 'Junior', 1, 42),
(15, 1, 3, 'Police Officer II', 1, 3),
(16, 2, 3, 'Senior', 1, 13),
(17, 3, 3, 'Senior', 1, 23),
(18, 4, 3, 'Senior', 1, 33),
(19, 5, 3, 'Senior', 1, 43),
(22, 1, 4, 'Police Officer III', 1, 4),
(23, 2, 4, 'Supervisor', 1, 14),
(24, 3, 4, 'Supervisor', 1, 24),
(25, 4, 4, 'Supervisor', 1, 34),
(26, 5, 4, 'Supervisor', 1, 44),
(29, 1, 5, 'Sergeant', 1, 5),
(30, 2, 5, 'Manager', 1, 15),
(31, 3, 5, 'Manager', 1, 25),
(32, 4, 5, 'Manager', 1, 35),
(33, 5, 5, 'Manager', 1, 45),
(36, 1, 6, 'Lieutenant', 1, 6),
(37, 2, 6, 'Director', 1, 16),
(38, 3, 6, 'Director', 1, 26),
(39, 4, 6, 'Director', 1, 36),
(40, 5, 6, 'Director', 1, 46),
(43, 1, 7, 'Captaint', 2, 7),
(44, 2, 7, 'Deputy Manager', 2, 17),
(45, 3, 7, 'Deputy Manager', 2, 27),
(46, 4, 7, 'Deputy Manager', 2, 37),
(47, 5, 7, 'Deputy Manager', 2, 47),
(50, 1, 8, 'Deputy Chief', 2, 8),
(51, 2, 8, 'Assistant Director', 2, 18),
(52, 3, 8, 'Assistant Director', 2, 28),
(53, 4, 8, 'Assistant Director', 2, 38),
(54, 5, 8, 'Assistant Director', 2, 48),
(57, 1, 9, 'Assistant of Chief', 2, 9),
(58, 2, 9, 'Deputy Chief', 2, 19),
(59, 3, 9, 'Deputy Chief', 2, 29),
(60, 4, 9, 'Deputy Chief', 2, 39),
(61, 5, 9, 'Deputy Chief', 2, 49),
(64, 1, 10, 'Chief of Police', 3, 10),
(65, 2, 10, 'Chief', 3, 20),
(66, 3, 10, 'Chief', 3, 30),
(67, 4, 10, 'Chief', 3, 40),
(68, 5, 10, 'Chief', 3, 50),
(71, 6, 1, 'Trainee', 1, 51),
(72, 6, 2, 'Junior', 1, 52),
(73, 6, 3, 'Senior', 1, 53),
(74, 6, 4, 'Supervisor', 1, 54),
(75, 6, 5, 'Manager', 1, 55),
(76, 6, 6, 'Director', 1, 56),
(77, 6, 7, 'Deputy Manager', 2, 57),
(78, 6, 8, 'Assistant Director', 2, 58),
(79, 6, 9, 'Deputy Chief', 2, 59),
(80, 6, 10, 'Chief', 3, 60);

-- --------------------------------------------------------

--
-- Table structure for table `faction_recipes`
--

CREATE TABLE `faction_recipes` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `recipe_key` varchar(48) NOT NULL,
  `output_item` varchar(48) NOT NULL,
  `component_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `material_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `marijuana_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `batch_size` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `cooldown_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_recipes`
--

INSERT INTO `faction_recipes` (`id`, `faction_id`, `recipe_key`, `output_item`, `component_cost`, `material_cost`, `marijuana_cost`, `batch_size`, `cooldown_seconds`) VALUES
(1, 1, '3', '3', 0, 0, 0, 1, 3600),
(2, 1, '24', '24', 0, 0, 0, 1, 3600),
(3, 1, '22', '22', 0, 0, 0, 1, 3600),
(4, 1, '29', '29', 0, 0, 0, 1, 3600),
(5, 1, '31', '31', 0, 0, 0, 1, 3600),
(6, 1, '34', '34', 0, 0, 0, 1, 3600),
(8, 3, 'MEDICINE', 'Medicine', 0, 0, 0, 5, 1),
(9, 3, 'ANTIDEPRESSANT', 'Antidepressant', 0, 0, 0, 5, 1),
(10, 3, 'BANDAGE', 'Bandage', 0, 0, 0, 5, 1),
(11, 6, '3', '3', 0, 0, 0, 1, 3600),
(12, 6, '24', '24', 0, 0, 0, 1, 3600),
(13, 6, '22', '22', 0, 0, 0, 1, 3600),
(14, 6, '29', '29', 0, 0, 0, 1, 3600),
(15, 6, '31', '31', 0, 0, 0, 1, 3600),
(16, 6, '34', '34', 0, 0, 0, 1, 3600);

-- --------------------------------------------------------

--
-- Table structure for table `faction_services`
--

CREATE TABLE `faction_services` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `service_code` varchar(40) NOT NULL,
  `service_name` varchar(64) NOT NULL,
  `price` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_services`
--

INSERT INTO `faction_services` (`id`, `faction_id`, `service_code`, `service_name`, `price`, `enabled`) VALUES
(1, 2, 'weapon_license', 'Weapon License', 0, 1),
(2, 2, 'driver_license', 'Basic Driver License', 0, 1),
(3, 2, 'truck_license', 'Commercial Driver License', 0, 1),
(4, 2, 'lumber_license', 'Lumber License', 0, 1),
(5, 2, 'criminal_clearance', 'Criminal Clearance Certificate', 0, 1),
(6, 2, 'vehicle_plate', 'Vehicle Plate', 0, 1),
(7, 2, 'health_certificate', 'Health Certificate', 0, 1),
(8, 2, 'medicine', 'Medicine', 0, 1),
(9, 2, 'antidepressant', 'Antidepressant', 0, 1),
(10, 2, 'bandage', 'Bandage', 0, 1),
(11, 2, 'public_salve', 'Public Salve', 0, 1),
(12, 2, 'arch_id_card', 'Arch ID Card', 0, 1),
(13, 2, 'property_purchase', 'Government Property Purchase', 0, 1),
(14, 2, 'restaurant_food', 'Restaurant Food', 0, 1),
(15, 2, 'news_advertisement', 'News Advertisement', 0, 1),
(16, 3, 'import_marijuana', 'Import Marijuana', 0, 1);

-- --------------------------------------------------------

--
-- Table structure for table `faction_storage`
--

CREATE TABLE `faction_storage` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `item_type` varchar(32) NOT NULL,
  `item_key` varchar(48) NOT NULL,
  `quantity` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `unit_weight` decimal(12,3) NOT NULL DEFAULT 0.000,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Triggers `faction_storage`
--
DELIMITER $$
CREATE TRIGGER `faction_storage_catalog_ai` AFTER INSERT ON `faction_storage` FOR EACH ROW BEGIN
    IF NEW.item_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage_catalog
            (faction_id, item_type, item_key, item_model, display_name, enabled, source_table)
        VALUES
            (NEW.faction_id, NEW.item_type, NEW.item_key, 0, NEW.item_key, 1, 'AUTO')
        ON DUPLICATE KEY UPDATE
            enabled = IF(source_table = 'MANUAL', enabled, 1),
            source_table = IF(source_table = 'MANUAL', source_table, 'AUTO')$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `faction_storage_catalog_au` AFTER UPDATE ON `faction_storage` FOR EACH ROW BEGIN
    IF NEW.item_type NOT IN ('WEAPON', 'AMMO', 'ARMOR') THEN
        INSERT INTO faction_storage_catalog
            (faction_id, item_type, item_key, item_model, display_name, enabled, source_table)
        VALUES
            (NEW.faction_id, NEW.item_type, NEW.item_key, 0, NEW.item_key, 1, 'AUTO')
        ON DUPLICATE KEY UPDATE
            enabled = IF(source_table = 'MANUAL', enabled, 1),
            source_table = IF(source_table = 'MANUAL', source_table, 'AUTO')$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `faction_storage_catalog`
--

CREATE TABLE `faction_storage_catalog` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `item_type` varchar(32) NOT NULL,
  `item_key` varchar(48) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `display_name` varchar(48) NOT NULL DEFAULT '',
  `enabled` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `source_table` varchar(16) NOT NULL DEFAULT 'MANUAL',
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_storage_items`
--

CREATE TABLE `faction_storage_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_tier_permissions`
--

CREATE TABLE `faction_tier_permissions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tier_id` bigint(20) UNSIGNED NOT NULL,
  `permission_key` varchar(48) NOT NULL,
  `permission_state` tinyint(4) NOT NULL DEFAULT -1 COMMENT '-1 deny, 0 conditional, 1 allow',
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

--
-- Dumping data for table `faction_tier_permissions`
--

INSERT INTO `faction_tier_permissions` (`id`, `tier_id`, `permission_key`, `permission_state`, `updated_at`) VALUES
(1, 1, 'finance.manage', -1, '2026-12-26 09:44:25'),
(2, 1, 'locker.access', 1, '2026-12-26 09:44:25'),
(3, 1, 'locker.armor', 1, '2026-12-26 09:44:25'),
(4, 1, 'locker.duty', 1, '2026-12-26 09:44:25'),
(5, 1, 'locker.items', 1, '2026-12-26 09:44:25'),
(6, 1, 'locker.manage', -1, '2026-12-26 09:44:25'),
(7, 1, 'locker.medical', 1, '2026-12-26 09:44:25'),
(8, 1, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(9, 1, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(10, 1, 'logs.view', -1, '2026-12-26 09:44:25'),
(11, 1, 'management.access', -1, '2026-12-26 09:44:25'),
(12, 1, 'member.manage', -1, '2026-12-26 09:44:25'),
(13, 1, 'rank.manage', -1, '2026-12-26 09:44:25'),
(14, 1, 'service.manage', -1, '2026-12-26 09:44:25'),
(15, 1, 'service.staff', 1, '2026-12-26 09:44:25'),
(16, 1, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(17, 1, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(18, 1, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(19, 11, 'finance.manage', -1, '2026-12-26 09:44:25'),
(20, 11, 'locker.access', 1, '2026-12-26 09:44:25'),
(21, 11, 'locker.armor', 1, '2026-12-26 09:44:25'),
(22, 11, 'locker.duty', 1, '2026-12-26 09:44:25'),
(23, 11, 'locker.items', 1, '2026-12-26 09:44:25'),
(24, 11, 'locker.manage', -1, '2026-12-26 09:44:25'),
(25, 11, 'locker.medical', 1, '2026-12-26 09:44:25'),
(26, 11, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(27, 11, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(28, 11, 'logs.view', -1, '2026-12-26 09:44:25'),
(29, 11, 'management.access', -1, '2026-12-26 09:44:25'),
(30, 11, 'member.manage', -1, '2026-12-26 09:44:25'),
(31, 11, 'rank.manage', -1, '2026-12-26 09:44:25'),
(32, 11, 'service.manage', -1, '2026-12-26 09:44:25'),
(33, 11, 'service.staff', 1, '2026-12-26 09:44:25'),
(34, 11, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(35, 11, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(36, 11, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(37, 21, 'finance.manage', -1, '2026-12-26 09:44:25'),
(38, 21, 'locker.access', 1, '2026-12-26 09:44:25'),
(39, 21, 'locker.armor', 1, '2026-12-26 09:44:25'),
(40, 21, 'locker.duty', 1, '2026-12-26 09:44:25'),
(41, 21, 'locker.items', 1, '2026-12-26 09:44:25'),
(42, 21, 'locker.manage', -1, '2026-12-26 09:44:25'),
(43, 21, 'locker.medical', 1, '2026-12-26 09:44:25'),
(44, 21, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(45, 21, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(46, 21, 'logs.view', -1, '2026-12-26 09:44:25'),
(47, 21, 'management.access', -1, '2026-12-26 09:44:25'),
(48, 21, 'member.manage', -1, '2026-12-26 09:44:25'),
(49, 21, 'rank.manage', -1, '2026-12-26 09:44:25'),
(50, 21, 'service.manage', -1, '2026-12-26 09:44:25'),
(51, 21, 'service.staff', 1, '2026-12-26 09:44:25'),
(52, 21, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(53, 21, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(54, 21, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(55, 31, 'finance.manage', -1, '2026-12-26 09:44:25'),
(56, 31, 'locker.access', 1, '2026-12-26 09:44:25'),
(57, 31, 'locker.armor', 1, '2026-12-26 09:44:25'),
(58, 31, 'locker.duty', 1, '2026-12-26 09:44:25'),
(59, 31, 'locker.items', 1, '2026-12-26 09:44:25'),
(60, 31, 'locker.manage', -1, '2026-12-26 09:44:25'),
(61, 31, 'locker.medical', 1, '2026-12-26 09:44:25'),
(62, 31, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(63, 31, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(64, 31, 'logs.view', -1, '2026-12-26 09:44:25'),
(65, 31, 'management.access', -1, '2026-12-26 09:44:25'),
(66, 31, 'member.manage', -1, '2026-12-26 09:44:25'),
(67, 31, 'rank.manage', -1, '2026-12-26 09:44:25'),
(68, 31, 'service.manage', -1, '2026-12-26 09:44:25'),
(69, 31, 'service.staff', 1, '2026-12-26 09:44:25'),
(70, 31, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(71, 31, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(72, 31, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(73, 41, 'finance.manage', -1, '2026-12-26 09:44:25'),
(74, 41, 'locker.access', 1, '2026-12-26 09:44:25'),
(75, 41, 'locker.armor', 1, '2026-12-26 09:44:25'),
(76, 41, 'locker.duty', 1, '2026-12-26 09:44:25'),
(77, 41, 'locker.items', 1, '2026-12-26 09:44:25'),
(78, 41, 'locker.manage', -1, '2026-12-26 09:44:25'),
(79, 41, 'locker.medical', 1, '2026-12-26 09:44:25'),
(80, 41, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(81, 41, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(82, 41, 'logs.view', -1, '2026-12-26 09:44:25'),
(83, 41, 'management.access', -1, '2026-12-26 09:44:25'),
(84, 41, 'member.manage', -1, '2026-12-26 09:44:25'),
(85, 41, 'rank.manage', -1, '2026-12-26 09:44:25'),
(86, 41, 'service.manage', -1, '2026-12-26 09:44:25'),
(87, 41, 'service.staff', 1, '2026-12-26 09:44:25'),
(88, 41, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(89, 41, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(90, 41, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(91, 2, 'finance.manage', -1, '2026-12-26 09:44:25'),
(92, 2, 'locker.access', 1, '2026-12-26 09:44:25'),
(93, 2, 'locker.armor', 1, '2026-12-26 09:44:25'),
(94, 2, 'locker.duty', 1, '2026-12-26 09:44:25'),
(95, 2, 'locker.items', 1, '2026-12-26 09:44:25'),
(96, 2, 'locker.manage', -1, '2026-12-26 09:44:25'),
(97, 2, 'locker.medical', 1, '2026-12-26 09:44:25'),
(98, 2, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(99, 2, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(100, 2, 'logs.view', -1, '2026-12-26 09:44:25'),
(101, 2, 'management.access', -1, '2026-12-26 09:44:25'),
(102, 2, 'member.manage', -1, '2026-12-26 09:44:25'),
(103, 2, 'rank.manage', -1, '2026-12-26 09:44:25'),
(104, 2, 'service.manage', -1, '2026-12-26 09:44:25'),
(105, 2, 'service.staff', 1, '2026-12-26 09:44:25'),
(106, 2, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(107, 2, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(108, 2, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(109, 12, 'finance.manage', -1, '2026-12-26 09:44:25'),
(110, 12, 'locker.access', 1, '2026-12-26 09:44:25'),
(111, 12, 'locker.armor', 1, '2026-12-26 09:44:25'),
(112, 12, 'locker.duty', 1, '2026-12-26 09:44:25'),
(113, 12, 'locker.items', 1, '2026-12-26 09:44:25'),
(114, 12, 'locker.manage', -1, '2026-12-26 09:44:25'),
(115, 12, 'locker.medical', 1, '2026-12-26 09:44:25'),
(116, 12, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(117, 12, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(118, 12, 'logs.view', -1, '2026-12-26 09:44:25'),
(119, 12, 'management.access', -1, '2026-12-26 09:44:25'),
(120, 12, 'member.manage', -1, '2026-12-26 09:44:25'),
(121, 12, 'rank.manage', -1, '2026-12-26 09:44:25'),
(122, 12, 'service.manage', -1, '2026-12-26 09:44:25'),
(123, 12, 'service.staff', 1, '2026-12-26 09:44:25'),
(124, 12, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(125, 12, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(126, 12, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(127, 22, 'finance.manage', -1, '2026-12-26 09:44:25'),
(128, 22, 'locker.access', 1, '2026-12-26 09:44:25'),
(129, 22, 'locker.armor', 1, '2026-12-26 09:44:25'),
(130, 22, 'locker.duty', 1, '2026-12-26 09:44:25'),
(131, 22, 'locker.items', 1, '2026-12-26 09:44:25'),
(132, 22, 'locker.manage', -1, '2026-12-26 09:44:25'),
(133, 22, 'locker.medical', 1, '2026-12-26 09:44:25'),
(134, 22, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(135, 22, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(136, 22, 'logs.view', -1, '2026-12-26 09:44:25'),
(137, 22, 'management.access', -1, '2026-12-26 09:44:25'),
(138, 22, 'member.manage', -1, '2026-12-26 09:44:25'),
(139, 22, 'rank.manage', -1, '2026-12-26 09:44:25'),
(140, 22, 'service.manage', -1, '2026-12-26 09:44:25'),
(141, 22, 'service.staff', 1, '2026-12-26 09:44:25'),
(142, 22, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(143, 22, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(144, 22, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(145, 32, 'finance.manage', -1, '2026-12-26 09:44:25'),
(146, 32, 'locker.access', 1, '2026-12-26 09:44:25'),
(147, 32, 'locker.armor', 1, '2026-12-26 09:44:25'),
(148, 32, 'locker.duty', 1, '2026-12-26 09:44:25'),
(149, 32, 'locker.items', 1, '2026-12-26 09:44:25'),
(150, 32, 'locker.manage', -1, '2026-12-26 09:44:25'),
(151, 32, 'locker.medical', 1, '2026-12-26 09:44:25'),
(152, 32, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(153, 32, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(154, 32, 'logs.view', -1, '2026-12-26 09:44:25'),
(155, 32, 'management.access', -1, '2026-12-26 09:44:25'),
(156, 32, 'member.manage', -1, '2026-12-26 09:44:25'),
(157, 32, 'rank.manage', -1, '2026-12-26 09:44:25'),
(158, 32, 'service.manage', -1, '2026-12-26 09:44:25'),
(159, 32, 'service.staff', 1, '2026-12-26 09:44:25'),
(160, 32, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(161, 32, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(162, 32, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(163, 42, 'finance.manage', -1, '2026-12-26 09:44:25'),
(164, 42, 'locker.access', 1, '2026-12-26 09:44:25'),
(165, 42, 'locker.armor', 1, '2026-12-26 09:44:25'),
(166, 42, 'locker.duty', 1, '2026-12-26 09:44:25'),
(167, 42, 'locker.items', 1, '2026-12-26 09:44:25'),
(168, 42, 'locker.manage', -1, '2026-12-26 09:44:25'),
(169, 42, 'locker.medical', 1, '2026-12-26 09:44:25'),
(170, 42, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(171, 42, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(172, 42, 'logs.view', -1, '2026-12-26 09:44:25'),
(173, 42, 'management.access', -1, '2026-12-26 09:44:25'),
(174, 42, 'member.manage', -1, '2026-12-26 09:44:25'),
(175, 42, 'rank.manage', -1, '2026-12-26 09:44:25'),
(176, 42, 'service.manage', -1, '2026-12-26 09:44:25'),
(177, 42, 'service.staff', 1, '2026-12-26 09:44:25'),
(178, 42, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(179, 42, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(180, 42, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(181, 3, 'finance.manage', -1, '2026-12-26 09:44:25'),
(182, 3, 'locker.access', 1, '2026-12-26 09:44:25'),
(183, 3, 'locker.armor', 1, '2026-12-26 09:44:25'),
(184, 3, 'locker.duty', 1, '2026-12-26 09:44:25'),
(185, 3, 'locker.items', 1, '2026-12-26 09:44:25'),
(186, 3, 'locker.manage', -1, '2026-12-26 09:44:25'),
(187, 3, 'locker.medical', 1, '2026-12-26 09:44:25'),
(188, 3, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(189, 3, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(190, 3, 'logs.view', -1, '2026-12-26 09:44:25'),
(191, 3, 'management.access', -1, '2026-12-26 09:44:25'),
(192, 3, 'member.manage', -1, '2026-12-26 09:44:25'),
(193, 3, 'rank.manage', -1, '2026-12-26 09:44:25'),
(194, 3, 'service.manage', -1, '2026-12-26 09:44:25'),
(195, 3, 'service.staff', 1, '2026-12-26 09:44:25'),
(196, 3, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(197, 3, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(198, 3, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(199, 13, 'finance.manage', -1, '2026-12-26 09:44:25'),
(200, 13, 'locker.access', 1, '2026-12-26 09:44:25'),
(201, 13, 'locker.armor', 1, '2026-12-26 09:44:25'),
(202, 13, 'locker.duty', 1, '2026-12-26 09:44:25'),
(203, 13, 'locker.items', 1, '2026-12-26 09:44:25'),
(204, 13, 'locker.manage', -1, '2026-12-26 09:44:25'),
(205, 13, 'locker.medical', 1, '2026-12-26 09:44:25'),
(206, 13, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(207, 13, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(208, 13, 'logs.view', -1, '2026-12-26 09:44:25'),
(209, 13, 'management.access', -1, '2026-12-26 09:44:25'),
(210, 13, 'member.manage', -1, '2026-12-26 09:44:25'),
(211, 13, 'rank.manage', -1, '2026-12-26 09:44:25'),
(212, 13, 'service.manage', -1, '2026-12-26 09:44:25'),
(213, 13, 'service.staff', 1, '2026-12-26 09:44:25'),
(214, 13, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(215, 13, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(216, 13, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(217, 23, 'finance.manage', -1, '2026-12-26 09:44:25'),
(218, 23, 'locker.access', 1, '2026-12-26 09:44:25'),
(219, 23, 'locker.armor', 1, '2026-12-26 09:44:25'),
(220, 23, 'locker.duty', 1, '2026-12-26 09:44:25'),
(221, 23, 'locker.items', 1, '2026-12-26 09:44:25'),
(222, 23, 'locker.manage', -1, '2026-12-26 09:44:25'),
(223, 23, 'locker.medical', 1, '2026-12-26 09:44:25'),
(224, 23, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(225, 23, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(226, 23, 'logs.view', -1, '2026-12-26 09:44:25'),
(227, 23, 'management.access', -1, '2026-12-26 09:44:25'),
(228, 23, 'member.manage', -1, '2026-12-26 09:44:25'),
(229, 23, 'rank.manage', -1, '2026-12-26 09:44:25'),
(230, 23, 'service.manage', -1, '2026-12-26 09:44:25'),
(231, 23, 'service.staff', 1, '2026-12-26 09:44:25'),
(232, 23, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(233, 23, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(234, 23, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(235, 33, 'finance.manage', -1, '2026-12-26 09:44:25'),
(236, 33, 'locker.access', 1, '2026-12-26 09:44:25'),
(237, 33, 'locker.armor', 1, '2026-12-26 09:44:25'),
(238, 33, 'locker.duty', 1, '2026-12-26 09:44:25'),
(239, 33, 'locker.items', 1, '2026-12-26 09:44:25'),
(240, 33, 'locker.manage', -1, '2026-12-26 09:44:25'),
(241, 33, 'locker.medical', 1, '2026-12-26 09:44:25'),
(242, 33, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(243, 33, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(244, 33, 'logs.view', -1, '2026-12-26 09:44:25'),
(245, 33, 'management.access', -1, '2026-12-26 09:44:25'),
(246, 33, 'member.manage', -1, '2026-12-26 09:44:25'),
(247, 33, 'rank.manage', -1, '2026-12-26 09:44:25'),
(248, 33, 'service.manage', -1, '2026-12-26 09:44:25'),
(249, 33, 'service.staff', 1, '2026-12-26 09:44:25'),
(250, 33, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(251, 33, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(252, 33, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(253, 43, 'finance.manage', -1, '2026-12-26 09:44:25'),
(254, 43, 'locker.access', 1, '2026-12-26 09:44:25'),
(255, 43, 'locker.armor', 1, '2026-12-26 09:44:25'),
(256, 43, 'locker.duty', 1, '2026-12-26 09:44:25'),
(257, 43, 'locker.items', 1, '2026-12-26 09:44:25'),
(258, 43, 'locker.manage', -1, '2026-12-26 09:44:25'),
(259, 43, 'locker.medical', 1, '2026-12-26 09:44:25'),
(260, 43, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(261, 43, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(262, 43, 'logs.view', -1, '2026-12-26 09:44:25'),
(263, 43, 'management.access', -1, '2026-12-26 09:44:25'),
(264, 43, 'member.manage', -1, '2026-12-26 09:44:25'),
(265, 43, 'rank.manage', -1, '2026-12-26 09:44:25'),
(266, 43, 'service.manage', -1, '2026-12-26 09:44:25'),
(267, 43, 'service.staff', 1, '2026-12-26 09:44:25'),
(268, 43, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(269, 43, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(270, 43, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(271, 4, 'finance.manage', -1, '2026-12-26 09:44:25'),
(272, 4, 'locker.access', 1, '2026-12-26 09:44:25'),
(273, 4, 'locker.armor', 1, '2026-12-26 09:44:25'),
(274, 4, 'locker.duty', 1, '2026-12-26 09:44:25'),
(275, 4, 'locker.items', 1, '2026-12-26 09:44:25'),
(276, 4, 'locker.manage', -1, '2026-12-26 09:44:25'),
(277, 4, 'locker.medical', 1, '2026-12-26 09:44:25'),
(278, 4, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(279, 4, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(280, 4, 'logs.view', -1, '2026-12-26 09:44:25'),
(281, 4, 'management.access', -1, '2026-12-26 09:44:25'),
(282, 4, 'member.manage', -1, '2026-12-26 09:44:25'),
(283, 4, 'rank.manage', -1, '2026-12-26 09:44:25'),
(284, 4, 'service.manage', -1, '2026-12-26 09:44:25'),
(285, 4, 'service.staff', 1, '2026-12-26 09:44:25'),
(286, 4, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(287, 4, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(288, 4, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(289, 14, 'finance.manage', -1, '2026-12-26 09:44:25'),
(290, 14, 'locker.access', 1, '2026-12-26 09:44:25'),
(291, 14, 'locker.armor', 1, '2026-12-26 09:44:25'),
(292, 14, 'locker.duty', 1, '2026-12-26 09:44:25'),
(293, 14, 'locker.items', 1, '2026-12-26 09:44:25'),
(294, 14, 'locker.manage', -1, '2026-12-26 09:44:25'),
(295, 14, 'locker.medical', 1, '2026-12-26 09:44:25'),
(296, 14, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(297, 14, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(298, 14, 'logs.view', -1, '2026-12-26 09:44:25'),
(299, 14, 'management.access', -1, '2026-12-26 09:44:25'),
(300, 14, 'member.manage', -1, '2026-12-26 09:44:25'),
(301, 14, 'rank.manage', -1, '2026-12-26 09:44:25'),
(302, 14, 'service.manage', -1, '2026-12-26 09:44:25'),
(303, 14, 'service.staff', 1, '2026-12-26 09:44:25'),
(304, 14, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(305, 14, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(306, 14, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(307, 24, 'finance.manage', -1, '2026-12-26 09:44:25'),
(308, 24, 'locker.access', 1, '2026-12-26 09:44:25'),
(309, 24, 'locker.armor', 1, '2026-12-26 09:44:25'),
(310, 24, 'locker.duty', 1, '2026-12-26 09:44:25'),
(311, 24, 'locker.items', 1, '2026-12-26 09:44:25'),
(312, 24, 'locker.manage', -1, '2026-12-26 09:44:25'),
(313, 24, 'locker.medical', 1, '2026-12-26 09:44:25'),
(314, 24, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(315, 24, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(316, 24, 'logs.view', -1, '2026-12-26 09:44:25'),
(317, 24, 'management.access', -1, '2026-12-26 09:44:25'),
(318, 24, 'member.manage', -1, '2026-12-26 09:44:25'),
(319, 24, 'rank.manage', -1, '2026-12-26 09:44:25'),
(320, 24, 'service.manage', -1, '2026-12-26 09:44:25'),
(321, 24, 'service.staff', 1, '2026-12-26 09:44:25'),
(322, 24, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(323, 24, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(324, 24, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(325, 34, 'finance.manage', -1, '2026-12-26 09:44:25'),
(326, 34, 'locker.access', 1, '2026-12-26 09:44:25'),
(327, 34, 'locker.armor', 1, '2026-12-26 09:44:25'),
(328, 34, 'locker.duty', 1, '2026-12-26 09:44:25'),
(329, 34, 'locker.items', 1, '2026-12-26 09:44:25'),
(330, 34, 'locker.manage', -1, '2026-12-26 09:44:25'),
(331, 34, 'locker.medical', 1, '2026-12-26 09:44:25'),
(332, 34, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(333, 34, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(334, 34, 'logs.view', -1, '2026-12-26 09:44:25'),
(335, 34, 'management.access', -1, '2026-12-26 09:44:25'),
(336, 34, 'member.manage', -1, '2026-12-26 09:44:25'),
(337, 34, 'rank.manage', -1, '2026-12-26 09:44:25'),
(338, 34, 'service.manage', -1, '2026-12-26 09:44:25'),
(339, 34, 'service.staff', 1, '2026-12-26 09:44:25'),
(340, 34, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(341, 34, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(342, 34, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(343, 44, 'finance.manage', -1, '2026-12-26 09:44:25'),
(344, 44, 'locker.access', 1, '2026-12-26 09:44:25'),
(345, 44, 'locker.armor', 1, '2026-12-26 09:44:25'),
(346, 44, 'locker.duty', 1, '2026-12-26 09:44:25'),
(347, 44, 'locker.items', 1, '2026-12-26 09:44:25'),
(348, 44, 'locker.manage', -1, '2026-12-26 09:44:25'),
(349, 44, 'locker.medical', 1, '2026-12-26 09:44:25'),
(350, 44, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(351, 44, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(352, 44, 'logs.view', -1, '2026-12-26 09:44:25'),
(353, 44, 'management.access', -1, '2026-12-26 09:44:25'),
(354, 44, 'member.manage', -1, '2026-12-26 09:44:25'),
(355, 44, 'rank.manage', -1, '2026-12-26 09:44:25'),
(356, 44, 'service.manage', -1, '2026-12-26 09:44:25'),
(357, 44, 'service.staff', 1, '2026-12-26 09:44:25'),
(358, 44, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(359, 44, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(360, 44, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(361, 5, 'finance.manage', -1, '2026-12-26 09:44:25'),
(362, 5, 'locker.access', 1, '2026-12-26 09:44:25'),
(363, 5, 'locker.armor', 1, '2026-12-26 09:44:25'),
(364, 5, 'locker.duty', 1, '2026-12-26 09:44:25'),
(365, 5, 'locker.items', 1, '2026-12-26 09:44:25'),
(366, 5, 'locker.manage', -1, '2026-12-26 09:44:25'),
(367, 5, 'locker.medical', 1, '2026-12-26 09:44:25'),
(368, 5, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(369, 5, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(370, 5, 'logs.view', -1, '2026-12-26 09:44:25'),
(371, 5, 'management.access', -1, '2026-12-26 09:44:25'),
(372, 5, 'member.manage', -1, '2026-12-26 09:44:25'),
(373, 5, 'rank.manage', -1, '2026-12-26 09:44:25'),
(374, 5, 'service.manage', -1, '2026-12-26 09:44:25'),
(375, 5, 'service.staff', 1, '2026-12-26 09:44:25'),
(376, 5, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(377, 5, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(378, 5, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(379, 15, 'finance.manage', -1, '2026-12-26 09:44:25'),
(380, 15, 'locker.access', 1, '2026-12-26 09:44:25'),
(381, 15, 'locker.armor', 1, '2026-12-26 09:44:25'),
(382, 15, 'locker.duty', 1, '2026-12-26 09:44:25'),
(383, 15, 'locker.items', 1, '2026-12-26 09:44:25'),
(384, 15, 'locker.manage', -1, '2026-12-26 09:44:25'),
(385, 15, 'locker.medical', 1, '2026-12-26 09:44:25'),
(386, 15, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(387, 15, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(388, 15, 'logs.view', -1, '2026-12-26 09:44:25'),
(389, 15, 'management.access', -1, '2026-12-26 09:44:25'),
(390, 15, 'member.manage', -1, '2026-12-26 09:44:25'),
(391, 15, 'rank.manage', -1, '2026-12-26 09:44:25'),
(392, 15, 'service.manage', -1, '2026-12-26 09:44:25'),
(393, 15, 'service.staff', 1, '2026-12-26 09:44:25'),
(394, 15, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(395, 15, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(396, 15, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(397, 25, 'finance.manage', -1, '2026-12-26 09:44:25'),
(398, 25, 'locker.access', 1, '2026-12-26 09:44:25'),
(399, 25, 'locker.armor', 1, '2026-12-26 09:44:25'),
(400, 25, 'locker.duty', 1, '2026-12-26 09:44:25'),
(401, 25, 'locker.items', 1, '2026-12-26 09:44:25'),
(402, 25, 'locker.manage', -1, '2026-12-26 09:44:25'),
(403, 25, 'locker.medical', 1, '2026-12-26 09:44:25'),
(404, 25, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(405, 25, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(406, 25, 'logs.view', -1, '2026-12-26 09:44:25'),
(407, 25, 'management.access', -1, '2026-12-26 09:44:25'),
(408, 25, 'member.manage', -1, '2026-12-26 09:44:25'),
(409, 25, 'rank.manage', -1, '2026-12-26 09:44:25'),
(410, 25, 'service.manage', -1, '2026-12-26 09:44:25'),
(411, 25, 'service.staff', 1, '2026-12-26 09:44:25'),
(412, 25, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(413, 25, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(414, 25, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(415, 35, 'finance.manage', -1, '2026-12-26 09:44:25'),
(416, 35, 'locker.access', 1, '2026-12-26 09:44:25'),
(417, 35, 'locker.armor', 1, '2026-12-26 09:44:25'),
(418, 35, 'locker.duty', 1, '2026-12-26 09:44:25'),
(419, 35, 'locker.items', 1, '2026-12-26 09:44:25'),
(420, 35, 'locker.manage', -1, '2026-12-26 09:44:25'),
(421, 35, 'locker.medical', 1, '2026-12-26 09:44:25'),
(422, 35, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(423, 35, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(424, 35, 'logs.view', -1, '2026-12-26 09:44:25'),
(425, 35, 'management.access', -1, '2026-12-26 09:44:25'),
(426, 35, 'member.manage', -1, '2026-12-26 09:44:25'),
(427, 35, 'rank.manage', -1, '2026-12-26 09:44:25'),
(428, 35, 'service.manage', -1, '2026-12-26 09:44:25'),
(429, 35, 'service.staff', 1, '2026-12-26 09:44:25'),
(430, 35, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(431, 35, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(432, 35, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(433, 45, 'finance.manage', -1, '2026-12-26 09:44:25'),
(434, 45, 'locker.access', 1, '2026-12-26 09:44:25'),
(435, 45, 'locker.armor', 1, '2026-12-26 09:44:25'),
(436, 45, 'locker.duty', 1, '2026-12-26 09:44:25'),
(437, 45, 'locker.items', 1, '2026-12-26 09:44:25'),
(438, 45, 'locker.manage', -1, '2026-12-26 09:44:25'),
(439, 45, 'locker.medical', 1, '2026-12-26 09:44:25'),
(440, 45, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(441, 45, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(442, 45, 'logs.view', -1, '2026-12-26 09:44:25'),
(443, 45, 'management.access', -1, '2026-12-26 09:44:25'),
(444, 45, 'member.manage', -1, '2026-12-26 09:44:25'),
(445, 45, 'rank.manage', -1, '2026-12-26 09:44:25'),
(446, 45, 'service.manage', -1, '2026-12-26 09:44:25'),
(447, 45, 'service.staff', 1, '2026-12-26 09:44:25'),
(448, 45, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(449, 45, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(450, 45, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(451, 6, 'finance.manage', -1, '2026-12-26 09:44:25'),
(452, 6, 'locker.access', 1, '2026-12-26 09:44:25'),
(453, 6, 'locker.armor', 1, '2026-12-26 09:44:25'),
(454, 6, 'locker.duty', 1, '2026-12-26 09:44:25'),
(455, 6, 'locker.items', 1, '2026-12-26 09:44:25'),
(456, 6, 'locker.manage', -1, '2026-12-26 09:44:25'),
(457, 6, 'locker.medical', 1, '2026-12-26 09:44:25'),
(458, 6, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(459, 6, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(460, 6, 'logs.view', -1, '2026-12-26 09:44:25'),
(461, 6, 'management.access', -1, '2026-12-26 09:44:25'),
(462, 6, 'member.manage', -1, '2026-12-26 09:44:25'),
(463, 6, 'rank.manage', -1, '2026-12-26 09:44:25'),
(464, 6, 'service.manage', -1, '2026-12-26 09:44:25'),
(465, 6, 'service.staff', 1, '2026-12-26 09:44:25'),
(466, 6, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(467, 6, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(468, 6, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(469, 16, 'finance.manage', -1, '2026-12-26 09:44:25'),
(470, 16, 'locker.access', 1, '2026-12-26 09:44:25'),
(471, 16, 'locker.armor', 1, '2026-12-26 09:44:25'),
(472, 16, 'locker.duty', 1, '2026-12-26 09:44:25'),
(473, 16, 'locker.items', 1, '2026-12-26 09:44:25'),
(474, 16, 'locker.manage', -1, '2026-12-26 09:44:25'),
(475, 16, 'locker.medical', 1, '2026-12-26 09:44:25'),
(476, 16, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(477, 16, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(478, 16, 'logs.view', -1, '2026-12-26 09:44:25'),
(479, 16, 'management.access', -1, '2026-12-26 09:44:25'),
(480, 16, 'member.manage', -1, '2026-12-26 09:44:25'),
(481, 16, 'rank.manage', -1, '2026-12-26 09:44:25'),
(482, 16, 'service.manage', -1, '2026-12-26 09:44:25'),
(483, 16, 'service.staff', 1, '2026-12-26 09:44:25'),
(484, 16, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(485, 16, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(486, 16, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(487, 26, 'finance.manage', -1, '2026-12-26 09:44:25'),
(488, 26, 'locker.access', 1, '2026-12-26 09:44:25'),
(489, 26, 'locker.armor', 1, '2026-12-26 09:44:25'),
(490, 26, 'locker.duty', 1, '2026-12-26 09:44:25'),
(491, 26, 'locker.items', 1, '2026-12-26 09:44:25'),
(492, 26, 'locker.manage', -1, '2026-12-26 09:44:25'),
(493, 26, 'locker.medical', 1, '2026-12-26 09:44:25'),
(494, 26, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(495, 26, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(496, 26, 'logs.view', -1, '2026-12-26 09:44:25'),
(497, 26, 'management.access', -1, '2026-12-26 09:44:25'),
(498, 26, 'member.manage', -1, '2026-12-26 09:44:25'),
(499, 26, 'rank.manage', -1, '2026-12-26 09:44:25'),
(500, 26, 'service.manage', -1, '2026-12-26 09:44:25'),
(501, 26, 'service.staff', 1, '2026-12-26 09:44:25'),
(502, 26, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(503, 26, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(504, 26, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(505, 36, 'finance.manage', -1, '2026-12-26 09:44:25'),
(506, 36, 'locker.access', 1, '2026-12-26 09:44:25'),
(507, 36, 'locker.armor', 1, '2026-12-26 09:44:25'),
(508, 36, 'locker.duty', 1, '2026-12-26 09:44:25'),
(509, 36, 'locker.items', 1, '2026-12-26 09:44:25'),
(510, 36, 'locker.manage', -1, '2026-12-26 09:44:25'),
(511, 36, 'locker.medical', 1, '2026-12-26 09:44:25'),
(512, 36, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(513, 36, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(514, 36, 'logs.view', -1, '2026-12-26 09:44:25'),
(515, 36, 'management.access', -1, '2026-12-26 09:44:25'),
(516, 36, 'member.manage', -1, '2026-12-26 09:44:25'),
(517, 36, 'rank.manage', -1, '2026-12-26 09:44:25'),
(518, 36, 'service.manage', -1, '2026-12-26 09:44:25'),
(519, 36, 'service.staff', 1, '2026-12-26 09:44:25'),
(520, 36, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(521, 36, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(522, 36, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(523, 46, 'finance.manage', -1, '2026-12-26 09:44:25'),
(524, 46, 'locker.access', 1, '2026-12-26 09:44:25'),
(525, 46, 'locker.armor', 1, '2026-12-26 09:44:25'),
(526, 46, 'locker.duty', 1, '2026-12-26 09:44:25'),
(527, 46, 'locker.items', 1, '2026-12-26 09:44:25'),
(528, 46, 'locker.manage', -1, '2026-12-26 09:44:25'),
(529, 46, 'locker.medical', 1, '2026-12-26 09:44:25'),
(530, 46, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(531, 46, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(532, 46, 'logs.view', -1, '2026-12-26 09:44:25'),
(533, 46, 'management.access', -1, '2026-12-26 09:44:25'),
(534, 46, 'member.manage', -1, '2026-12-26 09:44:25'),
(535, 46, 'rank.manage', -1, '2026-12-26 09:44:25'),
(536, 46, 'service.manage', -1, '2026-12-26 09:44:25'),
(537, 46, 'service.staff', 1, '2026-12-26 09:44:25'),
(538, 46, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(539, 46, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(540, 46, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(541, 7, 'finance.manage', -1, '2026-12-26 09:44:25'),
(542, 7, 'locker.access', 1, '2026-12-26 09:44:25'),
(543, 7, 'locker.armor', 1, '2026-12-26 09:44:25'),
(544, 7, 'locker.duty', 1, '2026-12-26 09:44:25'),
(545, 7, 'locker.items', 1, '2026-12-26 09:44:25'),
(546, 7, 'locker.manage', -1, '2026-12-26 09:44:25'),
(547, 7, 'locker.medical', 1, '2026-12-26 09:44:25'),
(548, 7, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(549, 7, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(550, 7, 'logs.view', -1, '2026-12-26 09:44:25'),
(551, 7, 'management.access', -1, '2026-12-26 09:44:25'),
(552, 7, 'member.manage', -1, '2026-12-26 09:44:25'),
(553, 7, 'rank.manage', -1, '2026-12-26 09:44:25'),
(554, 7, 'service.manage', -1, '2026-12-26 09:44:25'),
(555, 7, 'service.staff', 1, '2026-12-26 09:44:25'),
(556, 7, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(557, 7, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(558, 7, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(559, 17, 'finance.manage', -1, '2026-12-26 09:44:25'),
(560, 17, 'locker.access', 1, '2026-12-26 09:44:25'),
(561, 17, 'locker.armor', 1, '2026-12-26 09:44:25'),
(562, 17, 'locker.duty', 1, '2026-12-26 09:44:25'),
(563, 17, 'locker.items', 1, '2026-12-26 09:44:25'),
(564, 17, 'locker.manage', -1, '2026-12-26 09:44:25'),
(565, 17, 'locker.medical', 1, '2026-12-26 09:44:25'),
(566, 17, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(567, 17, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(568, 17, 'logs.view', -1, '2026-12-26 09:44:25'),
(569, 17, 'management.access', -1, '2026-12-26 09:44:25'),
(570, 17, 'member.manage', -1, '2026-12-26 09:44:25'),
(571, 17, 'rank.manage', -1, '2026-12-26 09:44:25'),
(572, 17, 'service.manage', -1, '2026-12-26 09:44:25'),
(573, 17, 'service.staff', 1, '2026-12-26 09:44:25'),
(574, 17, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(575, 17, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(576, 17, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(577, 27, 'finance.manage', -1, '2026-12-26 09:44:25'),
(578, 27, 'locker.access', 1, '2026-12-26 09:44:25'),
(579, 27, 'locker.armor', 1, '2026-12-26 09:44:25'),
(580, 27, 'locker.duty', 1, '2026-12-26 09:44:25'),
(581, 27, 'locker.items', 1, '2026-12-26 09:44:25'),
(582, 27, 'locker.manage', -1, '2026-12-26 09:44:25'),
(583, 27, 'locker.medical', 1, '2026-12-26 09:44:25'),
(584, 27, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(585, 27, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(586, 27, 'logs.view', -1, '2026-12-26 09:44:25'),
(587, 27, 'management.access', -1, '2026-12-26 09:44:25'),
(588, 27, 'member.manage', -1, '2026-12-26 09:44:25'),
(589, 27, 'rank.manage', -1, '2026-12-26 09:44:25'),
(590, 27, 'service.manage', -1, '2026-12-26 09:44:25'),
(591, 27, 'service.staff', 1, '2026-12-26 09:44:25'),
(592, 27, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(593, 27, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(594, 27, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(595, 37, 'finance.manage', -1, '2026-12-26 09:44:25'),
(596, 37, 'locker.access', 1, '2026-12-26 09:44:25'),
(597, 37, 'locker.armor', 1, '2026-12-26 09:44:25'),
(598, 37, 'locker.duty', 1, '2026-12-26 09:44:25'),
(599, 37, 'locker.items', 1, '2026-12-26 09:44:25'),
(600, 37, 'locker.manage', -1, '2026-12-26 09:44:25'),
(601, 37, 'locker.medical', 1, '2026-12-26 09:44:25'),
(602, 37, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(603, 37, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(604, 37, 'logs.view', -1, '2026-12-26 09:44:25'),
(605, 37, 'management.access', -1, '2026-12-26 09:44:25'),
(606, 37, 'member.manage', -1, '2026-12-26 09:44:25'),
(607, 37, 'rank.manage', -1, '2026-12-26 09:44:25'),
(608, 37, 'service.manage', -1, '2026-12-26 09:44:25'),
(609, 37, 'service.staff', 1, '2026-12-26 09:44:25'),
(610, 37, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(611, 37, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(612, 37, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(613, 47, 'finance.manage', -1, '2026-12-26 09:44:25'),
(614, 47, 'locker.access', 1, '2026-12-26 09:44:25'),
(615, 47, 'locker.armor', 1, '2026-12-26 09:44:25'),
(616, 47, 'locker.duty', 1, '2026-12-26 09:44:25'),
(617, 47, 'locker.items', 1, '2026-12-26 09:44:25'),
(618, 47, 'locker.manage', -1, '2026-12-26 09:44:25'),
(619, 47, 'locker.medical', 1, '2026-12-26 09:44:25'),
(620, 47, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(621, 47, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(622, 47, 'logs.view', -1, '2026-12-26 09:44:25'),
(623, 47, 'management.access', -1, '2026-12-26 09:44:25'),
(624, 47, 'member.manage', -1, '2026-12-26 09:44:25'),
(625, 47, 'rank.manage', -1, '2026-12-26 09:44:25'),
(626, 47, 'service.manage', -1, '2026-12-26 09:44:25'),
(627, 47, 'service.staff', 1, '2026-12-26 09:44:25'),
(628, 47, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(629, 47, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(630, 47, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(631, 8, 'finance.manage', -1, '2026-12-26 09:44:25'),
(632, 8, 'locker.access', 1, '2026-12-26 09:44:25'),
(633, 8, 'locker.armor', 1, '2026-12-26 09:44:25'),
(634, 8, 'locker.duty', 1, '2026-12-26 09:44:25'),
(635, 8, 'locker.items', 1, '2026-12-26 09:44:25'),
(636, 8, 'locker.manage', -1, '2026-12-26 09:44:25'),
(637, 8, 'locker.medical', 1, '2026-12-26 09:44:25'),
(638, 8, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(639, 8, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(640, 8, 'logs.view', -1, '2026-12-26 09:44:25'),
(641, 8, 'management.access', -1, '2026-12-26 09:44:25'),
(642, 8, 'member.manage', -1, '2026-12-26 09:44:25'),
(643, 8, 'rank.manage', -1, '2026-12-26 09:44:25'),
(644, 8, 'service.manage', -1, '2026-12-26 09:44:25'),
(645, 8, 'service.staff', 1, '2026-12-26 09:44:25'),
(646, 8, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(647, 8, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(648, 8, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(649, 18, 'finance.manage', -1, '2026-12-26 09:44:25'),
(650, 18, 'locker.access', 1, '2026-12-26 09:44:25'),
(651, 18, 'locker.armor', 1, '2026-12-26 09:44:25'),
(652, 18, 'locker.duty', 1, '2026-12-26 09:44:25'),
(653, 18, 'locker.items', 1, '2026-12-26 09:44:25'),
(654, 18, 'locker.manage', -1, '2026-12-26 09:44:25'),
(655, 18, 'locker.medical', 1, '2026-12-26 09:44:25'),
(656, 18, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(657, 18, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(658, 18, 'logs.view', -1, '2026-12-26 09:44:25'),
(659, 18, 'management.access', -1, '2026-12-26 09:44:25'),
(660, 18, 'member.manage', -1, '2026-12-26 09:44:25'),
(661, 18, 'rank.manage', -1, '2026-12-26 09:44:25'),
(662, 18, 'service.manage', -1, '2026-12-26 09:44:25'),
(663, 18, 'service.staff', 1, '2026-12-26 09:44:25'),
(664, 18, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(665, 18, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(666, 18, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(667, 28, 'finance.manage', -1, '2026-12-26 09:44:25'),
(668, 28, 'locker.access', 1, '2026-12-26 09:44:25'),
(669, 28, 'locker.armor', 1, '2026-12-26 09:44:25'),
(670, 28, 'locker.duty', 1, '2026-12-26 09:44:25'),
(671, 28, 'locker.items', 1, '2026-12-26 09:44:25'),
(672, 28, 'locker.manage', -1, '2026-12-26 09:44:25'),
(673, 28, 'locker.medical', 1, '2026-12-26 09:44:25'),
(674, 28, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(675, 28, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(676, 28, 'logs.view', -1, '2026-12-26 09:44:25'),
(677, 28, 'management.access', -1, '2026-12-26 09:44:25'),
(678, 28, 'member.manage', -1, '2026-12-26 09:44:25'),
(679, 28, 'rank.manage', -1, '2026-12-26 09:44:25'),
(680, 28, 'service.manage', -1, '2026-12-26 09:44:25'),
(681, 28, 'service.staff', 1, '2026-12-26 09:44:25'),
(682, 28, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(683, 28, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(684, 28, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(685, 38, 'finance.manage', -1, '2026-12-26 09:44:25'),
(686, 38, 'locker.access', 1, '2026-12-26 09:44:25'),
(687, 38, 'locker.armor', 1, '2026-12-26 09:44:25'),
(688, 38, 'locker.duty', 1, '2026-12-26 09:44:25'),
(689, 38, 'locker.items', 1, '2026-12-26 09:44:25'),
(690, 38, 'locker.manage', -1, '2026-12-26 09:44:25'),
(691, 38, 'locker.medical', 1, '2026-12-26 09:44:25'),
(692, 38, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(693, 38, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(694, 38, 'logs.view', -1, '2026-12-26 09:44:25'),
(695, 38, 'management.access', -1, '2026-12-26 09:44:25'),
(696, 38, 'member.manage', -1, '2026-12-26 09:44:25'),
(697, 38, 'rank.manage', -1, '2026-12-26 09:44:25'),
(698, 38, 'service.manage', -1, '2026-12-26 09:44:25'),
(699, 38, 'service.staff', 1, '2026-12-26 09:44:25'),
(700, 38, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(701, 38, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(702, 38, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(703, 48, 'finance.manage', -1, '2026-12-26 09:44:25'),
(704, 48, 'locker.access', 1, '2026-12-26 09:44:25'),
(705, 48, 'locker.armor', 1, '2026-12-26 09:44:25'),
(706, 48, 'locker.duty', 1, '2026-12-26 09:44:25'),
(707, 48, 'locker.items', 1, '2026-12-26 09:44:25'),
(708, 48, 'locker.manage', -1, '2026-12-26 09:44:25'),
(709, 48, 'locker.medical', 1, '2026-12-26 09:44:25'),
(710, 48, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(711, 48, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(712, 48, 'logs.view', -1, '2026-12-26 09:44:25'),
(713, 48, 'management.access', -1, '2026-12-26 09:44:25'),
(714, 48, 'member.manage', -1, '2026-12-26 09:44:25'),
(715, 48, 'rank.manage', -1, '2026-12-26 09:44:25'),
(716, 48, 'service.manage', -1, '2026-12-26 09:44:25'),
(717, 48, 'service.staff', 1, '2026-12-26 09:44:25'),
(718, 48, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(719, 48, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(720, 48, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(721, 9, 'finance.manage', -1, '2026-12-26 09:44:25'),
(722, 9, 'locker.access', 1, '2026-12-26 09:44:25'),
(723, 9, 'locker.armor', 1, '2026-12-26 09:44:25'),
(724, 9, 'locker.duty', 1, '2026-12-26 09:44:25'),
(725, 9, 'locker.items', 1, '2026-12-26 09:44:25'),
(726, 9, 'locker.manage', -1, '2026-12-26 09:44:25'),
(727, 9, 'locker.medical', 1, '2026-12-26 09:44:25'),
(728, 9, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(729, 9, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(730, 9, 'logs.view', -1, '2026-12-26 09:44:25'),
(731, 9, 'management.access', -1, '2026-12-26 09:44:25'),
(732, 9, 'member.manage', -1, '2026-12-26 09:44:25'),
(733, 9, 'rank.manage', -1, '2026-12-26 09:44:25'),
(734, 9, 'service.manage', -1, '2026-12-26 09:44:25'),
(735, 9, 'service.staff', 1, '2026-12-26 09:44:25'),
(736, 9, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(737, 9, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(738, 9, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(739, 19, 'finance.manage', -1, '2026-12-26 09:44:25'),
(740, 19, 'locker.access', 1, '2026-12-26 09:44:25'),
(741, 19, 'locker.armor', 1, '2026-12-26 09:44:25'),
(742, 19, 'locker.duty', 1, '2026-12-26 09:44:25'),
(743, 19, 'locker.items', 1, '2026-12-26 09:44:25'),
(744, 19, 'locker.manage', -1, '2026-12-26 09:44:25'),
(745, 19, 'locker.medical', 1, '2026-12-26 09:44:25'),
(746, 19, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(747, 19, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(748, 19, 'logs.view', -1, '2026-12-26 09:44:25'),
(749, 19, 'management.access', -1, '2026-12-26 09:44:25'),
(750, 19, 'member.manage', -1, '2026-12-26 09:44:25'),
(751, 19, 'rank.manage', -1, '2026-12-26 09:44:25'),
(752, 19, 'service.manage', -1, '2026-12-26 09:44:25'),
(753, 19, 'service.staff', 1, '2026-12-26 09:44:25'),
(754, 19, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(755, 19, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(756, 19, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(757, 29, 'finance.manage', -1, '2026-12-26 09:44:25'),
(758, 29, 'locker.access', 1, '2026-12-26 09:44:25'),
(759, 29, 'locker.armor', 1, '2026-12-26 09:44:25'),
(760, 29, 'locker.duty', 1, '2026-12-26 09:44:25'),
(761, 29, 'locker.items', 1, '2026-12-26 09:44:25'),
(762, 29, 'locker.manage', -1, '2026-12-26 09:44:25'),
(763, 29, 'locker.medical', 1, '2026-12-26 09:44:25'),
(764, 29, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(765, 29, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(766, 29, 'logs.view', -1, '2026-12-26 09:44:25'),
(767, 29, 'management.access', -1, '2026-12-26 09:44:25'),
(768, 29, 'member.manage', -1, '2026-12-26 09:44:25'),
(769, 29, 'rank.manage', -1, '2026-12-26 09:44:25'),
(770, 29, 'service.manage', -1, '2026-12-26 09:44:25'),
(771, 29, 'service.staff', 1, '2026-12-26 09:44:25'),
(772, 29, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(773, 29, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(774, 29, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(775, 39, 'finance.manage', -1, '2026-12-26 09:44:25'),
(776, 39, 'locker.access', 1, '2026-12-26 09:44:25'),
(777, 39, 'locker.armor', 1, '2026-12-26 09:44:25'),
(778, 39, 'locker.duty', 1, '2026-12-26 09:44:25'),
(779, 39, 'locker.items', 1, '2026-12-26 09:44:25'),
(780, 39, 'locker.manage', -1, '2026-12-26 09:44:25'),
(781, 39, 'locker.medical', 1, '2026-12-26 09:44:25'),
(782, 39, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(783, 39, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(784, 39, 'logs.view', -1, '2026-12-26 09:44:25'),
(785, 39, 'management.access', -1, '2026-12-26 09:44:25'),
(786, 39, 'member.manage', -1, '2026-12-26 09:44:25'),
(787, 39, 'rank.manage', -1, '2026-12-26 09:44:25'),
(788, 39, 'service.manage', -1, '2026-12-26 09:44:25'),
(789, 39, 'service.staff', 1, '2026-12-26 09:44:25'),
(790, 39, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(791, 39, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(792, 39, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(793, 49, 'finance.manage', -1, '2026-12-26 09:44:25'),
(794, 49, 'locker.access', 1, '2026-12-26 09:44:25'),
(795, 49, 'locker.armor', 1, '2026-12-26 09:44:25'),
(796, 49, 'locker.duty', 1, '2026-12-26 09:44:25'),
(797, 49, 'locker.items', 1, '2026-12-26 09:44:25'),
(798, 49, 'locker.manage', -1, '2026-12-26 09:44:25'),
(799, 49, 'locker.medical', 1, '2026-12-26 09:44:25'),
(800, 49, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(801, 49, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(802, 49, 'logs.view', -1, '2026-12-26 09:44:25'),
(803, 49, 'management.access', -1, '2026-12-26 09:44:25'),
(804, 49, 'member.manage', -1, '2026-12-26 09:44:25'),
(805, 49, 'rank.manage', -1, '2026-12-26 09:44:25'),
(806, 49, 'service.manage', -1, '2026-12-26 09:44:25'),
(807, 49, 'service.staff', 1, '2026-12-26 09:44:25'),
(808, 49, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(809, 49, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(810, 49, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(811, 10, 'finance.manage', 1, '2026-12-26 09:44:25'),
(812, 10, 'locker.access', 1, '2026-12-26 09:44:25'),
(813, 10, 'locker.armor', 1, '2026-12-26 09:44:25'),
(814, 10, 'locker.duty', 1, '2026-12-26 09:44:25'),
(815, 10, 'locker.items', 1, '2026-12-26 09:44:25'),
(816, 10, 'locker.manage', 1, '2026-12-26 09:44:25'),
(817, 10, 'locker.medical', 1, '2026-12-26 09:44:25'),
(818, 10, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(819, 10, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(820, 10, 'logs.view', 1, '2026-12-26 09:44:25'),
(821, 10, 'management.access', 1, '2026-12-26 09:44:25'),
(822, 10, 'member.manage', 1, '2026-12-26 09:44:25'),
(823, 10, 'rank.manage', 1, '2026-12-26 09:44:25'),
(824, 10, 'service.manage', 1, '2026-12-26 09:44:25'),
(825, 10, 'service.staff', 1, '2026-12-26 09:44:25'),
(826, 10, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(827, 10, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(828, 10, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(829, 20, 'finance.manage', 1, '2026-12-26 09:44:25'),
(830, 20, 'locker.access', 1, '2026-12-26 09:44:25'),
(831, 20, 'locker.armor', 1, '2026-12-26 09:44:25'),
(832, 20, 'locker.duty', 1, '2026-12-26 09:44:25'),
(833, 20, 'locker.items', 1, '2026-12-26 09:44:25'),
(834, 20, 'locker.manage', 1, '2026-12-26 09:44:25'),
(835, 20, 'locker.medical', 1, '2026-12-26 09:44:25'),
(836, 20, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(837, 20, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(838, 20, 'logs.view', 1, '2026-12-26 09:44:25'),
(839, 20, 'management.access', 1, '2026-12-26 09:44:25'),
(840, 20, 'member.manage', 1, '2026-12-26 09:44:25'),
(841, 20, 'rank.manage', 1, '2026-12-26 09:44:25'),
(842, 20, 'service.manage', 1, '2026-12-26 09:44:25'),
(843, 20, 'service.staff', 1, '2026-12-26 09:44:25'),
(844, 20, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(845, 20, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(846, 20, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(847, 30, 'finance.manage', 1, '2026-12-26 09:44:25'),
(848, 30, 'locker.access', 1, '2026-12-26 09:44:25'),
(849, 30, 'locker.armor', 1, '2026-12-26 09:44:25'),
(850, 30, 'locker.duty', 1, '2026-12-26 09:44:25'),
(851, 30, 'locker.items', 1, '2026-12-26 09:44:25'),
(852, 30, 'locker.manage', 1, '2026-12-26 09:44:25'),
(853, 30, 'locker.medical', 1, '2026-12-26 09:44:25'),
(854, 30, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(855, 30, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(856, 30, 'logs.view', 1, '2026-12-26 09:44:25'),
(857, 30, 'management.access', 1, '2026-12-26 09:44:25'),
(858, 30, 'member.manage', 1, '2026-12-26 09:44:25'),
(859, 30, 'rank.manage', 1, '2026-12-26 09:44:25'),
(860, 30, 'service.manage', 1, '2026-12-26 09:44:25'),
(861, 30, 'service.staff', 1, '2026-12-26 09:44:25'),
(862, 30, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(863, 30, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(864, 30, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(865, 40, 'finance.manage', 1, '2026-12-26 09:44:25'),
(866, 40, 'locker.access', 1, '2026-12-26 09:44:25'),
(867, 40, 'locker.armor', 1, '2026-12-26 09:44:25'),
(868, 40, 'locker.duty', 1, '2026-12-26 09:44:25'),
(869, 40, 'locker.items', 1, '2026-12-26 09:44:25'),
(870, 40, 'locker.manage', 1, '2026-12-26 09:44:25'),
(871, 40, 'locker.medical', 1, '2026-12-26 09:44:25'),
(872, 40, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(873, 40, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(874, 40, 'logs.view', 1, '2026-12-26 09:44:25'),
(875, 40, 'management.access', 1, '2026-12-26 09:44:25'),
(876, 40, 'member.manage', 1, '2026-12-26 09:44:25'),
(877, 40, 'rank.manage', 1, '2026-12-26 09:44:25'),
(878, 40, 'service.manage', 1, '2026-12-26 09:44:25'),
(879, 40, 'service.staff', 1, '2026-12-26 09:44:25'),
(880, 40, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(881, 40, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(882, 40, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(883, 50, 'finance.manage', 1, '2026-12-26 09:44:25'),
(884, 50, 'locker.access', 1, '2026-12-26 09:44:25'),
(885, 50, 'locker.armor', 1, '2026-12-26 09:44:25'),
(886, 50, 'locker.duty', 1, '2026-12-26 09:44:25'),
(887, 50, 'locker.items', 1, '2026-12-26 09:44:25'),
(888, 50, 'locker.manage', 1, '2026-12-26 09:44:25'),
(889, 50, 'locker.medical', 1, '2026-12-26 09:44:25'),
(890, 50, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(891, 50, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(892, 50, 'logs.view', 1, '2026-12-26 09:44:25'),
(893, 50, 'management.access', 1, '2026-12-26 09:44:25'),
(894, 50, 'member.manage', 1, '2026-12-26 09:44:25'),
(895, 50, 'rank.manage', 1, '2026-12-26 09:44:25'),
(896, 50, 'service.manage', 1, '2026-12-26 09:44:25'),
(897, 50, 'service.staff', 1, '2026-12-26 09:44:25'),
(898, 50, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(899, 50, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(900, 50, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(901, 51, 'finance.manage', -1, '2026-12-26 09:44:25'),
(902, 51, 'locker.access', 1, '2026-12-26 09:44:25'),
(903, 51, 'locker.armor', 1, '2026-12-26 09:44:25'),
(904, 51, 'locker.duty', 1, '2026-12-26 09:44:25'),
(905, 51, 'locker.items', 1, '2026-12-26 09:44:25'),
(906, 51, 'locker.manage', -1, '2026-12-26 09:44:25'),
(907, 51, 'locker.medical', 1, '2026-12-26 09:44:25'),
(908, 51, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(909, 51, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(910, 51, 'logs.view', -1, '2026-12-26 09:44:25'),
(911, 51, 'management.access', -1, '2026-12-26 09:44:25'),
(912, 51, 'member.manage', -1, '2026-12-26 09:44:25'),
(913, 51, 'rank.manage', -1, '2026-12-26 09:44:25'),
(914, 51, 'service.manage', -1, '2026-12-26 09:44:25'),
(915, 51, 'service.staff', 1, '2026-12-26 09:44:25'),
(916, 51, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(917, 51, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(918, 51, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(919, 52, 'finance.manage', -1, '2026-12-26 09:44:25'),
(920, 52, 'locker.access', 1, '2026-12-26 09:44:25'),
(921, 52, 'locker.armor', 1, '2026-12-26 09:44:25'),
(922, 52, 'locker.duty', 1, '2026-12-26 09:44:25'),
(923, 52, 'locker.items', 1, '2026-12-26 09:44:25'),
(924, 52, 'locker.manage', -1, '2026-12-26 09:44:25'),
(925, 52, 'locker.medical', 1, '2026-12-26 09:44:25'),
(926, 52, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(927, 52, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(928, 52, 'logs.view', -1, '2026-12-26 09:44:25'),
(929, 52, 'management.access', -1, '2026-12-26 09:44:25'),
(930, 52, 'member.manage', -1, '2026-12-26 09:44:25'),
(931, 52, 'rank.manage', -1, '2026-12-26 09:44:25'),
(932, 52, 'service.manage', -1, '2026-12-26 09:44:25'),
(933, 52, 'service.staff', 1, '2026-12-26 09:44:25'),
(934, 52, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(935, 52, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(936, 52, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(937, 53, 'finance.manage', -1, '2026-12-26 09:44:25'),
(938, 53, 'locker.access', 1, '2026-12-26 09:44:25'),
(939, 53, 'locker.armor', 1, '2026-12-26 09:44:25'),
(940, 53, 'locker.duty', 1, '2026-12-26 09:44:25'),
(941, 53, 'locker.items', 1, '2026-12-26 09:44:25'),
(942, 53, 'locker.manage', -1, '2026-12-26 09:44:25'),
(943, 53, 'locker.medical', 1, '2026-12-26 09:44:25'),
(944, 53, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(945, 53, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(946, 53, 'logs.view', -1, '2026-12-26 09:44:25'),
(947, 53, 'management.access', -1, '2026-12-26 09:44:25'),
(948, 53, 'member.manage', -1, '2026-12-26 09:44:25'),
(949, 53, 'rank.manage', -1, '2026-12-26 09:44:25'),
(950, 53, 'service.manage', -1, '2026-12-26 09:44:25'),
(951, 53, 'service.staff', 1, '2026-12-26 09:44:25'),
(952, 53, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(953, 53, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(954, 53, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(955, 54, 'finance.manage', -1, '2026-12-26 09:44:25'),
(956, 54, 'locker.access', 1, '2026-12-26 09:44:25');
INSERT INTO `faction_tier_permissions` (`id`, `tier_id`, `permission_key`, `permission_state`, `updated_at`) VALUES
(957, 54, 'locker.armor', 1, '2026-12-26 09:44:25'),
(958, 54, 'locker.duty', 1, '2026-12-26 09:44:25'),
(959, 54, 'locker.items', 1, '2026-12-26 09:44:25'),
(960, 54, 'locker.manage', -1, '2026-12-26 09:44:25'),
(961, 54, 'locker.medical', 1, '2026-12-26 09:44:25'),
(962, 54, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(963, 54, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(964, 54, 'logs.view', -1, '2026-12-26 09:44:25'),
(965, 54, 'management.access', -1, '2026-12-26 09:44:25'),
(966, 54, 'member.manage', -1, '2026-12-26 09:44:25'),
(967, 54, 'rank.manage', -1, '2026-12-26 09:44:25'),
(968, 54, 'service.manage', -1, '2026-12-26 09:44:25'),
(969, 54, 'service.staff', 1, '2026-12-26 09:44:25'),
(970, 54, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(971, 54, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(972, 54, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(973, 55, 'finance.manage', -1, '2026-12-26 09:44:25'),
(974, 55, 'locker.access', 1, '2026-12-26 09:44:25'),
(975, 55, 'locker.armor', 1, '2026-12-26 09:44:25'),
(976, 55, 'locker.duty', 1, '2026-12-26 09:44:25'),
(977, 55, 'locker.items', 1, '2026-12-26 09:44:25'),
(978, 55, 'locker.manage', -1, '2026-12-26 09:44:25'),
(979, 55, 'locker.medical', 1, '2026-12-26 09:44:25'),
(980, 55, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(981, 55, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(982, 55, 'logs.view', -1, '2026-12-26 09:44:25'),
(983, 55, 'management.access', -1, '2026-12-26 09:44:25'),
(984, 55, 'member.manage', -1, '2026-12-26 09:44:25'),
(985, 55, 'rank.manage', -1, '2026-12-26 09:44:25'),
(986, 55, 'service.manage', -1, '2026-12-26 09:44:25'),
(987, 55, 'service.staff', 1, '2026-12-26 09:44:25'),
(988, 55, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(989, 55, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(990, 55, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(991, 56, 'finance.manage', -1, '2026-12-26 09:44:25'),
(992, 56, 'locker.access', 1, '2026-12-26 09:44:25'),
(993, 56, 'locker.armor', 1, '2026-12-26 09:44:25'),
(994, 56, 'locker.duty', 1, '2026-12-26 09:44:25'),
(995, 56, 'locker.items', 1, '2026-12-26 09:44:25'),
(996, 56, 'locker.manage', -1, '2026-12-26 09:44:25'),
(997, 56, 'locker.medical', 1, '2026-12-26 09:44:25'),
(998, 56, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(999, 56, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(1000, 56, 'logs.view', -1, '2026-12-26 09:44:25'),
(1001, 56, 'management.access', -1, '2026-12-26 09:44:25'),
(1002, 56, 'member.manage', -1, '2026-12-26 09:44:25'),
(1003, 56, 'rank.manage', -1, '2026-12-26 09:44:25'),
(1004, 56, 'service.manage', -1, '2026-12-26 09:44:25'),
(1005, 56, 'service.staff', 1, '2026-12-26 09:44:25'),
(1006, 56, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(1007, 56, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(1008, 56, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(1009, 57, 'finance.manage', -1, '2026-12-26 09:44:25'),
(1010, 57, 'locker.access', 1, '2026-12-26 09:44:25'),
(1011, 57, 'locker.armor', 1, '2026-12-26 09:44:25'),
(1012, 57, 'locker.duty', 1, '2026-12-26 09:44:25'),
(1013, 57, 'locker.items', 1, '2026-12-26 09:44:25'),
(1014, 57, 'locker.manage', -1, '2026-12-26 09:44:25'),
(1015, 57, 'locker.medical', 1, '2026-12-26 09:44:25'),
(1016, 57, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(1017, 57, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(1018, 57, 'logs.view', -1, '2026-12-26 09:44:25'),
(1019, 57, 'management.access', -1, '2026-12-26 09:44:25'),
(1020, 57, 'member.manage', -1, '2026-12-26 09:44:25'),
(1021, 57, 'rank.manage', -1, '2026-12-26 09:44:25'),
(1022, 57, 'service.manage', -1, '2026-12-26 09:44:25'),
(1023, 57, 'service.staff', 1, '2026-12-26 09:44:25'),
(1024, 57, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(1025, 57, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(1026, 57, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(1027, 58, 'finance.manage', -1, '2026-12-26 09:44:25'),
(1028, 58, 'locker.access', 1, '2026-12-26 09:44:25'),
(1029, 58, 'locker.armor', 1, '2026-12-26 09:44:25'),
(1030, 58, 'locker.duty', 1, '2026-12-26 09:44:25'),
(1031, 58, 'locker.items', 1, '2026-12-26 09:44:25'),
(1032, 58, 'locker.manage', -1, '2026-12-26 09:44:25'),
(1033, 58, 'locker.medical', 1, '2026-12-26 09:44:25'),
(1034, 58, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(1035, 58, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(1036, 58, 'logs.view', -1, '2026-12-26 09:44:25'),
(1037, 58, 'management.access', -1, '2026-12-26 09:44:25'),
(1038, 58, 'member.manage', -1, '2026-12-26 09:44:25'),
(1039, 58, 'rank.manage', -1, '2026-12-26 09:44:25'),
(1040, 58, 'service.manage', -1, '2026-12-26 09:44:25'),
(1041, 58, 'service.staff', 1, '2026-12-26 09:44:25'),
(1042, 58, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(1043, 58, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(1044, 58, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(1045, 59, 'finance.manage', -1, '2026-12-26 09:44:25'),
(1046, 59, 'locker.access', 1, '2026-12-26 09:44:25'),
(1047, 59, 'locker.armor', 1, '2026-12-26 09:44:25'),
(1048, 59, 'locker.duty', 1, '2026-12-26 09:44:25'),
(1049, 59, 'locker.items', 1, '2026-12-26 09:44:25'),
(1050, 59, 'locker.manage', -1, '2026-12-26 09:44:25'),
(1051, 59, 'locker.medical', 1, '2026-12-26 09:44:25'),
(1052, 59, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(1053, 59, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(1054, 59, 'logs.view', -1, '2026-12-26 09:44:25'),
(1055, 59, 'management.access', -1, '2026-12-26 09:44:25'),
(1056, 59, 'member.manage', -1, '2026-12-26 09:44:25'),
(1057, 59, 'rank.manage', -1, '2026-12-26 09:44:25'),
(1058, 59, 'service.manage', -1, '2026-12-26 09:44:25'),
(1059, 59, 'service.staff', 1, '2026-12-26 09:44:25'),
(1060, 59, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(1061, 59, 'vehicle.manage', -1, '2026-12-26 09:44:25'),
(1062, 59, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(1063, 60, 'finance.manage', 1, '2026-12-26 09:44:25'),
(1064, 60, 'locker.access', 1, '2026-12-26 09:44:25'),
(1065, 60, 'locker.armor', 1, '2026-12-26 09:44:25'),
(1066, 60, 'locker.duty', 1, '2026-12-26 09:44:25'),
(1067, 60, 'locker.items', 1, '2026-12-26 09:44:25'),
(1068, 60, 'locker.manage', 1, '2026-12-26 09:44:25'),
(1069, 60, 'locker.medical', 1, '2026-12-26 09:44:25'),
(1070, 60, 'locker.uniform', 1, '2026-12-26 09:44:25'),
(1071, 60, 'locker.weapon', 1, '2026-12-26 09:44:25'),
(1072, 60, 'logs.view', 1, '2026-12-26 09:44:25'),
(1073, 60, 'management.access', 1, '2026-12-26 09:44:25'),
(1074, 60, 'member.manage', 1, '2026-12-26 09:44:25'),
(1075, 60, 'rank.manage', 1, '2026-12-26 09:44:25'),
(1076, 60, 'service.manage', 1, '2026-12-26 09:44:25'),
(1077, 60, 'service.staff', 1, '2026-12-26 09:44:25'),
(1078, 60, 'vehicle.access', 1, '2026-12-26 09:44:25'),
(1079, 60, 'vehicle.manage', 1, '2026-12-26 09:44:25'),
(1080, 60, 'vehicle.repair', 1, '2026-12-26 09:44:25'),
(2048, 1, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2049, 2, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2050, 3, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2051, 4, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2052, 5, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2053, 6, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2054, 7, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2055, 8, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2056, 9, 'arrest.use', 1, '2026-12-26 09:49:21'),
(2057, 10, 'arrest.use', 1, '2026-12-26 09:49:21');

-- --------------------------------------------------------

--
-- Table structure for table `faction_uniforms`
--

CREATE TABLE `faction_uniforms` (
  `faction_id` int(10) UNSIGNED NOT NULL,
  `rank_level` tinyint(3) UNSIGNED NOT NULL,
  `skin_id` smallint(5) UNSIGNED NOT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_uniforms`
--

INSERT INTO `faction_uniforms` (`faction_id`, `rank_level`, `skin_id`, `updated_at`) VALUES
(1, 10, 6, '2026-12-26 10:30:40');

-- --------------------------------------------------------

--
-- Table structure for table `faction_uniform_options`
--

CREATE TABLE `faction_uniform_options` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `rank_level` smallint(5) UNSIGNED NOT NULL,
  `skin_id` smallint(5) UNSIGNED NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_uniform_options`
--

INSERT INTO `faction_uniform_options` (`id`, `faction_id`, `rank_level`, `skin_id`, `created_at`) VALUES
(1, 1, 10, 6, '2026-12-26 11:42:07'),
(2, 1, 10, 32, '2026-12-26 11:53:38'),
(3, 1, 10, 29, '2026-12-26 11:53:54'),
(4, 1, 6, 14, '2026-12-26 14:35:32');

-- --------------------------------------------------------

--
-- Table structure for table `faction_vehicles`
--

CREATE TABLE `faction_vehicles` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` int(10) UNSIGNED NOT NULL,
  `model_id` smallint(5) UNSIGNED NOT NULL,
  `color1` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `color2` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `home_garage_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `responsible_id` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `broke` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `vehicle_health` float NOT NULL DEFAULT 1000,
  `component_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `is_spawned` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `repairing` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `broke_at` datetime DEFAULT NULL,
  `active` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_vehicles`
--

INSERT INTO `faction_vehicles` (`id`, `faction_id`, `model_id`, `color1`, `color2`, `home_garage_id`, `responsible_id`, `broke`, `vehicle_health`, `component_cost`, `is_spawned`, `repairing`, `broke_at`, `active`) VALUES
(1, 1, 497, 0, 0, 1, 1, 0, 1000, 10, 0, 0, NULL, 1),
(2, 1, 444, 0, 0, 1, 0, 0, 1000, 10, 0, 0, NULL, 0),
(3, 1, 420, 0, 0, 1, 0, 0, 1000, 10, 0, 0, NULL, 0);

-- --------------------------------------------------------

--
-- Table structure for table `faction_vehpoint`
--

CREATE TABLE `faction_vehpoint` (
  `id` int(11) NOT NULL,
  `owner` int(11) NOT NULL DEFAULT 0,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `faction_vehpoint_legacy_backup`
--

CREATE TABLE `faction_vehpoint_legacy_backup` (
  `id` int(11) NOT NULL,
  `owner` int(11) NOT NULL DEFAULT 0,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_vehpoint_legacy_backup`
--

INSERT INTO `faction_vehpoint_legacy_backup` (`id`, `owner`, `type`, `posx`, `posy`, `posz`, `posa`, `world`, `interior`) VALUES
(0, 0, 1, 1531.31, -1671.84, 6.21875, 197.674, 0, 0),
(1, 0, 2, 1479.9, -1826.53, 13.5469, 183.652, 0, 0),
(2, 0, 3, 1129.79, -1323.79, 13.7441, 259.972, 0, 0),
(3, 0, 4, 743.277, -1345.81, 13.8414, 355.516, 0, 0),
(4, 0, 3, 1163.72, -1311.34, 31.4905, 9.27297, 0, 0),
(5, 0, 1, 1557.84, -1654.51, 28.3956, 340.022, 0, 0),
(6, 0, 2, 1422.9, -1794.81, 33.4297, 34.1903, 0, 0),
(7, 0, 4, 741.293, -1348.69, 25.2202, 184.882, 0, 0),
(8, 0, 5, 315.199, -1842.42, 3.5412, 81.7883, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `faction_weapon_settings`
--

CREATE TABLE `faction_weapon_settings` (
  `faction_id` int(10) UNSIGNED NOT NULL,
  `weapon_id` smallint(5) UNSIGNED NOT NULL,
  `ammo_per_take` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `faction_weapon_settings`
--

INSERT INTO `faction_weapon_settings` (`faction_id`, `weapon_id`, `ammo_per_take`, `enabled`, `updated_at`) VALUES
(1, 3, 0, 1, '2026-12-26 09:44:25'),
(1, 22, 100, 1, '2026-12-26 09:44:25'),
(1, 24, 100, 1, '2026-12-26 09:44:25'),
(1, 29, 120, 1, '2026-12-26 09:44:25'),
(1, 31, 120, 1, '2026-12-26 09:44:25'),
(1, 34, 30, 1, '2026-12-26 09:44:25');

-- --------------------------------------------------------

--
-- Table structure for table `familys`
--

CREATE TABLE `familys` (
  `ID` int(11) NOT NULL,
  `name` varchar(50) NOT NULL DEFAULT 'None',
  `leader` varchar(50) NOT NULL DEFAULT 'None',
  `motd` varchar(100) NOT NULL DEFAULT 'None',
  `color` int(11) DEFAULT 0,
  `extposx` float DEFAULT 0,
  `extposy` float DEFAULT 0,
  `extposz` float DEFAULT 0,
  `extposa` float DEFAULT 0,
  `intposx` float DEFAULT 0,
  `intposy` float DEFAULT 0,
  `intposz` float DEFAULT 0,
  `intposa` float DEFAULT 0,
  `fint` int(11) NOT NULL DEFAULT 0,
  `Weapon1` int(11) NOT NULL DEFAULT 0,
  `Ammo1` int(11) NOT NULL DEFAULT 0,
  `Weapon2` int(11) NOT NULL DEFAULT 0,
  `Ammo2` int(11) NOT NULL DEFAULT 0,
  `Weapon3` int(11) NOT NULL DEFAULT 0,
  `Ammo3` int(11) NOT NULL DEFAULT 0,
  `Weapon4` int(11) NOT NULL DEFAULT 0,
  `Ammo4` int(11) NOT NULL DEFAULT 0,
  `Weapon5` int(11) NOT NULL DEFAULT 0,
  `Ammo5` int(11) NOT NULL DEFAULT 0,
  `Weapon6` int(11) NOT NULL DEFAULT 0,
  `Ammo6` int(11) NOT NULL DEFAULT 0,
  `Weapon7` int(11) NOT NULL DEFAULT 0,
  `Ammo7` int(11) NOT NULL DEFAULT 0,
  `Weapon8` int(11) NOT NULL DEFAULT 0,
  `Ammo8` int(11) NOT NULL DEFAULT 0,
  `Weapon9` int(11) NOT NULL DEFAULT 0,
  `Ammo9` int(11) NOT NULL DEFAULT 0,
  `Weapon10` int(11) NOT NULL DEFAULT 0,
  `Ammo10` int(11) NOT NULL DEFAULT 0,
  `safex` float DEFAULT 0,
  `safey` float DEFAULT 0,
  `safez` float DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `marijuana` int(11) NOT NULL DEFAULT 0,
  `component` int(11) NOT NULL DEFAULT 0,
  `material` int(11) NOT NULL DEFAULT 0,
  `Weapon11` int(11) NOT NULL DEFAULT 0,
  `Ammo11` int(11) NOT NULL DEFAULT 0,
  `Weapon12` int(11) NOT NULL DEFAULT 0,
  `Ammo12` int(11) NOT NULL DEFAULT 0,
  `Weapon13` int(11) NOT NULL DEFAULT 0,
  `Ammo13` int(11) NOT NULL DEFAULT 0,
  `Weapon14` int(11) NOT NULL DEFAULT 0,
  `Ammo14` int(11) NOT NULL DEFAULT 0,
  `Weapon15` int(11) NOT NULL DEFAULT 0,
  `Ammo15` int(11) NOT NULL DEFAULT 0,
  `storage_slots` tinyint(3) UNSIGNED NOT NULL DEFAULT 10,
  `storage_max` int(10) UNSIGNED NOT NULL DEFAULT 100000,
  `max_gun` tinyint(3) UNSIGNED NOT NULL DEFAULT 15
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `family_storage_items`
--

CREATE TABLE `family_storage_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `family_id` int(11) NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fish_centers`
--

CREATE TABLE `fish_centers` (
  `id` int(10) UNSIGNED NOT NULL,
  `maxplayer` int(10) UNSIGNED NOT NULL DEFAULT 10,
  `capacity_kg` int(10) UNSIGNED NOT NULL,
  `pos_x` float NOT NULL,
  `pos_y` float NOT NULL,
  `pos_z` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `virtual_world` int(11) NOT NULL DEFAULT 0,
  `created_by` varchar(24) NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL,
  `updated_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fish_centers`
--

INSERT INTO `fish_centers` (`id`, `maxplayer`, `capacity_kg`, `pos_x`, `pos_y`, `pos_z`, `interior`, `virtual_world`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 4, 20000, 384.311, -2059.73, 10.7253, 0, 0, 'Thomas_Buscetta', 1797653983, 1797654015),
(3, 10, 50000, 2769.54, -1610.57, 10.9219, 0, 0, 'Thomas_Buscetta', 1797400881, 1797401024),
(4, 10, 50000, 376.34, -2058.3, 10.6953, 0, 0, 'Thomas_Buscetta', 1797481268, 1797481268);

-- --------------------------------------------------------

--
-- Table structure for table `fish_center_deposits`
--

CREATE TABLE `fish_center_deposits` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `center_id` int(10) UNSIGNED NOT NULL,
  `player_id` int(11) NOT NULL,
  `player_name` varchar(24) NOT NULL,
  `total_weight` int(10) UNSIGNED NOT NULL,
  `deposited_at` int(10) UNSIGNED NOT NULL,
  `expires_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fish_center_deposit_items`
--

CREATE TABLE `fish_center_deposit_items` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `deposit_id` bigint(20) UNSIGNED NOT NULL,
  `species_key` varchar(32) NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL,
  `total_weight` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fish_player_junk`
--

CREATE TABLE `fish_player_junk` (
  `player_id` int(11) NOT NULL,
  `junk_key` varchar(24) NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fish_player_junk`
--

INSERT INTO `fish_player_junk` (`player_id`, `junk_key`, `quantity`) VALUES
(1, 'bottle', 3),
(1, 'iron_rust', 4),
(1, 'plastic', 1);

-- --------------------------------------------------------

--
-- Table structure for table `fish_player_stock`
--

CREATE TABLE `fish_player_stock` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `player_id` int(11) NOT NULL,
  `species_key` varchar(32) NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `total_weight` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fish_points`
--

CREATE TABLE `fish_points` (
  `id` int(11) NOT NULL,
  `max_fish_id` tinyint(3) UNSIGNED NOT NULL,
  `radius` float NOT NULL DEFAULT 3.5,
  `fish_id_a` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `fish_id_b` tinyint(3) UNSIGNED NOT NULL DEFAULT 2,
  `pos_x` float NOT NULL,
  `pos_y` float NOT NULL,
  `pos_z` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `virtual_world` int(11) NOT NULL DEFAULT 0,
  `created_by` varchar(24) NOT NULL DEFAULT '',
  `created_at` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fish_points`
--

INSERT INTO `fish_points` (`id`, `max_fish_id`, `radius`, `fish_id_a`, `fish_id_b`, `pos_x`, `pos_y`, `pos_z`, `interior`, `virtual_world`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 6, 10, 3, 2, 381.662, -2087.86, 7.83594, 0, 0, 'Thomas_Buscetta', 1797779386, 1798266457),
(2, 5, 10, 2, 3, 386.93, -2088.1, 7.83594, 0, 0, 'Thomas_Buscetta', 1797779038, 1798266457);

-- --------------------------------------------------------

--
-- Table structure for table `fish_species`
--

CREATE TABLE `fish_species` (
  `species_key` varchar(32) NOT NULL,
  `display_name` varchar(48) NOT NULL,
  `english_name` varchar(48) NOT NULL,
  `min_weight` smallint(5) UNSIGNED NOT NULL,
  `max_weight` smallint(5) UNSIGNED NOT NULL,
  `price_per_kg` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `production_value` tinyint(3) UNSIGNED NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fish_species`
--

INSERT INTO `fish_species` (`species_key`, `display_name`, `english_name`, `min_weight`, `max_weight`, `price_per_kg`, `production_value`) VALUES
('barakuda', 'Ikan Barakuda', 'Barracuda', 50, 100, 0, 1),
('baronang', 'Ikan Baronang', 'Rabbitfish', 2, 4, 0, 1),
('ekor_kuning', 'Ikan Ekor Kuning', 'Yellowtail Snapper', 4, 8, 0, 1),
('gt', 'Ikan GT', 'Giant Trevally', 100, 170, 0, 1),
('kakap_merah', 'Ikan Kakap Merah', 'Red Snapper', 16, 32, 0, 1),
('kembung', 'Ikan Kembung', 'Indian Mackerel', 1, 2, 0, 1),
('kerapu', 'Ikan Kerapu', 'Grouper', 32, 50, 0, 1),
('marlin_biru', 'Ikan Marlin Biru', 'Blue Marlin', 300, 700, 0, 1),
('tongkol', 'Ikan Tongkol', 'Skipjack Tuna', 8, 16, 0, 1),
('tuna', 'Ikan Tuna', 'Yellowfin Tuna', 170, 300, 0, 1);

-- --------------------------------------------------------

--
-- Table structure for table `fish_transaction_ledger`
--

CREATE TABLE `fish_transaction_ledger` (
  `id` int(11) NOT NULL,
  `transaction_type` enum('SELL','CARGO','FISH_CENTER') NOT NULL,
  `state` enum('PREPARED','COMMITTED','PAYOUT_PENDING','PAID','ABORTED','RECOVERY_REQUIRED') NOT NULL DEFAULT 'PREPARED',
  `economy_applied` tinyint(1) NOT NULL DEFAULT 0,
  `player_id` int(11) NOT NULL,
  `player_name` varchar(24) NOT NULL DEFAULT '',
  `entity_id` int(11) NOT NULL DEFAULT 0,
  `direction` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `amount` int(11) NOT NULL DEFAULT 0,
  `total_weight` int(11) NOT NULL DEFAULT 0,
  `created_at` int(10) UNSIGNED NOT NULL,
  `updated_at` int(10) UNSIGNED NOT NULL,
  `reconciled_at` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_error` varchar(255) NOT NULL DEFAULT ''
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fish_transaction_ledger`
--

INSERT INTO `fish_transaction_ledger` (`id`, `transaction_type`, `state`, `economy_applied`, `player_id`, `player_name`, `entity_id`, `direction`, `amount`, `total_weight`, `created_at`, `updated_at`, `reconciled_at`, `last_error`) VALUES
(3, 'FISH_CENTER', 'COMMITTED', 0, 1, '', 1, 1, 0, 0, 1797654027, 1797654027, 0, ''),
(4, 'FISH_CENTER', 'COMMITTED', 0, 1, '', 1, 2, 0, 0, 1797654065, 1797654065, 0, ''),
(5, 'FISH_CENTER', 'COMMITTED', 0, 1, '', 1, 1, 0, 0, 1797654401, 1797654401, 0, ''),
(9, 'CARGO', 'COMMITTED', 0, 1, '', 89, 1, 0, 0, 1797693124, 1797693124, 0, ''),
(10, 'CARGO', 'COMMITTED', 0, 1, '', 89, 1, 0, 0, 1797735616, 1797735616, 0, ''),
(11, 'CARGO', 'COMMITTED', 0, 1, '', 89, 3, 0, 0, 1797735668, 1797735668, 0, ''),
(12, 'CARGO', 'COMMITTED', 0, 1, '', 92, 1, 0, 0, 1797863911, 1797863911, 0, ''),
(13, 'SELL', 'PAID', 1, 1, '', 0, 0, 75, 3, 1797866125, 1797866125, 1797866125, '');

-- --------------------------------------------------------

--
-- Table structure for table `fish_vehicle_cargo`
--

CREATE TABLE `fish_vehicle_cargo` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `vehicle_db_id` int(10) UNSIGNED NOT NULL,
  `vehicle_kind` enum('personal','rental','boat') NOT NULL,
  `species_key` varchar(32) NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `total_weight` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fish_vehicle_junk`
--

CREATE TABLE `fish_vehicle_junk` (
  `vehicle_db_id` int(10) UNSIGNED NOT NULL,
  `vehicle_kind` enum('personal','rental','boat') NOT NULL,
  `junk_key` varchar(24) NOT NULL,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `garkot`
--

CREATE TABLE `garkot` (
  `id` int(11) NOT NULL,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `spawnx` float DEFAULT 0,
  `spawny` float DEFAULT 0,
  `spawnz` float DEFAULT 0,
  `spawna` float DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `garkot`
--

INSERT INTO `garkot` (`id`, `posx`, `posy`, `posz`, `posa`, `spawnx`, `spawny`, `spawnz`, `spawna`, `interior`, `world`) VALUES
(0, 1124.81, -1749.38, 13.5703, 191.607, 1130.27, -1748.03, 13.5703, 354.198, 0, 0),
(1, 1181.19, -1334.97, 13.5756, 136.153, 1179.83, -1338.58, 13.8235, 261.144, 0, 0),
(2, 1486.73, -1723.48, 13.5469, 268.582, 1474.76, -1723.11, 13.5469, 84.3222, 0, 0),
(3, 319.919, -1800.44, 4.65573, 277.047, 339.008, -1800.79, 4.69512, 352.888, 0, 0),
(4, 269.456, -1214.72, 75.1122, 131.241, 264.586, -1218.54, 75.0896, 138.255, 0, 0),
(5, 943.675, -714.522, 122.211, 18.7257, 941.678, -710.183, 122.211, 26.7367, 0, 0),
(6, -674.601, 965.962, 12.1328, 93.9681, -682.983, 966.062, 12.1328, 89.6469, 0, 0),
(7, 1558.71, -1012.02, 23.9062, 164.274, 1551.32, -1026.49, 23.9062, 1.39114, 0, 0),
(8, 1650.82, -1897.87, 13.5469, 347.267, 1641.37, -1898.07, 13.5484, 3.192, 0, 0),
(9, 35.5092, -2703.57, 40.7787, 91.3817, 27.6715, -2703.25, 40.7787, 80.5411, 0, 0),
(10, 1272.58, -1551.47, 13.5584, 175.805, 1284.52, -1552.12, 13.5519, 175.745, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `gates`
--

CREATE TABLE `gates` (
  `ID` int(11) NOT NULL,
  `model` int(11) NOT NULL DEFAULT 0,
  `password` varchar(36) NOT NULL DEFAULT '',
  `admin` tinyint(3) NOT NULL DEFAULT 0,
  `vip` tinyint(3) NOT NULL DEFAULT 0,
  `faction` tinyint(3) NOT NULL DEFAULT 0,
  `family` int(10) NOT NULL DEFAULT -1,
  `speed` float NOT NULL DEFAULT 2,
  `cX` float NOT NULL,
  `cY` float NOT NULL,
  `cZ` float NOT NULL,
  `cRX` float NOT NULL,
  `cRY` float NOT NULL,
  `cRZ` float NOT NULL,
  `oX` float NOT NULL,
  `oY` float NOT NULL,
  `oZ` float NOT NULL,
  `oRX` float NOT NULL,
  `oRY` float NOT NULL,
  `oRZ` float NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `gstations`
--

CREATE TABLE `gstations` (
  `id` int(11) NOT NULL DEFAULT 0,
  `stock` int(11) NOT NULL DEFAULT 10000,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `gstations`
--

INSERT INTO `gstations` (`id`, `stock`, `posx`, `posy`, `posz`) VALUES
(0, 7180, -98.9337, -1171.81, 2.46843),
(1, 8385, -94.5385, -1161.44, 2.22567),
(4, 1295, 1944.82, -1768.78, 13.3906),
(5, 1335, 1938.9, -1776.77, 13.3906),
(6, 2835, 1007.47, -939.927, 42.1797),
(7, 8965, 1000.57, -933.849, 42.1797),
(2, 495, 653.034, -569.04, 16.3359),
(3, 740, 659.08, -559.794, 16.3359),
(8, 10000, -1605.56, -2714.4, 48.5391),
(9, 1025, 2205.29, 2474.48, 10.8203),
(10, 1020, 2195.15, 2474.17, 10.8203),
(11, 960, 2115.34, 922.522, 10.8203),
(12, 1060, 2115.12, 911.409, 10.8203),
(13, 1010, 1596.66, 2196.43, 10.8203),
(14, 1030, 1596.22, 2207.29, 10.8203),
(15, 1025, -1327.71, 2683.28, 50.0625),
(16, 1020, -1328.66, 2672.09, 50.0625),
(17, 1035, -1478.1, 1863.15, 32.6328),
(18, 1030, -1466.77, 1864.02, 32.6328),
(19, 10035, 1381.25, 457.612, 19.9428),
(20, 1040, -1674.6, 412.403, 7.17969),
(21, 1015, -1681.74, 418.613, 7.17969),
(22, 1025, 622.205, 1679.58, 6.99219),
(23, 1010, 615.111, 1689.98, 6.99219),
(24, 1000, 608.028, 1700.27, 6.99219),
(25, 1010, -2244.71, -2561.46, 31.5266);

-- --------------------------------------------------------

--
-- Table structure for table `houses`
--

CREATE TABLE `houses` (
  `ID` int(11) NOT NULL,
  `owner` varchar(50) NOT NULL DEFAULT '-',
  `owner2` varchar(50) NOT NULL DEFAULT '-',
  `address` varchar(50) DEFAULT 'None',
  `price` int(11) NOT NULL DEFAULT 500000,
  `type` int(11) NOT NULL DEFAULT 1,
  `locked` int(11) NOT NULL DEFAULT 1,
  `money` int(11) NOT NULL DEFAULT 0,
  `component` int(11) NOT NULL DEFAULT 0,
  `material` int(11) NOT NULL DEFAULT 0,
  `marijuana` int(11) NOT NULL DEFAULT 0,
  `ephedrine` int(11) NOT NULL DEFAULT 0,
  `cocaine` int(11) NOT NULL DEFAULT 0,
  `meth` int(11) NOT NULL DEFAULT 0,
  `houseint` int(11) NOT NULL DEFAULT 0,
  `extposx` float NOT NULL DEFAULT 0,
  `extposy` float NOT NULL DEFAULT 0,
  `extposz` float NOT NULL DEFAULT 0,
  `extposa` float NOT NULL DEFAULT 0,
  `intposx` float NOT NULL DEFAULT 0,
  `intposy` float NOT NULL DEFAULT 0,
  `intposz` float NOT NULL DEFAULT 0,
  `intposa` float NOT NULL DEFAULT 0,
  `visit` bigint(16) DEFAULT 0,
  `houseWeapon1` int(12) DEFAULT 0,
  `houseAmmo1` int(12) DEFAULT 0,
  `houseWeapon2` int(12) DEFAULT 0,
  `houseAmmo2` int(12) DEFAULT 0,
  `houseWeapon3` int(12) DEFAULT 0,
  `houseAmmo3` int(12) DEFAULT 0,
  `houseWeapon4` int(12) DEFAULT 0,
  `houseAmmo4` int(12) DEFAULT 0,
  `houseWeapon5` int(12) DEFAULT 0,
  `houseAmmo5` int(12) DEFAULT 0,
  `houseWeapon6` int(12) DEFAULT 0,
  `houseAmmo6` int(12) DEFAULT 0,
  `houseWeapon7` int(12) DEFAULT 0,
  `houseAmmo7` int(12) DEFAULT 0,
  `houseWeapon8` int(12) DEFAULT 0,
  `houseAmmo8` int(12) DEFAULT 0,
  `houseWeapon9` int(12) DEFAULT 0,
  `houseAmmo9` int(12) DEFAULT 0,
  `houseWeapon10` int(12) DEFAULT 0,
  `houseAmmo10` int(12) DEFAULT 0,
  `storage_x` float NOT NULL DEFAULT 0,
  `storage_y` float NOT NULL DEFAULT 0,
  `storage_z` float NOT NULL DEFAULT 0,
  `storage_a` float NOT NULL DEFAULT 0,
  `storage_int` int(11) NOT NULL DEFAULT 0,
  `storage_vw` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `houses`
--

INSERT INTO `houses` (`ID`, `owner`, `owner2`, `address`, `price`, `type`, `locked`, `money`, `component`, `material`, `marijuana`, `ephedrine`, `cocaine`, `meth`, `houseint`, `extposx`, `extposy`, `extposz`, `extposa`, `intposx`, `intposy`, `intposz`, `intposa`, `visit`, `houseWeapon1`, `houseAmmo1`, `houseWeapon2`, `houseAmmo2`, `houseWeapon3`, `houseAmmo3`, `houseWeapon4`, `houseAmmo4`, `houseWeapon5`, `houseAmmo5`, `houseWeapon6`, `houseAmmo6`, `houseWeapon7`, `houseAmmo7`, `houseWeapon8`, `houseAmmo8`, `houseWeapon9`, `houseAmmo9`, `houseWeapon10`, `houseAmmo10`, `storage_x`, `storage_y`, `storage_z`, `storage_a`, `storage_int`, `storage_vw`) VALUES
(0, 'Thomas_Buscetta', '-', 'Santa Maria Beach', 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 9, 364.365, -2051.78, 8.01562, 168.785, 260.85, 1237.24, 1084.26, 85.69, 1800530668, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(1, 'Thomas_Buscetta', '-', 'Santa Maria Beach', 1, 2, 1, 0, 0, 0, 0, 0, 0, 0, 6, 360.966, -2051.58, 8.01562, 331.814, 2196.85, -1204.25, 1049.02, 84.7, 1800530685, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(2, 'Thomas_Buscetta', '-', 'Santa Maria Beach', 1, 3, 0, 0, 0, 0, 0, 0, 0, 0, 12, 357.159, -2052.29, 8.01562, 153.069, 2324.53, -1149.54, 1050.71, 353.78, 1800530695, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2338.12, -1141.69, 1054.3, 112.453, 12, 2);

-- --------------------------------------------------------

--
-- Table structure for table `house_storage_items`
--

CREATE TABLE `house_storage_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `house_id` int(11) NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `interior_instances`
--

CREATE TABLE `interior_instances` (
  `id` int(10) UNSIGNED NOT NULL,
  `cid` smallint(5) UNSIGNED NOT NULL,
  `world` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_by` varchar(24) NOT NULL DEFAULT '',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `interior_instances`
--

INSERT INTO `interior_instances` (`id`, `cid`, `world`, `created_by`, `created_at`) VALUES
(1, 93, 1500000001, 'pect', '2026-12-25 01:58:32');

-- --------------------------------------------------------

--
-- Table structure for table `inventory`
--

CREATE TABLE `inventory` (
  `ID` int(12) DEFAULT 0,
  `invID` int(12) NOT NULL,
  `invItem` varchar(32) DEFAULT NULL,
  `invModel` int(12) DEFAULT 0,
  `invQuantity` int(12) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `inventory`
--

INSERT INTO `inventory` (`ID`, `invID`, `invItem`, `invModel`, `invQuantity`) VALUES
(1, 1, 'Sprunk', 2958, 28),
(1, 2, 'Snack', 2768, 30),
(11, 5, 'Sprunk', 2958, 10),
(11, 6, 'Snack', 2768, 10),
(21, 7, 'Sprunk', 2958, 10),
(21, 8, 'Snack', 2768, 10),
(3, 9, 'Sprunk', 2958, 10),
(3, 10, 'Snack', 2768, 10),
(23, 11, 'Sprunk', 2958, 10),
(23, 12, 'Snack', 2768, 10),
(14, 13, 'Phone', 18867, 1),
(14, 14, 'Portable Radio', 19942, 1),
(14, 15, 'Muriatic', 1580, 1),
(14, 16, 'Boombox', 2226, 1),
(24, 17, 'Sprunk', 2958, 10),
(24, 18, 'Snack', 2768, 10),
(25, 19, 'Sprunk', 2958, 10),
(25, 20, 'Snack', 2768, 10),
(1, 21, 'Phone', 18867, 2),
(1, 22, 'Portable Radio', 19942, 1),
(1, 23, 'Boombox', 2226, 1),
(27, 24, 'Phone', 18867, 1),
(6, 25, 'Phone', 18867, 2),
(6, 26, 'Portable Radio', 19942, 1),
(6, 27, 'Boombox', 2226, 1),
(6, 28, 'Muriatic', 1580, 1),
(28, 29, 'Sprunk', 2958, 10),
(28, 30, 'Snack', 2768, 10),
(10, 31, 'Phone', 18867, 1),
(10, 32, 'Portable Radio', 19942, 1),
(10, 33, 'Water', 2958, 1),
(29, 34, 'Sprunk', 2958, 1),
(29, 35, 'Snack', 2768, 8),
(12, 36, 'Phone', 18867, 1),
(29, 37, 'Phone', 18867, 1),
(12, 38, 'Boombox', 2226, 1),
(19, 39, 'Phone', 18867, 1),
(19, 40, 'Portable Radio', 19942, 1),
(19, 41, 'Boombox', 2226, 1),
(30, 42, 'Sprunk', 2958, 10),
(30, 43, 'Snack', 2768, 10),
(30, 44, 'Phone', 18867, 1),
(15, 45, 'Phone', 18867, 4),
(15, 46, 'Portable Radio', 19942, 1),
(15, 48, 'Snack', 2768, 31),
(15, 49, 'Water', 2958, 36),
(17, 50, 'Phone', 18867, 1),
(17, 51, 'Portable Radio', 19942, 1),
(17, 52, 'Boombox', 2226, 1),
(26, 53, 'Phone', 18867, 1),
(26, 54, 'Boombox', 2226, 1),
(26, 55, 'Portable Radio', 19942, 1),
(32, 56, 'Portable Radio', 19942, 1),
(17, 57, 'Sprunk', 13562, 96),
(17, 58, 'Patty Burger', 2703, 93),
(36, 60, 'Snack', 2768, 6),
(37, 61, 'Sprunk', 2958, 10),
(37, 62, 'Snack', 2768, 10),
(41, 63, 'Sprunk', 2958, 10),
(41, 64, 'Snack', 2768, 11),
(5, 65, 'Phone', 18867, 5),
(42, 67, 'Sprunk', 2958, 10),
(42, 68, 'Snack', 2768, 10),
(40, 69, 'Sprunk', 2958, 10),
(40, 70, 'Snack', 2768, 13),
(40, 76, 'Phone', 18867, 1),
(40, 77, 'Portable Radio', 19942, 1),
(41, 78, 'Phone', 18867, 1),
(44, 80, 'Snack', 2768, 5),
(41, 81, 'Portable Radio', 19942, 1),
(40, 82, 'Water', 2958, 2),
(41, 83, 'Water', 2958, 1),
(46, 84, 'Phone', 18867, 1),
(43, 85, 'Phone', 18867, 1),
(46, 86, 'Boombox', 2226, 1),
(43, 87, 'Portable Radio', 19942, 1),
(43, 88, 'Fuel Can', 1650, 1),
(43, 89, 'Snack', 2768, 1),
(5, 90, 'Snack', 2768, 33),
(48, 92, 'Sprunk', 2958, 10),
(36, 93, 'Portable Radio', 19942, 1),
(36, 94, 'Phone', 18867, 1),
(49, 95, 'Sprunk', 2958, 10),
(49, 96, 'Snack', 2768, 10),
(50, 97, 'Sprunk', 2958, 10),
(50, 98, 'Snack', 2768, 10),
(3, 100, 'Phone', 18867, 1),
(51, 101, 'Sprunk', 2958, 10),
(51, 102, 'Snack', 2768, 10),
(19, 104, 'Sprunk', 13562, 10),
(19, 105, 'Patty Burger', 2703, 17),
(11, 106, 'Phone', 18867, 1),
(11, 107, 'Boombox', 2226, 1),
(52, 108, 'Sprunk', 2958, 10),
(52, 109, 'Snack', 2768, 10),
(51, 110, 'Phone', 18867, 1),
(51, 111, 'Portable Radio', 19942, 1),
(51, 112, 'Muriatic', 1580, 1),
(53, 113, 'Sprunk', 2958, 10),
(53, 114, 'Snack', 2768, 10),
(54, 115, 'Sprunk', 2958, 10),
(54, 116, 'Snack', 2768, 14),
(45, 117, 'Phone', 18867, 1),
(52, 118, 'Phone', 18867, 1),
(52, 119, 'Portable Radio', 19942, 1),
(54, 120, 'Phone', 18867, 1),
(54, 121, 'Portable Radio', 19942, 1),
(54, 122, 'Boombox', 2226, 1),
(54, 123, 'Muriatic', 1580, 1),
(45, 124, 'Portable Radio', 19942, 1),
(55, 125, 'Boombox', 2226, 1),
(55, 126, 'Phone', 18867, 1),
(55, 127, 'Portable Radio', 19942, 1),
(55, 128, 'Water', 2958, 1),
(38, 129, 'Phone', 18867, 1),
(38, 130, 'Portable Radio', 19942, 1),
(38, 131, 'Boombox', 2226, 1),
(4, 132, 'Phone', 18867, 1),
(4, 133, 'Portable Radio', 19942, 1),
(4, 134, 'Snack', 2768, 1),
(4, 135, 'Water', 2958, 2),
(58, 136, 'Sprunk', 2958, 10),
(58, 137, 'Snack', 2768, 10),
(58, 138, 'Phone', 18867, 1),
(54, 139, 'Water', 2958, 3),
(5, 140, 'Water', 2958, 40),
(15, 141, 'Fuel Can', 1650, 1),
(5, 142, 'Fuel Can', 1650, 1),
(16, 143, 'Phone', 18867, 1),
(5, 144, 'Boombox', 2226, 1),
(16, 145, 'Snack', 2768, 18),
(16, 146, 'Water', 2958, 19),
(59, 147, 'Portable Radio', 19942, 1),
(60, 150, 'Sprunk', 2958, 10),
(61, 151, 'Sprunk', 2958, 10),
(45, 152, 'Snack', 2768, 13),
(45, 153, 'Water', 2958, 7),
(16, 154, 'Portable Radio', 19942, 1),
(1, 155, 'Antidepressant', 1575, 19),
(1, 157, 'Fish Rod', 18632, 1),
(1, 158, 'Bait', 19566, 50),
(1, 159, 'Medicine', 1575, 6),
(1, 161, 'Backpack', 3026, 1);

-- --------------------------------------------------------

--
-- Table structure for table `inventory_farm_legacy_backup`
--

CREATE TABLE `inventory_farm_legacy_backup` (
  `player_id` int(10) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `migrated` tinyint(1) NOT NULL DEFAULT 0,
  `source_cleared` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jobprice`
--

CREATE TABLE `jobprice` (
  `id` int(11) NOT NULL DEFAULT 0,
  `sjforklift` int(11) NOT NULL DEFAULT 10,
  `sjmower` int(11) NOT NULL DEFAULT 10,
  `sjsweeper` int(11) NOT NULL DEFAULT 10,
  `sjbus` int(11) NOT NULL DEFAULT 10,
  `sjtrashmaster` int(11) NOT NULL DEFAULT 10,
  `jobpizza` int(11) NOT NULL DEFAULT 10,
  `jobbutcher` int(11) NOT NULL DEFAULT 10,
  `jobpemerassusu` int(11) NOT NULL DEFAULT 10,
  `jobreflenish` int(11) NOT NULL DEFAULT 10,
  `jobtrucker` int(11) NOT NULL DEFAULT 10,
  `drugdealer1` int(11) NOT NULL DEFAULT 500,
  `drugdealer2` int(11) NOT NULL DEFAULT 500,
  `drugdealer3` int(11) NOT NULL DEFAULT 500,
  `jobminer` int(11) NOT NULL DEFAULT 10,
  `production1` int(11) NOT NULL DEFAULT 10,
  `production2` int(11) NOT NULL DEFAULT 10,
  `production3` int(11) NOT NULL DEFAULT 10,
  `hauling1` int(11) NOT NULL DEFAULT 10,
  `hauling2` int(11) NOT NULL DEFAULT 10,
  `hauling3` int(11) NOT NULL DEFAULT 10,
  `factionprice` int(11) NOT NULL DEFAULT 10
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `jobprice`
--

INSERT INTO `jobprice` (`id`, `sjforklift`, `sjmower`, `sjsweeper`, `sjbus`, `sjtrashmaster`, `jobpizza`, `jobbutcher`, `jobpemerassusu`, `jobreflenish`, `jobtrucker`, `drugdealer1`, `drugdealer2`, `drugdealer3`, `jobminer`, `production1`, `production2`, `production3`, `hauling1`, `hauling2`, `hauling3`, `factionprice`) VALUES
(0, 450, 250, 175, 250, 40, 200, 275, 250, 250, 20, 87, 55, 85, 330, 125, 150, 200, 1250, 1230, 1150, 270);

-- --------------------------------------------------------

--
-- Table structure for table `lockers`
--

CREATE TABLE `lockers` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `lockers_faction_legacy_backup`
--

CREATE TABLE `lockers_faction_legacy_backup` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `lockers_faction_legacy_backup`
--

INSERT INTO `lockers_faction_legacy_backup` (`id`, `type`, `posx`, `posy`, `posz`, `interior`) VALUES
(0, 1, 221.001, 110.211, 1003.22, 10),
(1, 3, 221.519, 110.171, 1003.22, 10),
(2, 2, 890.539, 259.053, 1289.98, 0),
(3, 4, 2372.65, -271.859, 1305.4, 0),
(4, 5, -4117.61, 863.857, 10.0257, 0),
(6, 5, 327.701, -1832.72, 4.41747, 0);

-- --------------------------------------------------------

--
-- Table structure for table `loglogin`
--

CREATE TABLE `loglogin` (
  `no` int(11) NOT NULL,
  `username` varchar(40) NOT NULL DEFAULT 'None',
  `reg_id` int(11) NOT NULL DEFAULT 0,
  `password` varchar(40) NOT NULL DEFAULT 'None',
  `time` varchar(40) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `loglogin`
--

INSERT INTO `loglogin` (`no`, `username`, `reg_id`, `password`, `time`) VALUES
(216, 'pectoree', 1, 'akunkecil', '2026-12-14 09:33:36'),
(217, 'pectoree', 1, 'akunkecil', '2026-12-14 09:49:45'),
(218, 'pectoree', 1, 'akunkecil', '2026-12-14 10:00:46'),
(219, 'pectoree', 1, 'akunkecil', '2026-12-14 10:14:09'),
(220, 'pectoree', 1, 'akunkecil', '2026-12-14 15:58:18'),
(221, 'pectoree', 1, 'akunkecil', '2026-12-14 18:12:53'),
(222, 'pectoree', 1, 'akunkecil', '2026-12-14 18:30:31'),
(223, 'pectoree', 1, 'akunkecil', '2026-12-14 19:00:42'),
(224, 'pectoree', 1, 'akunkecil', '2026-12-14 19:23:16'),
(225, 'pectoree', 1, 'akunkecil', '2026-12-14 19:29:06'),
(226, 'pectoree', 1, 'akunkecil', '2026-12-14 19:57:23'),
(227, 'pectoree', 1, 'akunkecil', '2026-12-15 00:08:31'),
(228, 'pectoree', 1, 'akunkecil', '2026-12-15 00:15:05'),
(229, 'pectoree', 1, 'akunkecil', '2026-12-15 00:30:28'),
(230, 'pectoree', 1, 'akunkecil', '2026-12-15 00:38:34'),
(231, 'pectoree', 1, 'akunkecil', '2026-12-15 01:44:19'),
(232, 'pectoree', 1, 'akunkecil', '2026-12-15 01:57:01'),
(233, 'pectoree', 1, 'akunkecil', '2026-12-15 09:40:16'),
(234, 'pectoree', 1, 'akunkecil', '2026-12-15 09:55:43'),
(235, 'pectoree', 1, 'akunkecil', '2026-12-15 10:16:00'),
(236, 'pectoree', 1, 'akunkecil', '2026-12-15 10:16:24'),
(237, 'pectoree', 1, 'akunkecil', '2026-12-15 12:42:44'),
(238, 'pectoree', 1, 'akunkecil', '2026-12-15 13:07:06'),
(239, 'pectoree', 1, 'akunkecil', '2026-12-15 14:56:58'),
(240, 'pectoree', 1, 'akunkecil', '2026-12-15 15:34:04'),
(241, 'pectoree', 1, 'akunkecil', '2026-12-15 16:06:36'),
(242, 'pectoree', 1, 'akunkecil', '2026-12-15 16:34:10'),
(243, 'pectoree', 1, 'akunkecil', '2026-12-15 16:55:52'),
(244, 'pectoree', 1, 'akunkecil', '2026-12-15 21:14:13'),
(245, 'pectoree', 1, 'akunkecil', '2026-12-16 00:01:12'),
(246, 'pectoree', 1, 'akunkecil', '2026-12-16 00:03:23'),
(247, 'pectoree', 1, 'akunkecil', '2026-12-16 00:06:07'),
(248, 'pectoree', 1, 'akunkecil', '2026-12-16 00:21:44'),
(249, 'pectoree', 1, 'akunkecil', '2026-12-16 01:31:47'),
(250, 'pectoree', 1, 'akunkecil', '2026-12-16 01:32:33'),
(251, 'pectoree', 1, 'akunkecil', '2026-12-16 01:32:59'),
(252, 'pectoree', 1, 'akunkecil', '2026-12-16 01:59:47'),
(253, 'pectoree', 1, 'akunkecil', '2026-12-16 13:58:11'),
(254, 'pectoree', 1, 'akunkecil', '2026-12-16 14:10:53'),
(255, 'pectoree', 1, 'akunkecil', '2026-12-16 14:33:05'),
(256, 'pectoree', 1, 'akunkecil', '2026-12-16 14:46:33'),
(257, 'pectoree', 1, 'akunkecil', '2026-12-17 03:02:15'),
(258, 'pectoree', 1, 'akunkecil', '2026-12-17 03:02:47'),
(259, 'pectoree', 1, 'akunkecil', '2026-12-17 03:03:13'),
(260, 'pectoree', 1, 'akunkecil', '2026-12-17 03:12:49'),
(261, 'pectoree', 1, 'akunkecil', '2026-12-17 03:21:42'),
(262, 'pectoree', 1, 'akunkecil', '2026-12-17 11:37:54'),
(263, 'pectoree', 1, 'akunkecil', '2026-12-17 12:20:31'),
(264, 'pectoree', 1, 'akunkecil', '2026-12-17 12:41:07'),
(265, 'pectoree', 1, 'akunkecil', '2026-12-17 12:42:28'),
(266, 'pectoree', 1, 'akunkecil', '2026-12-17 13:17:38'),
(267, 'pectoree', 1, 'akunkecil', '2026-12-17 13:19:31'),
(268, 'pectoree', 1, 'akunkecil', '2026-12-17 15:18:41'),
(269, 'pectoree', 1, 'akunkecil', '2026-12-18 01:22:22'),
(270, 'pectoree', 1, 'akunkecil', '2026-12-18 14:46:03'),
(271, 'pectoree', 1, 'akunkecil', '2026-12-18 15:17:22'),
(272, 'pectoree', 1, 'akunkecil', '2026-12-18 15:25:13'),
(273, 'pectoree', 1, 'akunkecil', '2026-12-19 12:01:53'),
(274, 'pectoree', 1, 'akunkecil', '2026-12-19 12:26:15'),
(275, 'pectoree', 1, 'akunkecil', '2026-12-19 13:35:23'),
(276, 'pectoree', 1, 'akunkecil', '2026-12-19 13:37:18'),
(277, 'pectoree', 1, 'akunkecil', '2026-12-19 22:17:16'),
(278, 'pectoree', 1, 'akunkecil', '2026-12-19 23:00:32'),
(279, 'pectoree', 1, 'akunkecil', '2026-12-20 10:50:19'),
(280, 'pectoree', 1, 'akunkecil', '2026-12-20 11:16:37'),
(281, 'pectoree', 1, 'akunkecil', '2026-12-20 11:17:12'),
(282, 'pectoree', 1, 'akunkecil', '2026-12-20 11:23:44'),
(283, 'pectoree', 1, 'akunkecil', '2026-12-20 11:43:10'),
(284, 'pectoree', 1, 'akunkecil', '2026-12-20 12:55:11'),
(285, 'pectoree', 1, 'akunkecil', '2026-12-20 12:57:07'),
(286, 'pectoree', 1, 'akunkecil', '2026-12-20 14:00:25'),
(287, 'pectoree', 1, 'akunkecil', '2026-12-20 15:50:30'),
(288, 'pectoree', 1, 'akunkecil', '2026-12-20 16:14:45'),
(289, 'pectoree', 1, 'akunkecil', '2026-12-20 16:34:54'),
(290, 'pectoree', 1, 'akunkecil', '2026-12-20 16:47:14'),
(291, 'pectoree', 1, 'akunkecil', '2026-12-20 16:59:40'),
(292, 'pectoree', 1, 'akunkecil', '2026-12-20 17:59:17'),
(293, 'pectoree', 1, 'akunkecil', '2026-12-20 18:19:29'),
(294, 'pectoree', 1, 'akunkecil', '2026-12-20 18:31:12'),
(295, 'pectoree', 1, 'akunkecil', '2026-12-20 19:05:28'),
(296, 'pectoree', 1, 'akunkecil', '2026-12-20 19:17:16'),
(297, 'pectoree', 1, 'akunkecil', '2026-12-20 23:00:30'),
(298, 'pectoree', 1, 'akunkecil', '2026-12-20 23:01:04'),
(299, 'pectoree', 1, 'akunkecil', '2026-12-20 23:27:56'),
(300, 'pectoree', 1, 'akunkecil', '2026-12-21 21:41:01'),
(301, 'pectoree', 1, 'akunkecil', '2026-12-21 21:53:45'),
(302, 'pectoree', 1, 'akunkecil', '2026-12-21 22:31:29'),
(303, 'pectoree', 1, 'akunkecil', '2026-12-21 23:13:22'),
(304, 'pectoree', 1, 'akunkecil', '2026-12-22 12:53:16'),
(305, 'pectoree', 1, 'akunkecil', '2026-12-22 16:23:40'),
(306, 'pectoree', 1, 'akunkecil', '2026-12-22 19:01:01'),
(307, 'pectoree', 1, 'akunkecil', '2026-12-22 20:46:41'),
(308, 'pectoree', 1, 'akunkecil', '2026-12-24 18:16:42'),
(309, 'pectoree', 1, 'akunkecil', '2026-12-24 18:24:54'),
(310, 'pectoree', 1, 'akunkecil', '2026-12-24 19:09:53'),
(311, 'pectoree', 1, 'akunkecil', '2026-12-24 19:26:31'),
(312, 'pectoree', 1, 'akunkecil', '2026-12-25 00:19:17'),
(313, 'pectoree', 1, 'akunkecil', '2026-12-25 02:23:42'),
(314, 'pectoree', 1, 'akunkecil', '2026-12-25 03:40:52'),
(315, 'pectoree', 1, 'akunkecil', '2026-12-25 03:53:53'),
(316, 'pectoree', 1, 'akunkecil', '2026-12-25 09:56:43'),
(317, 'pectoree', 1, 'akunkecil', '2026-12-25 16:14:38'),
(318, 'pectoree', 1, 'akunkecil', '2026-12-25 17:45:23'),
(319, 'pectoree', 1, 'akunkecil', '2026-12-25 18:20:01'),
(320, 'pectoree', 1, 'akunkecil', '2026-12-25 19:36:48'),
(321, 'pectoree', 1, 'akunkecil', '2026-12-26 10:24:22'),
(322, 'pectoree', 1, 'akunkecil', '2026-12-26 11:50:06'),
(323, 'pectoree', 1, 'akunkecil', '2026-12-26 14:28:14');

-- --------------------------------------------------------

--
-- Table structure for table `logpay`
--

CREATE TABLE `logpay` (
  `player` varchar(40) NOT NULL DEFAULT 'None',
  `playerid` int(11) NOT NULL DEFAULT 0,
  `toplayer` varchar(40) NOT NULL DEFAULT 'None',
  `toplayerid` int(11) NOT NULL DEFAULT 0,
  `ammount` int(11) NOT NULL DEFAULT 0,
  `time` bigint(15) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `logstaff`
--

CREATE TABLE `logstaff` (
  `command` varchar(50) NOT NULL,
  `admin` varchar(50) NOT NULL,
  `adminid` int(11) NOT NULL,
  `player` varchar(50) NOT NULL DEFAULT '*',
  `playerid` int(11) NOT NULL DEFAULT -1,
  `str` varchar(50) NOT NULL DEFAULT '*',
  `time` bigint(15) UNSIGNED NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `logstaff`
--

INSERT INTO `logstaff` (`command`, `admin`, `adminid`, `player`, `playerid`, `str`, `time`) VALUES
('SETVIP', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '3(0 days)', 1797351812),
('SETMONEY', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '10000', 1797401900),
('SETMONEY', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '5000', 1797928237),
('SETMONEY', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '1000', 1797928254),
('SETMONEY', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '10000', 1797928289),
('SETLEADER', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '1', 1798164161),
('SETLEADER', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '1', 1798187051),
('SETLEADER', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '1', 1798199385),
('SETLEADER', 'Thomas_Buscetta(pect)', 1, 'Thomas_Buscetta', 1, '1', 1798252449);

-- --------------------------------------------------------

--
-- Table structure for table `mappingingame`
--

CREATE TABLE `mappingingame` (
  `id` int(11) NOT NULL,
  `objectmodel` int(8) NOT NULL DEFAULT 0,
  `posx` float NOT NULL,
  `posy` float NOT NULL,
  `posz` float NOT NULL,
  `posrx` float NOT NULL,
  `posry` float NOT NULL,
  `posrz` float NOT NULL,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `mappingingame`
--

INSERT INTO `mappingingame` (`id`, `objectmodel`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`, `interior`, `world`) VALUES
(0, 3041, 1996.31, -2065.57, 12.5469, 0, 0, -90.1999, 0, 0),
(1, 2115, 962.563, 2123.44, 1010.02, 0, 0, 90.4, 1, 0),
(2, 2115, 962.581, 2126.8, 1010.02, 0, 0, 89.8, 1, 0),
(3, 2115, 962.542, 2132.65, 1010.02, 0, 0, 89.9, 1, 0),
(4, 2115, 962.557, 2136.03, 1010.02, 0, 0, 89.8, 1, 0),
(5, 2115, 962.576, 2142.36, 1010.02, 0, 0, 89.6, 1, 0),
(6, 2806, 962.606, 2142.82, 1010.92, 0, 0, 0, 1, 0),
(7, 2806, 962.555, 2136.46, 1010.91, 0, 0, 0, 1, 0),
(8, 2806, 962.534, 2133.08, 1010.89, 0, 0, 0, 1, 0),
(9, 2806, 962.625, 2127.35, 1010.91, 0, 0, 0, 1, 0),
(10, 2806, 962.527, 2123.91, 1010.93, 0, 0, 0, 1, 0),
(11, 2912, 942.319, 2127.59, 1011.17, 0, 0, 0, 1, 0),
(12, 2912, 942.44, 2129.3, 1011.2, 0, 0, 0, 1, 0),
(13, 2912, 942.19, 2124.58, 1011.23, 0, 0, 0, 1, 0),
(14, 2912, 942.659, 2131.09, 1011.21, 0, 0, 0, 1, 0),
(15, 939, 933.603, 2123.64, 1012.43, 0, 0, -89.8, 1, 0),
(16, 19456, 946.272, 2140.5, 1011.73, 89.8, 0, 90, 1, 0),
(17, 19456, 937.1, 2140.51, 1011.84, -90, 0, 89.5, 1, 0),
(18, 19456, 940.144, 2140.66, 1010.03, 90.2, 0, 90.1, 1, 0),
(19, 19456, 943.582, 2140.66, 1010.02, -90.4, 0, -90.2, 1, 0),
(20, 1215, 1280.02, -1551.22, 13.0047, 0, 0, 0, 0, 0),
(21, 1723, 1280.06, -1536.49, 12.5028, 0, 0, 89.8999, 0, 0),
(22, 19454, 1456.67, -680.12, 95.44, 0, 0, 0, 0, 0),
(23, 19632, 197.319, -1398.37, 49.0164, 0, 0, 0, 0, 0),
(24, 1814, 1282.14, -1536.04, 12.5267, 0, 0, 89.5, 0, 0),
(25, 19823, 1281.42, -1534.95, 13.0237, 0, 0, 0, 0, 0),
(26, 18648, 1456.63, -680.513, 97.15, 0, 0, 0, 0, 0),
(27, 984, 1456.6, -687.44, 95.06, 0, 0, 0, 0, 0),
(28, 984, 1456.57, -676.434, 95.0499, 0, 0, 0, 0, 0),
(29, 984, 1456.61, -663.435, 95.05, 0, 0, 0, 0, 0),
(30, 2607, 1478.17, -674.807, 94.13, 0, 0, -87.9, 0, 0),
(31, 1959, 1478.21, -675.417, 94.51, 0, 0, 92.5, 0, 0),
(32, 19994, 1479.43, -674.566, 93.75, 0, 0, -85.9, 0, 0),
(33, 19447, 0.758814, -5.44295, 998.319, 0.100001, 91.7, 90.2, 2, 0),
(34, 19447, 2.74898, 1.00423, 998.339, 0, -91.3, 0, 2, 0),
(35, 19447, 2.57369, -1.53257, 1000.11, 0, 0, 0, 2, 0),
(36, 19447, 0.904382, -6.35264, 1000.16, 0, 0, -89.8, 2, 0),
(37, 19447, -1.88342, -1.55727, 999.702, 0, 0, -0.400004, 2, 0),
(38, 19447, -2.36929, 0.948863, 998.3, 0, 90.1, 0, 2, 0),
(39, 19447, 0.653065, 6.99983, 998.228, 0, -91.6, -90.5, 2, 0),
(40, 19447, 2.57578, 4.32482, 1000.05, 0, 0, 0, 2, 0),
(41, 19447, 0.608318, 7.68807, 1000.37, 0, 0, -89.9, 2, 0),
(42, 19447, -1.93076, 7.84426, 999.746, 0, 0, 0, 2, 0),
(43, 19447, 2340.59, -1182.45, 1028.75, 0, 0, 0, 5, 0),
(44, 19447, 2342.79, -1179.36, 1028.58, 0, 0, 90, 5, 0),
(45, 1723, 198.748, -1394.78, 49.095, 0, 0, -35, 0, 0),
(46, 1723, 194.63, -1396.99, 48.9747, 0, 0, 49.5, 0, 0),
(47, 1723, 200.732, -1399, 49.1306, 0, 0, -123.6, 0, 0),
(48, 2047, 207.936, -1397.94, 50.7502, 0, 0, -112.9, 0, 0),
(49, 14467, 194.947, -1401.35, 50.9982, 0, 0, 134.8, 0, 0),
(51, 1723, 1488.44, -686.607, 93.75, 0, 0, 0, 0, 0),
(50, 1723, 1503.73, -686.704, 93.75, 0, 0, 0, 0, 0),
(52, 1814, 1504.27, -688.401, 93.75, 0, 0, 0, 0, 0),
(53, 1814, 1488.76, -688.346, 93.75, 0, 0, 0, 0, 0),
(56, 1814, 1524.94, -658.355, 93.75, 0, 0, 0, 0, 0),
(54, 1723, 1521.88, -658.046, 93.75, 0, 0, 0, 0, 0),
(55, 1723, 1527.1, -657.958, 93.75, 0, 0, 0, 0, 0),
(57, 1569, 1408.53, -21.9958, 5000.08, 0, 0, -9.80001, 1, 0),
(58, 1569, 1160.69, -1330.53, 30.4997, 0, 0, 0, 0, 0),
(59, 1569, 922.841, 263.075, 1288.98, 0, 0, 0, 0, 0),
(60, 1569, 1438.29, -1788.98, 32.3897, 0, 0, -89.9, 0, 0),
(61, 1569, 2369.47, -258.258, 1304.43, 0, 0, -90.4, 0, 0),
(62, 1569, 1145.4, -1329.25, 12.5386, 0, 0, -90, 0, 0),
(63, 1723, 1482.34, -1790.18, 155.733, 0, 0, -179.7, 0, 0),
(64, 18648, 337.96, -1523.3, 31.8952, 0, 0, -35.4, 0, 0),
(65, 3461, 332.045, -1529.5, 34.3388, 0, 0, 0, 0, 0),
(66, 3461, 341.53, -1516.4, 34.3283, 0, 0, 0, 0, 0),
(67, 19859, -1751.85, 1073.8, -25.1458, 0, 0, -90, 0, 0),
(69, 19148, 2060.76, 2353.22, -85.6852, 0, 0, -135.8, 0, 0),
(68, 4571, -1867.24, 58.9325, 990.255, 0, 0, 0, 14, 0),
(74, 19124, 1477.13, -1786.38, 153.779, 0, 0, 0, 0, 0),
(75, 19124, 1485.47, -1786.43, 153.769, 0, 0, 0, 0, 0),
(76, 19124, 1485.53, -1794.03, 153.789, 0, 0, 0, 0, 0),
(77, 19124, 1477.18, -1794.05, 153.799, 0, 0, 0, 0, 0),
(70, 1215, 1358.69, -1654.88, 13.1528, 0, 0, 0, 0, 0),
(71, 1215, 1358.69, -1647.29, 13.1194, 0, 0, 0, 0, 0),
(72, 1215, 1358.68, -1639.34, 13.1728, 0, 0, 0, 0, 0),
(73, 1294, 1376.01, -1657.65, 12.3828, 0, 0, 0, 0, 0),
(78, 1294, 1348.98, -1665.41, 12.5924, 0, 0, 88.9999, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `matext`
--

CREATE TABLE `matext` (
  `id` int(11) NOT NULL,
  `text` varchar(254) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL DEFAULT 'None',
  `size` int(11) NOT NULL DEFAULT 0,
  `color` int(11) NOT NULL DEFAULT 0,
  `bold` int(11) NOT NULL DEFAULT 0,
  `x` float DEFAULT 0,
  `y` float DEFAULT 0,
  `z` float DEFAULT 0,
  `rx` float DEFAULT 0,
  `ry` float DEFAULT 0,
  `rz` float DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `matext`
--

INSERT INTO `matext` (`id`, `text`, `size`, `color`, `bold`, `x`, `y`, `z`, `rx`, `ry`, `rz`, `interior`, `world`) VALUES
(12, 'APARTEMENT', 80, 2, 1, 338.382, -1521.4, 32.6394, 0, -30.6, -35.6048, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `npcfamily`
--

CREATE TABLE `npcfamily` (
  `id` int(11) NOT NULL,
  `owner` int(11) NOT NULL DEFAULT 0,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `material` int(11) NOT NULL DEFAULT 0,
  `marijuana` int(11) NOT NULL DEFAULT 0,
  `cocaine` int(11) NOT NULL DEFAULT 0,
  `meth` int(11) NOT NULL DEFAULT 0,
  `price0` int(11) NOT NULL DEFAULT 0,
  `price1` int(11) NOT NULL DEFAULT 0,
  `price2` int(11) NOT NULL DEFAULT 0,
  `price3` int(11) NOT NULL DEFAULT 0,
  `price4` int(11) NOT NULL DEFAULT 0,
  `price5` int(11) NOT NULL DEFAULT 0,
  `price6` int(11) NOT NULL DEFAULT 0,
  `price7` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `payphone`
--

CREATE TABLE `payphone` (
  `id` int(11) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  `price` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posrx` float DEFAULT 0,
  `posry` float DEFAULT 0,
  `posrz` float DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pedagang`
--

CREATE TABLE `pedagang` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `gandum` int(11) NOT NULL DEFAULT 0,
  `daging` int(11) NOT NULL DEFAULT 0,
  `susuolah` int(11) NOT NULL DEFAULT 0,
  `burger` int(11) NOT NULL DEFAULT 0,
  `roti` int(11) NOT NULL DEFAULT 0,
  `steak` int(11) NOT NULL DEFAULT 0,
  `milk` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pedagang`
--

INSERT INTO `pedagang` (`id`, `type`, `posx`, `posy`, `posz`, `interior`, `gandum`, `daging`, `susuolah`, `burger`, `roti`, `steak`, `milk`) VALUES
(0, 1, 325.33, -1830.93, 4.45803, 0, 0, 0, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `phonebook`
--

CREATE TABLE `phonebook` (
  `id` bigint(20) NOT NULL,
  `owner` int(11) DEFAULT 0,
  `cname` varchar(46) DEFAULT '',
  `cnumber` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `phonebook`
--

INSERT INTO `phonebook` (`id`, `owner`, `cname`, `cnumber`) VALUES
(1, 15, 'ido', 4636),
(2, 45, 'Vhanz Thimoty', 2786);

-- --------------------------------------------------------

--
-- Table structure for table `plants`
--

CREATE TABLE `plants` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `time` int(11) NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `players`
--

CREATE TABLE `players` (
  `reg_id` int(11) UNSIGNED NOT NULL,
  `username` varchar(24) NOT NULL DEFAULT '',
  `ucp_name` varchar(24) NOT NULL DEFAULT '',
  `adminname` varchar(24) NOT NULL DEFAULT 'None',
  `twittername` varchar(24) NOT NULL DEFAULT 'None',
  `ip` varchar(24) NOT NULL DEFAULT '',
  `password` char(64) NOT NULL DEFAULT '',
  `salt` char(16) NOT NULL DEFAULT '',
  `email` varchar(40) NOT NULL DEFAULT 'None',
  `admin` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `helper` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `level` int(11) UNSIGNED NOT NULL DEFAULT 1,
  `levelup` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `vip` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `vip_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `gold` int(11) NOT NULL DEFAULT 0,
  `reg_date` varchar(30) NOT NULL DEFAULT '',
  `last_login` varchar(30) NOT NULL DEFAULT '',
  `money` int(11) NOT NULL DEFAULT 0,
  `bmoney` int(11) NOT NULL DEFAULT 0,
  `brek` mediumint(8) UNSIGNED NOT NULL DEFAULT 0,
  `bankcard_expiry` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `invoice_count` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `phone` mediumint(11) UNSIGNED NOT NULL DEFAULT 0,
  `phonecredit` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `phonebook` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `gpsins` int(11) NOT NULL DEFAULT 0,
  `twtins` int(11) NOT NULL DEFAULT 0,
  `aonains` int(11) NOT NULL DEFAULT 0,
  `radarin` tinyint(1) NOT NULL DEFAULT 0,
  `radar_cooldown_until` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `wt` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `hours` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `minutes` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `seconds` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `paycheck` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `skin` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `facskin` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `gender` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `age` varchar(30) NOT NULL DEFAULT '',
  `indoor` mediumint(8) NOT NULL DEFAULT -1,
  `inbiz` mediumint(8) NOT NULL DEFAULT -1,
  `inhouse` mediumint(8) NOT NULL DEFAULT -1,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `posa` float NOT NULL DEFAULT 0,
  `interior` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `world` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `health` float NOT NULL DEFAULT 100,
  `armour` float NOT NULL DEFAULT 0,
  `hunger` smallint(5) NOT NULL DEFAULT 100,
  `energy` smallint(5) NOT NULL DEFAULT 100,
  `stress` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `sick` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `hospital` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `injured` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `duty` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dutytime` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `faction` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `factionrank` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `factionlead` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `family` tinyint(3) NOT NULL DEFAULT -1,
  `familyrank` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `workshop` tinyint(3) NOT NULL DEFAULT -1,
  `workshoprank` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `jail` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `jail_time` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `rehab` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `rehab_time` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `robbing` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `robbing_time` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `arrest` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `arrest_time` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `warn` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `job` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `job2` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `jobtime` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `sidejobtime` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `exitjob` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `taxitime` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `medicine` mediumint(8) NOT NULL DEFAULT 0,
  `medkit` mediumint(8) NOT NULL DEFAULT 0,
  `mask` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `helmet` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `fightingstyle` tinyint(3) UNSIGNED NOT NULL DEFAULT 4,
  `snack` mediumint(8) NOT NULL DEFAULT 0,
  `sprunk` mediumint(8) NOT NULL DEFAULT 0,
  `gas` mediumint(8) NOT NULL DEFAULT 0,
  `bandage` mediumint(8) NOT NULL DEFAULT 0,
  `gps` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `material` mediumint(8) NOT NULL DEFAULT 0,
  `component` mediumint(8) NOT NULL DEFAULT 0,
  `food` mediumint(8) NOT NULL DEFAULT 0,
  `seed` mediumint(8) NOT NULL DEFAULT 0,
  `potato` mediumint(8) NOT NULL DEFAULT 0,
  `wheat` mediumint(8) NOT NULL DEFAULT 0,
  `orange` mediumint(8) NOT NULL DEFAULT 0,
  `price1` mediumint(8) UNSIGNED NOT NULL DEFAULT 0,
  `price2` mediumint(8) UNSIGNED NOT NULL DEFAULT 0,
  `price3` mediumint(8) UNSIGNED NOT NULL DEFAULT 0,
  `price4` mediumint(8) UNSIGNED NOT NULL DEFAULT 0,
  `marijuana` mediumint(8) NOT NULL DEFAULT 0,
  `ephedrine` mediumint(11) NOT NULL DEFAULT 0,
  `cocaine` mediumint(11) NOT NULL DEFAULT 0,
  `meth` mediumint(11) NOT NULL DEFAULT 0,
  `muriatic` mediumint(11) NOT NULL DEFAULT 0,
  `plant` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `plant_time` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `fishtool` tinyint(3) NOT NULL DEFAULT 0,
  `fish` mediumint(8) NOT NULL DEFAULT 0,
  `fish_sell_txn` int(11) NOT NULL DEFAULT 0,
  `worm` mediumint(8) NOT NULL DEFAULT 0,
  `idcard` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `idcard_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `drivelic` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `drivelic_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `trucklic` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `trucklic_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `lumberlic` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `lumberlic_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `weaponlic` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `weaponlic_time` bigint(16) UNSIGNED NOT NULL DEFAULT 0,
  `hbemode` tinyint(3) UNSIGNED NOT NULL DEFAULT 1,
  `helptype` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  `togpm` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `toglog` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `togads` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `togwt` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `daging` mediumint(8) NOT NULL DEFAULT 0,
  `gandum` mediumint(8) NOT NULL DEFAULT 0,
  `susu` mediumint(8) NOT NULL DEFAULT 0,
  `susuolah` mediumint(8) NOT NULL DEFAULT 0,
  `staterpack` mediumint(8) NOT NULL DEFAULT 0,
  `Gun1` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun2` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun3` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun4` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun5` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun6` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun7` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun8` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun9` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun10` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun11` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun12` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Gun13` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo1` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo2` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo3` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo4` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo5` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo6` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo7` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo8` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo9` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo10` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo11` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo12` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `Ammo13` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `togreport` tinyint(3) NOT NULL DEFAULT 0,
  `togask` tinyint(3) NOT NULL DEFAULT 0,
  `togadminchat` tinyint(3) NOT NULL DEFAULT 0,
  `togspeedcam` tinyint(3) NOT NULL DEFAULT 0,
  `faction_duty_minutes` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `faction_armor` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `drug_use_count` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `drug_test_value` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `drug_test_time` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `health_cert_time` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `testdrug` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `criminal_cert_time` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `players`
--

INSERT INTO `players` (`reg_id`, `username`, `ucp_name`, `adminname`, `twittername`, `ip`, `password`, `salt`, `email`, `admin`, `helper`, `level`, `levelup`, `vip`, `vip_time`, `gold`, `reg_date`, `last_login`, `money`, `bmoney`, `brek`, `bankcard_expiry`, `invoice_count`, `phone`, `phonecredit`, `phonebook`, `gpsins`, `twtins`, `aonains`, `radarin`, `radar_cooldown_until`, `wt`, `hours`, `minutes`, `seconds`, `paycheck`, `skin`, `facskin`, `gender`, `age`, `indoor`, `inbiz`, `inhouse`, `posx`, `posy`, `posz`, `posa`, `interior`, `world`, `health`, `armour`, `hunger`, `energy`, `stress`, `sick`, `hospital`, `injured`, `duty`, `dutytime`, `faction`, `factionrank`, `factionlead`, `family`, `familyrank`, `workshop`, `workshoprank`, `jail`, `jail_time`, `rehab`, `rehab_time`, `robbing`, `robbing_time`, `arrest`, `arrest_time`, `warn`, `job`, `job2`, `jobtime`, `sidejobtime`, `exitjob`, `taxitime`, `medicine`, `medkit`, `mask`, `helmet`, `fightingstyle`, `snack`, `sprunk`, `gas`, `bandage`, `gps`, `material`, `component`, `food`, `seed`, `potato`, `wheat`, `orange`, `price1`, `price2`, `price3`, `price4`, `marijuana`, `ephedrine`, `cocaine`, `meth`, `muriatic`, `plant`, `plant_time`, `fishtool`, `fish`, `fish_sell_txn`, `worm`, `idcard`, `idcard_time`, `drivelic`, `drivelic_time`, `trucklic`, `trucklic_time`, `lumberlic`, `lumberlic_time`, `weaponlic`, `weaponlic_time`, `hbemode`, `helptype`, `togpm`, `toglog`, `togads`, `togwt`, `daging`, `gandum`, `susu`, `susuolah`, `staterpack`, `Gun1`, `Gun2`, `Gun3`, `Gun4`, `Gun5`, `Gun6`, `Gun7`, `Gun8`, `Gun9`, `Gun10`, `Gun11`, `Gun12`, `Gun13`, `Ammo1`, `Ammo2`, `Ammo3`, `Ammo4`, `Ammo5`, `Ammo6`, `Ammo7`, `Ammo8`, `Ammo9`, `Ammo10`, `Ammo11`, `Ammo12`, `Ammo13`, `togreport`, `togask`, `togadminchat`, `togspeedcam`, `faction_duty_minutes`, `faction_armor`, `drug_use_count`, `drug_test_value`, `drug_test_time`, `health_cert_time`, `testdrug`, `criminal_cert_time`) VALUES
(1, 'Thomas_Buscetta', 'pectoree', 'pect', 'None', '163.223.78.173', '', '', 'None', 6, 0, 10, 12, 3, 0, 0, '2026-12-14 09:29:14', '2026-12-26 14:36:29', 10496, 500, 236852, 0, 0, 1829, 7, 1, 1, 0, 0, 1, 1797737237, 0, 13, 53, 42, 1868, 137, 310, 1, '22/04/1999', -1, -1, -1, 219.041, 122.305, 999.321, 316.391, 10, 1500000001, 99, 0, 32, 12, 68, 0, 0, 0, 0, 1500, 1, 6, 1, -1, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 13, 6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 29, 0, 0, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `player_paychecks`
--

CREATE TABLE `player_paychecks` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `owner` int(10) UNSIGNED NOT NULL,
  `info` varchar(64) NOT NULL DEFAULT 'Salary',
  `amount` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `received_at` datetime NOT NULL DEFAULT current_timestamp(),
  `available_at` datetime NOT NULL,
  `status` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=waiting/ready,1=claimed',
  `source_salary_id` bigint(20) UNSIGNED DEFAULT NULL,
  `claimed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `player_paychecks`
--

INSERT INTO `player_paychecks` (`id`, `owner`, `info`, `amount`, `received_at`, `available_at`, `status`, `source_salary_id`, `claimed_at`) VALUES
(1, 1, 'Duty/Taxi Paycheck', 216, '2026-12-26 10:05:13', '2026-12-26 10:35:13', 0, 1, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `privatefarm`
--

CREATE TABLE `privatefarm` (
  `id` int(11) NOT NULL,
  `owner` varchar(40) NOT NULL DEFAULT '-',
  `price` int(11) NOT NULL DEFAULT 500000,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posa` float DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `seeds` int(11) NOT NULL DEFAULT 0,
  `potato` int(11) NOT NULL DEFAULT 0,
  `orange` int(11) NOT NULL DEFAULT 0,
  `wheat` int(11) NOT NULL DEFAULT 0,
  `visit` bigint(16) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `privatefarm`
--

INSERT INTO `privatefarm` (`id`, `owner`, `price`, `posx`, `posy`, `posz`, `posa`, `interior`, `world`, `seeds`, `potato`, `orange`, `wheat`, `visit`) VALUES
(0, 'Thomas_Buscetta', 1, 372.233, -2033.16, 7.67188, 326.615, 0, 0, 0, 0, 0, 0, 1800521412);

-- --------------------------------------------------------

--
-- Table structure for table `privatefarm_storage_items`
--

CREATE TABLE `privatefarm_storage_items` (
  `id` int(10) UNSIGNED NOT NULL,
  `farm_id` int(11) NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `item_name` varchar(32) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `privatefarm_storage_legacy_backup`
--

CREATE TABLE `privatefarm_storage_legacy_backup` (
  `farm_id` int(11) NOT NULL,
  `seeds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `potato` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `orange` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `wheat` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `migrated` tinyint(1) NOT NULL DEFAULT 0,
  `source_cleared` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `rental`
--

CREATE TABLE `rental` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `price` int(11) NOT NULL DEFAULT 0,
  `extposx` float DEFAULT 0,
  `extposy` float DEFAULT 0,
  `extposz` float DEFAULT 0,
  `extposa` float DEFAULT 0,
  `vehposx` float DEFAULT 0,
  `vehposy` float DEFAULT 0,
  `vehposz` float DEFAULT 0,
  `vehposa` float DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rental`
--

INSERT INTO `rental` (`id`, `type`, `price`, `extposx`, `extposy`, `extposz`, `extposa`, `vehposx`, `vehposy`, `vehposz`, `vehposa`) VALUES
(0, 1, 30, 1762.17, -1862.84, 13.5745, 21.9981, 1758.44, -1862.65, 13.576, 2.24123),
(1, 2, 25, 353.927, -2068.71, 10.6953, 34.8936, 341.951, -2071.49, -0.583612, 72.3685),
(2, 3, 25, 356.378, -2072.03, 10.6953, 246.002, 361.128, -2072.68, 10.6953, 181.047);

-- --------------------------------------------------------

--
-- Table structure for table `rental_custom_models`
--

CREATE TABLE `rental_custom_models` (
  `id` int(10) UNSIGNED NOT NULL,
  `rental_id` int(11) NOT NULL,
  `model` smallint(5) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rental_custom_models`
--

INSERT INTO `rental_custom_models` (`id`, `rental_id`, `model`) VALUES
(3, 2, 543),
(1, 2, 560);

-- --------------------------------------------------------

--
-- Table structure for table `rental_expiry_notices`
--

CREATE TABLE `rental_expiry_notices` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `owner_id` int(11) NOT NULL,
  `vehicle_model` smallint(5) UNSIGNED NOT NULL,
  `transferred_items` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` int(10) UNSIGNED NOT NULL,
  `delivered_at` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rental_expiry_notices`
--

INSERT INTO `rental_expiry_notices` (`id`, `owner_id`, `vehicle_model`, `transferred_items`, `created_at`, `delivered_at`) VALUES
(1, 1, 454, 0, 1797860484, 1797860484),
(2, 1, 543, 6, 1797938664, 1797938664),
(3, 1, 462, 0, 1798198635, 1798198635);

-- --------------------------------------------------------

--
-- Table structure for table `rental_vehicle_prices`
--

CREATE TABLE `rental_vehicle_prices` (
  `rental_id` int(11) NOT NULL,
  `model` smallint(5) UNSIGNED NOT NULL,
  `hourly_price` int(11) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rental_vehicle_prices`
--

INSERT INTO `rental_vehicle_prices` (`rental_id`, `model`, `hourly_price`) VALUES
(1, 484, 20);

-- --------------------------------------------------------

--
-- Table structure for table `salary`
--

CREATE TABLE `salary` (
  `id` bigint(20) NOT NULL,
  `owner` int(11) DEFAULT 0,
  `info` varchar(46) DEFAULT '',
  `money` int(11) NOT NULL DEFAULT 0,
  `date` varchar(36) DEFAULT ''
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `salary`
--

INSERT INTO `salary` (`id`, `owner`, `info`, `money`, `date`) VALUES
(1, 1, 'Duty/Taxi Paycheck', 240, '2026-12-25 19:51:34');

-- --------------------------------------------------------

--
-- Table structure for table `server`
--

CREATE TABLE `server` (
  `id` int(11) NOT NULL DEFAULT 0,
  `servermoney` int(11) DEFAULT 0,
  `material` int(11) NOT NULL DEFAULT 500,
  `materialprice` int(11) NOT NULL DEFAULT 10,
  `lumberprice` int(11) NOT NULL DEFAULT 800,
  `component` int(11) NOT NULL DEFAULT 500,
  `componentprice` int(11) NOT NULL DEFAULT 10,
  `metalprice` int(11) NOT NULL DEFAULT 500,
  `coalprice` int(11) NOT NULL DEFAULT 500,
  `product` int(11) NOT NULL DEFAULT 500,
  `productprice` int(11) NOT NULL DEFAULT 20,
  `apotek` int(11) NOT NULL DEFAULT 500,
  `medicineprice` int(11) NOT NULL DEFAULT 300,
  `medkitprice` int(11) NOT NULL DEFAULT 500,
  `food` int(11) NOT NULL DEFAULT 500,
  `foodprice` int(11) NOT NULL DEFAULT 100,
  `seedprice` int(11) NOT NULL DEFAULT 10,
  `potatoprice` int(11) NOT NULL DEFAULT 10,
  `gandum` int(11) NOT NULL DEFAULT 500,
  `gandumprice` int(11) NOT NULL DEFAULT 100,
  `wheatprice` int(11) NOT NULL DEFAULT 10,
  `orangeprice` int(11) NOT NULL DEFAULT 10,
  `marijuana` int(11) NOT NULL DEFAULT 500,
  `marijuanaprice` int(11) NOT NULL DEFAULT 10,
  `ephedrine` int(11) NOT NULL DEFAULT 50,
  `ephedrineprice` int(11) NOT NULL DEFAULT 50,
  `cocaine` int(11) NOT NULL DEFAULT 50,
  `cocaineprice` int(11) NOT NULL DEFAULT 50,
  `fishprice` int(11) NOT NULL DEFAULT 100,
  `gstationprice` int(11) NOT NULL DEFAULT 100,
  `firstspawnprice` int(11) NOT NULL DEFAULT 10,
  `daging` int(11) NOT NULL DEFAULT 100,
  `dagingprice` int(11) NOT NULL DEFAULT 10,
  `susu` int(11) NOT NULL DEFAULT 100,
  `susuprice` int(11) NOT NULL DEFAULT 10,
  `milkprice` int(11) NOT NULL DEFAULT 7
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `server`
--

INSERT INTO `server` (`id`, `servermoney`, `material`, `materialprice`, `lumberprice`, `component`, `componentprice`, `metalprice`, `coalprice`, `product`, `productprice`, `apotek`, `medicineprice`, `medkitprice`, `food`, `foodprice`, `seedprice`, `potatoprice`, `gandum`, `gandumprice`, `wheatprice`, `orangeprice`, `marijuana`, `marijuanaprice`, `ephedrine`, `ephedrineprice`, `cocaine`, `cocaineprice`, `fishprice`, `gstationprice`, `firstspawnprice`, `daging`, `dagingprice`, `susu`, `susuprice`, `milkprice`) VALUES
(0, 1777122, 670, 15, 250, 1670, 25, 20, 15, 62, 40, 500, 100, 250, 11977, 7, 10, 10, 435, 10, 9, 10, 200, 500, 447, 170, 0, 200, 25, 50, 1000, 497, 10, 320, 10, 7);

-- --------------------------------------------------------

--
-- Table structure for table `sigenal`
--

CREATE TABLE `sigenal` (
  `id` int(11) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posrx` float DEFAULT 0,
  `posry` float DEFAULT 0,
  `posrz` float DEFAULT 0,
  `interior` int(11) NOT NULL,
  `world` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `sigenal`
--

INSERT INTO `sigenal` (`id`, `status`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`, `interior`, `world`) VALUES
(2, 0, 1684.91, -2083.53, 12.5469, 0, 0, 0, 0, 0),
(1, 0, 425.463, -1814.65, 5.66095, 0, 0, 0, 0, 0),
(5, 0, 166.25, 27.9379, 0.209965, 0, 0, 0, 0, 0),
(3, 0, 2790.59, -1089.7, 93.1871, 0, 0, 0, 0, 0),
(4, 0, 929.082, -997.579, 37.2473, 0, 0, 0, 0, 0),
(0, 0, 2807.03, -2560.11, 12.6268, 0, 0, 0, 0, 0),
(6, 0, 1994.96, 152.229, 30.1042, 0, 0, 0, 0, 0),
(7, 0, -1950.12, -1106.66, 46.3498, 0, 0, 0, 0, 0),
(9, 0, 246.791, 136.262, 1007.35, 0, 0, 0, 10, 0),
(8, 0, 894.316, 236.728, 1288.98, 0, 0, 0, 0, 0),
(11, 0, -1527.17, 2636.38, 54.8359, 0, 0, 0, 0, 0),
(10, 0, 1830.07, -1360.32, 13.9219, 0, 0, 0, 0, 0),
(13, 0, 253.44, 1847.79, 16.6481, 0, 0, 0, 0, 0),
(12, 0, 2346.93, -277.793, 1304.4, 0, 0, 0, 0, 0),
(14, 0, 1417.26, -33.5967, 5000.07, 0, 0, 0, 1, 0),
(15, 0, 1715.57, 793.598, 9.82031, 0, 0, 0, 0, 0),
(16, 0, 1944.18, 781.054, 9.82031, 0, 0, 0, 0, 0),
(17, 0, 2173.31, 1134.28, 21.3359, 0, 0, 0, 0, 0),
(18, 0, 1695.36, 1187.46, 32.7891, 0, 0, 0, 0, 0),
(19, 0, 1690.77, 1765.58, 9.82031, 0, 0, 0, 0, 0),
(20, 0, 1379.69, 1584.37, 8.8125, 0, 0, 0, 0, 0),
(21, 0, -2240.24, 2465.28, 3.98317, 0, 0, 0, 0, 0),
(22, 0, -2517.7, 1366.37, 6.40939, 0, 0, 0, 0, 0),
(23, 0, -2778.43, 731.069, 43.0561, 0, 0, 0, 0, 0),
(24, 0, -2041.76, 634.898, 44.7282, 0, 0, 0, 0, 0),
(25, 0, -2283.32, 111.177, 33.3125, 0, 0, 0, 0, 0),
(26, 0, -2285.25, -586.859, 89.6098, 0, 0, 0, 0, 0),
(27, 0, -2244.47, -1747.42, 478.981, 0, 0, 0, 0, 0),
(28, 0, -2038.63, -2508.04, 30.6465, 0, 0, 0, 0, 0),
(29, 0, 1335.01, 190.361, 18.5547, 0, 0, 0, 0, 0),
(30, 0, -962.095, -542.644, 24.9609, 0, 0, 0, 0, 0),
(31, 0, 1463.63, -1711.1, 13.5469, 0, 0, 0, 0, 0),
(32, 0, -997.446, 1443.62, 1339.8, 0, 0, 0, 0, 0),
(33, 0, -295.26, 1080.41, 18.7344, 0, 0, 0, 0, 0),
(34, 0, 1998.31, 2617.61, 9.81258, 0, 0, 0, 0, 0),
(35, 0, 1995.48, 2618.53, 9.82031, 0, 0, 0, 0, 0),
(36, 0, 1705.92, 2739.7, 9.83594, 0, 0, 0, 0, 0),
(37, 0, 1393.14, 1532.14, 1509.9, 0, 0, 0, 0, 0),
(38, 0, 1039.19, -735.71, 115.709, 0, 0, 0, 0, 0),
(40, 0, 1889.11, -1180.76, 22.4812, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `speedcam`
--

CREATE TABLE `speedcam` (
  `ID` int(11) NOT NULL,
  `camx` float DEFAULT 0,
  `camy` float DEFAULT 0,
  `camz` float DEFAULT 0,
  `camrx` float DEFAULT 0,
  `camry` float DEFAULT 0,
  `camrz` float DEFAULT 0,
  `camworld` int(11) NOT NULL DEFAULT 10,
  `camint` int(11) NOT NULL DEFAULT 10,
  `camspeed` int(11) NOT NULL DEFAULT 10
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `speedcam`
--

INSERT INTO `speedcam` (`ID`, `camx`, `camy`, `camz`, `camrx`, `camry`, `camrz`, `camworld`, `camint`, `camspeed`) VALUES
(6, 1797.34, 1284.84, 5.56311, 0, 0, 0, 0, 0, 250),
(5, 2323.97, -1742.33, 12.4568, 0, 0, 90.9001, 0, 0, 120),
(4, 1964.51, -1507.79, 2.13375, 0, 0, -89.8001, 0, 0, 250),
(3, 1211.95, -2440.33, 8.70676, 0, 0, 66.1, 0, 0, 250),
(2, 729.302, -1766.63, 13.2964, 0, 0, -105.2, 0, 0, 250),
(1, 1349.87, -1419.83, 12.3269, 0, 0, 0, 0, 0, 200),
(0, 1207.19, -1412.12, 12.3854, 0, 0, 90.7, 0, 0, 150),
(7, 2074.54, 843.098, 5.63312, 0, 0, 92.4, 0, 0, 250),
(8, 2057.36, 1183.63, 10.0019, 0, 0, 0, 0, 0, 150),
(9, 1660.67, 295.842, 29.0904, 0, 0, 161.4, 0, 0, 200),
(10, 1661.01, -977.201, 62.4984, 0, 0, 173.9, 0, 0, 200),
(11, 1074.39, -943.579, 41.7955, 0, 0, -80.6, 0, 0, 190),
(12, 760.14, -1389.59, 12.4961, 0, 0, -87.6, 0, 0, 200),
(13, 1486.45, -1866.57, 12.4369, 0, 0, -90.1, 0, 0, 100),
(14, 1255.31, -1133.09, 22.5362, 0, 0, -129.3, 0, 0, 150),
(15, 1841.43, -1377.55, 12.3625, 0, 0, 0, 0, 0, 150);

-- --------------------------------------------------------

--
-- Table structure for table `toys`
--

CREATE TABLE `toys` (
  `Id` int(10) NOT NULL,
  `Owner` varchar(40) NOT NULL DEFAULT '',
  `Slot0_Model` int(8) NOT NULL DEFAULT 0,
  `Slot0_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot0_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot0_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_Model` int(8) NOT NULL DEFAULT 0,
  `Slot1_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot1_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot1_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_Model` int(8) NOT NULL DEFAULT 0,
  `Slot2_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot2_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot2_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_Model` int(8) NOT NULL DEFAULT 0,
  `Slot3_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot3_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot3_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_Model` int(8) NOT NULL DEFAULT 0,
  `Slot4_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot4_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot4_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_Model` int(8) NOT NULL DEFAULT 0,
  `Slot5_Bone` int(8) NOT NULL DEFAULT 0,
  `Slot5_Hide` int(8) NOT NULL DEFAULT 0,
  `Slot5_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_XScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YScale` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZScale` float(20,3) NOT NULL DEFAULT 0.000
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `toysveh`
--

CREATE TABLE `toysveh` (
  `Id` int(10) NOT NULL,
  `Owner` varchar(40) NOT NULL DEFAULT '',
  `Slot0_Model` int(8) NOT NULL DEFAULT 0,
  `Slot0_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot0_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_Model` int(8) NOT NULL DEFAULT 0,
  `Slot1_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot1_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_Model` int(8) NOT NULL DEFAULT 0,
  `Slot2_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot2_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_Model` int(8) NOT NULL DEFAULT 0,
  `Slot3_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot3_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_Model` int(8) NOT NULL DEFAULT 0,
  `Slot4_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot4_ZRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_Model` int(8) NOT NULL DEFAULT 0,
  `Slot5_XPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZPos` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_XRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_YRot` float(20,3) NOT NULL DEFAULT 0.000,
  `Slot5_ZRot` float(20,3) NOT NULL DEFAULT 0.000
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `trashmaster`
--

CREATE TABLE `trashmaster` (
  `id` int(11) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT 0,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posrx` float DEFAULT 0,
  `posry` float DEFAULT 0,
  `posrz` float DEFAULT 0,
  `interior` int(11) NOT NULL,
  `world` int(11) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `trashmaster`
--

INSERT INTO `trashmaster` (`id`, `stock`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`, `interior`, `world`) VALUES
(0, 1, 1363.37, -1751.39, 13.2429, 0, 0, -90.7, 0, 0),
(1, 1, 1710.54, -1802.91, 13.2569, 0, 0, -0.399998, 0, 0),
(2, 1, 1830.22, -1824.57, 13.2981, 0, 0, -89.7, 0, 0),
(3, 1, 2127.98, -1765.53, 13.2085, 0, 0, -91.7, 0, 0),
(4, 1, 2280.46, -1722.16, 13.2469, 0, 0, 0.499998, 0, 0),
(5, 1, 2204.41, -1968.98, 13.2769, 0, 0, 89.1, 0, 0),
(6, 1, 1984.45, -1923.05, 13.2269, 0, 0, 0, 0, 0),
(7, 1, 1812.33, -1920.79, 13.2531, 0, 0, 90, 0, 0),
(8, 1, 1737.65, -1850.59, 13.1241, 0, 0, 0, 0, 0),
(9, 1, 1554.44, -1714.5, 13.2869, 0, 0, 0, 0, 0),
(10, 1, 1538.95, -1615.31, 13.2669, 0, 0, -91.3, 0, 0),
(11, 1, 1186.54, -1375.25, 13.2902, 0, 0, -89.9, 0, 0),
(12, 1, 1975.05, -1893.48, 13.2569, 0, 0, 0, 0, 0),
(13, 1, 1966.11, -1743.1, 13.2969, 0, 0, 0, 0, 0),
(14, 1, 2138.71, -1487.23, 23.7244, 0, 0, -89.9, 0, 0),
(15, 1, 2128.48, -1374.96, 23.6982, 0, 0, 0, 0, 0),
(16, 1, 2713.41, -1125.39, 69.2681, 0, 0, 90.7, 0, 0),
(17, 1, 2237.56, -1017.94, 58.434, 0, 7.3, -36.8, 0, 0),
(18, 1, 2184.34, -1150.1, 24.1884, 0, 0, -89.7, 0, 0),
(19, 1, 2440.4, -1559.67, 23.64, 0, 0, -90.3, 0, 0),
(20, 1, 2541.46, -1483.74, 23.7187, 0, 0, 89.7, 0, 0),
(21, 1, 2858.75, -1513.54, 10.7453, 0, 0, 78.5, 0, 0),
(22, 1, 1678.32, -1881.65, 13.2659, 0, 0, -178.4, 0, 0),
(23, 1, 1330.89, -1844.04, 13.2469, 0, 0, -6.3, 0, 0),
(24, 1, 618.347, -1340.72, 13.3046, 0, 0, 89.7, 0, 0),
(25, 1, 647.043, -1340.64, 13.1944, 0, 0, -90.3, 0, 0),
(26, 1, 868.095, -1339.25, 13.1869, 0, 0, 89.8, 0, 0),
(27, 1, 1525.79, -1450.22, 13.2169, 0, 0, -179.8, 0, 0),
(28, 1, 2081.2, -1254.91, 23.6831, 0, 0, 90.6, 0, 0),
(29, 1, 1541.7, -1151.93, 23.8181, 0, 0, 0, 0, 0),
(30, 1, 1046.72, -1165.99, 23.538, 0, 0, 89.8, 0, 0),
(31, 1, 1861.14, -1361.52, 13.2895, 0, 0, -89.9, 0, 0),
(32, 1, 1428.14, -1022.31, 23.5581, 0, 0, 0, 0, 0),
(33, 1, 1206.92, -1198.18, 20.0834, 0, 4.9, -89.6999, 0, 0),
(34, 1, 832.516, -1336.64, 13.3069, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `trees`
--

CREATE TABLE `trees` (
  `id` int(11) NOT NULL,
  `posx` float DEFAULT NULL,
  `posy` float DEFAULT NULL,
  `posz` float DEFAULT NULL,
  `posrx` float DEFAULT NULL,
  `posry` float DEFAULT NULL,
  `posrz` float DEFAULT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `trees`
--

INSERT INTO `trees` (`id`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`) VALUES
(0, -564.645, -2204.8, 35.387, 0, 0, 0),
(1, -529.337, -2224.38, 39.713, 0, 0, 0),
(2, -507.492, -2243.1, 37.8002, 0, 0, 0),
(3, -600.011, -2240.76, 23.7673, 0, 0, 0),
(4, -629.631, -2278.94, 25.7551, 0, 0, 0),
(5, -617.576, -2322.71, 30.2772, 0, 0, 0),
(6, -582.599, -2302.46, 27.1789, 0, 0, 0),
(7, -637.467, -2308.56, 33.0145, 0, 0, 0),
(8, -588.581, -2373.57, 26.3251, 0, 0, 0),
(9, -629.664, -2374.82, 30.4508, 0, 0, 0),
(10, -656.643, -2331.95, 35.5257, 0, 0, 0),
(11, -655.519, -2533.97, 50.695, 0, 0, 0),
(12, -737.882, -2582.38, 65.6078, 0, 0, 0),
(13, -720.382, -2613.03, 73.997, 0, 0, 0),
(14, -700.106, -2614.33, 74.3021, 0, 0, 0),
(15, -700.07, -2655.71, 88.5495, 0, 0, 0),
(16, -728.368, -2688.79, 87.7584, 0, 0, 0),
(17, -755.911, -2645.77, 82.1198, 0, 0, 0),
(18, -803.047, -2670.73, 87.8427, 0, 0, 0),
(19, -648.46, -2716.63, 106.997, 0, 0, 0),
(20, -582.619, -2682.83, 133.95, 0, 0, 0),
(21, -830.911, -2606.96, 89.835, 0, 0, 0),
(22, -871.46, -2622.62, 96.3006, 0, 0, 0),
(23, -767.255, -2341.23, 44.8339, 0, 0, 0),
(24, -783.751, -2378.69, 54.8467, 0, 0, 0),
(25, -814.815, -2330.2, 38.2684, 0, 0, 0),
(26, -862.42, -2284.11, 25.1743, 0, 0, 0),
(27, -729.853, -2264.4, 28.0405, 0, 0, 0),
(28, -732.258, -2303.1, 35.4701, 0, 0, 0),
(29, -781.662, -2206.1, 19.0109, 0, 0, 0),
(30, -693.839, -2056.79, 21.7696, 0, 0, 0),
(31, -714.997, -2110.65, 24.7368, 0, 0, 0),
(32, -783.42, -2073.36, 16.2298, 0, 0, 0),
(33, -775.931, -2106.01, 23.5836, 0, 0, 0),
(34, -689.157, -1995.74, 20.7483, 0, 0, 0),
(35, -638.262, -2100.03, 28.3524, 0, 0, 0),
(36, -663.67, -2147.02, 23.9997, 0, 0, 0),
(37, -566.653, -2217.82, 33.2645, 0, 0, 0),
(38, -700.348, -2403.07, 55.6708, 0, 0, 0),
(39, -730.984, -2501.1, 79.049, 0, 0, 0),
(40, -521.394, -2676.45, 151.705, 0, 0, 0),
(41, -556.126, -2639.3, 149.022, 0, 0, 0),
(42, -691.089, -2740.47, 96.2746, 0, 0, 0),
(43, -797.985, -2532.12, 88.5981, 0, 0, 0),
(44, -873.286, -2235.05, 26.797, 0, 0, 0),
(45, -773.779, -1890.77, 6.36226, 0, 0, 0),
(46, -808.778, -1928.06, 5.68809, 0, 0, 0),
(47, -685.347, -1953.85, 18.262, 0, 0, 0),
(48, -558.404, -2014.99, 49.0187, 0, 0, 0),
(49, -549.86, -2050.9, 55.5491, 0, 0, 0),
(50, -701.968, -2236.68, 19.7047, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `ucp`
--

CREATE TABLE `ucp` (
  `reg_id` int(11) UNSIGNED NOT NULL,
  `ucp_name` varchar(24) NOT NULL DEFAULT '',
  `ip` varchar(24) NOT NULL DEFAULT '',
  `password` char(64) NOT NULL DEFAULT '',
  `salt` char(16) NOT NULL DEFAULT '',
  `register` int(11) NOT NULL DEFAULT 0,
  `pin_code` int(11) NOT NULL DEFAULT 0,
  `discordid` varchar(30) NOT NULL DEFAULT '',
  `reg_date` varchar(30) NOT NULL DEFAULT '',
  `last_login` varchar(30) NOT NULL DEFAULT ''
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `ucp`
--

INSERT INTO `ucp` (`reg_id`, `ucp_name`, `ip`, `password`, `salt`, `register`, `pin_code`, `discordid`, `reg_date`, `last_login`) VALUES
(1, 'pectoree', '103.83.0.78', '29EA752B449E9794B2C785DE59F740225ACA4F9F2A1D10635FA7C471526501B4', '@j6qxiRvzJ@YABgL', 1, 26052, '1525888770040398006', '2026-12-14 09:28:58', '');

-- --------------------------------------------------------

--
-- Table structure for table `vehicle`
--

CREATE TABLE `vehicle` (
  `id` int(11) UNSIGNED NOT NULL,
  `owner` int(11) NOT NULL,
  `model` int(11) NOT NULL DEFAULT 0,
  `name` varchar(40) NOT NULL DEFAULT 'None',
  `color1` int(11) NOT NULL DEFAULT 0,
  `color2` int(11) NOT NULL DEFAULT 0,
  `paintjob` int(11) NOT NULL DEFAULT -1,
  `neon` int(11) NOT NULL DEFAULT 0,
  `locked` int(11) NOT NULL DEFAULT 0,
  `insu` int(11) NOT NULL DEFAULT 1,
  `claim` int(11) NOT NULL DEFAULT 0,
  `claim_time` bigint(15) NOT NULL DEFAULT 0,
  `plate` varchar(50) NOT NULL DEFAULT 'None',
  `plate_time` bigint(16) NOT NULL DEFAULT 0,
  `ticket` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `parkid` int(11) NOT NULL DEFAULT -1,
  `price` int(11) NOT NULL DEFAULT 200000,
  `health` float NOT NULL DEFAULT 1000,
  `fuel` int(11) NOT NULL DEFAULT 100,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `a` float NOT NULL DEFAULT 0,
  `int` int(11) NOT NULL DEFAULT 0,
  `vw` int(11) NOT NULL DEFAULT 0,
  `damage0` int(11) NOT NULL DEFAULT 0,
  `damage1` int(11) NOT NULL DEFAULT 0,
  `damage2` int(11) NOT NULL DEFAULT 0,
  `damage3` int(11) NOT NULL DEFAULT 0,
  `mod0` int(11) NOT NULL DEFAULT 0,
  `mod1` int(11) NOT NULL DEFAULT 0,
  `mod2` int(11) NOT NULL DEFAULT 0,
  `mod3` int(11) NOT NULL DEFAULT 0,
  `mod4` int(11) NOT NULL DEFAULT 0,
  `mod5` int(11) NOT NULL DEFAULT 0,
  `mod6` int(11) NOT NULL DEFAULT 0,
  `mod7` int(11) NOT NULL DEFAULT 0,
  `mod8` int(11) NOT NULL DEFAULT 0,
  `mod9` int(11) NOT NULL DEFAULT 0,
  `mod10` int(11) NOT NULL DEFAULT 0,
  `mod11` int(11) NOT NULL DEFAULT 0,
  `mod12` int(11) NOT NULL DEFAULT 0,
  `mod13` int(11) NOT NULL DEFAULT 0,
  `mod14` int(11) NOT NULL DEFAULT 0,
  `mod15` int(11) NOT NULL DEFAULT 0,
  `mod16` int(11) NOT NULL DEFAULT 0,
  `lumber` int(11) NOT NULL DEFAULT -1,
  `product` int(11) NOT NULL DEFAULT 0,
  `Weapon1` int(11) NOT NULL DEFAULT 0,
  `Ammo1` int(11) NOT NULL DEFAULT 0,
  `Weapon2` int(11) NOT NULL DEFAULT 0,
  `Ammo2` int(11) NOT NULL DEFAULT 0,
  `Weapon3` int(11) NOT NULL DEFAULT 0,
  `Ammo3` int(11) NOT NULL DEFAULT 0,
  `Weapon4` int(11) NOT NULL DEFAULT 0,
  `Ammo4` int(11) NOT NULL DEFAULT 0,
  `Weapon5` int(11) NOT NULL DEFAULT 0,
  `Ammo5` int(11) NOT NULL DEFAULT 0,
  `component` int(11) NOT NULL DEFAULT 0,
  `material` int(11) NOT NULL DEFAULT 0,
  `seed` int(11) NOT NULL DEFAULT 0,
  `marijuana` int(11) NOT NULL DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `gasoil` int(11) NOT NULL DEFAULT 0,
  `rental` bigint(16) NOT NULL DEFAULT 0,
  `rental_remaining` int(10) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `vehicle`
--

INSERT INTO `vehicle` (`id`, `owner`, `model`, `name`, `color1`, `color2`, `paintjob`, `neon`, `locked`, `insu`, `claim`, `claim_time`, `plate`, `plate_time`, `ticket`, `parkid`, `price`, `health`, `fuel`, `x`, `y`, `z`, `a`, `int`, `vw`, `damage0`, `damage1`, `damage2`, `damage3`, `mod0`, `mod1`, `mod2`, `mod3`, `mod4`, `mod5`, `mod6`, `mod7`, `mod8`, `mod9`, `mod10`, `mod11`, `mod12`, `mod13`, `mod14`, `mod15`, `mod16`, `lumber`, `product`, `Weapon1`, `Ammo1`, `Weapon2`, `Ammo2`, `Weapon3`, `Ammo3`, `Weapon4`, `Ammo4`, `Weapon5`, `Ammo5`, `component`, `material`, `seed`, `marijuana`, `money`, `gasoil`, `rental`, `rental_remaining`) VALUES
(2, 2, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1949.91, 100, 1325.2, -934.77, 36.5386, 0.021553, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684028692, 0),
(3, 4, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10, 1925.15, 100, 1338.98, -626.285, 109.002, 283.874, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684028950, 0),
(4, 5, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1870, 100, -60.7285, -1129.35, 0.657535, 237.447, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684029272, 0),
(5, 6, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1952.27, 100, -53.9997, -1130.91, 1.07933, 272.922, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684029526, 0),
(6, 7, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1901.83, -1932.97, 12.9951, 90.209, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684030003, 0),
(7, 8, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1184.74, -1320.07, 13.1801, 132.234, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684030622, 0),
(8, 9, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1000, 100, 1545.69, -1679.95, 13.1502, 124.822, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031208, 0),
(9, 10, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1937.19, 100, -83.3616, -1131.21, 1.28797, 204.351, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031233, 0),
(10, 11, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1962, 100, -803.615, -120.555, 63.4706, 33.6794, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031461, 0),
(11, 12, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, -76.3191, -1131.92, 1.30432, 269.139, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031492, 0),
(12, 13, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1995.32, 100, 1711.2, -1054.87, 24.1778, 76.4855, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684032905, 0),
(13, 15, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1987.24, 100, 2090.47, -1786.79, 13.1636, 178.848, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684035934, 0),
(14, 16, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1992.4, 100, 1272.37, -1312.73, 13.1053, 341.169, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684035941, 0),
(38, 32, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1693.72, -1533.94, 13.1478, 18.7649, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058413, 0),
(16, 19, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, -80.59, -1112.89, 1.21087, 232.564, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047275, 0),
(17, 20, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1455.85, -1020.62, 23.8879, 358.486, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047432, 0),
(18, 21, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1999.32, 100, 2301.92, -2339.76, 13.1571, 36.1384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047452, 0),
(19, 22, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1981.1, 100, 2090, -1814.49, 13.0008, 182.893, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684048721, 0),
(20, 3, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1700.96, -1499.26, 13.0898, 234.392, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684048961, 0),
(21, 14, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10, 1863.48, 100, 1124.7, -1378.22, 13.9703, 353.722, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684049062, 0),
(22, 23, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1985.76, 100, 829.079, -1386.91, 13.2167, 39.949, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684049780, 0),
(23, 24, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1286.08, -1309.17, 13.1586, 173.109, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684050466, 0),
(24, 25, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 900.449, -1411.97, 12.95, 245.05, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684050977, 0),
(25, 26, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 2302.09, -2122.41, 13.6211, 81.409, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684051172, 0),
(26, 27, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1961.85, 100, 2095.79, -1806.43, 13.2595, 313.212, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684051874, 0),
(27, 28, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 22347.5, 100, -77.6881, -1134.67, 0.689819, 251.051, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684053210, 0),
(28, 29, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1993, 100, -54.8034, -1140.12, 0.684023, 20.0964, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684053720, 0),
(29, 29, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 2, 1, 1683996112, 'None', 0, 0, -1, 100, 1644.34, 1000, 1462.08, -834.383, 60.1793, 356.33, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(30, 28, 581, 'BF-400', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 5000, 22311, 99, 1279.51, -1299.17, 13.0396, 180.676, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(31, 30, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1717.22, -1544.77, 13.2205, 293.207, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684054386, 0),
(32, 29, 468, 'Sanchez', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 6800, 658, 981, 636.559, 833.88, -43.1913, 259.403, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(33, 15, 579, 'Huntley', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 6, 28000, 1880.27, 83, -684.177, 966.232, 12.2602, 274.864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(39, 17, 560, 'Sultan', 2, 3, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 78000, 1000, 80, 262.23, -1221.79, 74.8671, 213.439, 0, 0, 0, 0, 0, 0, 1139, 1010, 1169, 1140, 1029, 0, 0, 0, 1033, 1031, 1030, 0, 0, 0, 0, 1080, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(36, 2, 403, 'Linerunner', 147, 201, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 9000, 1931.86, 86, 261.02, -1370.14, 53.8229, 133.831, 0, 0, 3145731, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(40, 12, 403, 'Linerunner', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 9000, 2454.18, 67, 288.799, -1159.79, 82.0201, 49.816, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(41, 33, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1743.01, -1860.7, 13.2265, 357.153, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058632, 0),
(42, 31, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1981.72, 100, 1475.89, -1740.75, 13.1513, 234.717, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058843, 0),
(43, 35, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 821.102, -1344.13, 13.1317, 178.568, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059338, 0),
(44, 36, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1991.07, 100, 2162.33, -1971.77, 13.4646, 316.996, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059350, 0),
(45, 37, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1269.79, -1327.7, 13.1083, 221.046, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059563, 0),
(46, 37, 543, 'Sadler', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 7500, 2000, 96, -529.694, -2217.25, 41.5867, 36.848, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059870, 0),
(48, 39, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 822.796, -1347.27, 12.9561, 111.824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684060439, 0),
(49, 38, 515, 'Roadtrain', 1, 4, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 19000, 1915.82, 41, 1180.52, -1338.55, 15.2829, 122.774, 0, 0, 3145762, 131074, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(51, 1, 462, 'Faggio', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 3000, 2000, 96, 1282.97, -1355.91, 23.778, 2.72285, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(52, 41, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1882.56, 74, -775.782, -29.2794, 47.7677, 245.323, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071035, 0),
(53, 42, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1965.42, 86, 1272.36, -1315.27, 13.1862, 77.9766, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071162, 0),
(54, 40, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1954.77, 56, 1465.91, -1743.07, 13.1359, 265.606, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071215, 0),
(55, 44, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1852.7, 84, -69.3186, -1109.56, 0.875446, 315.605, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071805, 0),
(56, 19, 507, 'Elegant', 126, 126, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 18000, 1831.95, 92, -826.245, -26.4156, 44.6675, 358.372, 0, 0, 0, 0, 0, 0, 0, 1010, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1080, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(57, 45, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1903, 56, 1108.79, -1382.62, 13.4745, 92.1185, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072000, 0),
(58, 46, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 98, 1831.67, -1868.02, 13.0815, 88.8332, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072296, 0),
(59, 47, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 824.692, -1357.73, -0.407813, 107.37, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072579, 0),
(60, 48, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1970.66, 97, 1481.05, -1771.31, 18.4889, 215.251, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072813, 0),
(75, 56, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 98, 1535.52, -1664.4, 13.0739, 258.711, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684075842, 0),
(61, 49, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1989.86, 93, -772.697, -87.9755, 65.5399, 272.92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072964, 0),
(62, 50, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1983.29, 92, 1285.74, -1324.35, 13.2507, 1.95606, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073069, 0),
(63, 12, 521, 'FCR-900', 0, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 10500, 2000, 95, 2760.02, -2400.49, 13.454, 273.28, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(64, 3, 550, 'Sunrise', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, -1, 974.896, 996, 557.946, -1235.33, 17.0578, 89.156, 0, 0, 1048577, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(65, 50, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 100, 1982.94, 100, 1215.52, -1298.91, 16.3659, 276.305, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(66, 5, 560, 'Sultan', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 6, 25000, 1658.63, 96, -683.487, 966.015, 11.9379, 272.256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(67, 15, 560, 'Sultan', 0, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 25000, 1587.94, 85, 1100.37, -1380.15, 13.5877, 155.414, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(68, 51, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 0, 1983.26, 32, 1180.2, -1337.33, 13.4326, 144.016, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073642, 0),
(69, 52, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1917.46, 56, 1130.27, -1748.02, 13.2829, 354.198, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073964, 0),
(70, 17, 415, 'Cheetah', 1, 3, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 50000, 1000, 914, 251.873, -1228.25, 74.6919, 218.479, 0, 0, 0, 0, 0, 0, 1003, 1010, 0, 0, 1018, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(71, 53, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 822.57, -1348.24, 13.2179, 88.385, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074246, 0),
(72, 54, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 0, 928.913, 90, 1179.62, -1338.51, 13.5201, 119.593, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074289, 0),
(73, 36, 543, 'Sadler', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 7500, 1864.39, 62, -653.489, -2533.43, 52.0766, 199.681, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(74, 55, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1990.43, 72, -748.768, -95.1229, 66.059, 118.445, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074984, 0),
(76, 4, 468, 'Sanchez', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 6800, 1978.81, 88, 592.659, 864.372, -43.6996, 93.1203, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(77, 58, 462, 'Faggio', 1, 0, -1, 0, 0, 2, 1, 1683999606, 'None', 0, 0, -1, 0, 1998.03, 1000, 1828.56, -1844.67, 13.2773, 261.049, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684078686, 0),
(78, 59, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1982.67, 87, 1004.5, -1805.55, 13.7453, 61.9809, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684079605, 0),
(79, 60, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 95, 1135.17, -2034.66, 68.7052, 266.719, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684081127, 0),
(80, 61, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 816.798, -1341.89, 13.2198, 78.8446, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684081260, 0),
(81, 16, 422, 'Bobcat', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10000, 2000, 99, 1124.02, -1385.57, 13.8427, 89.4088, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684082769, 0),
(85, 1, 543, 'Sadler', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 7500, 2000, 98, 380.02, -2045.79, 9.4472, 170.787, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `vendingmachine`
--

CREATE TABLE `vendingmachine` (
  `ID` int(11) NOT NULL,
  `owner` varchar(50) NOT NULL DEFAULT 'None',
  `price` int(11) NOT NULL DEFAULT 500000,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0,
  `posrx` float DEFAULT 0,
  `posry` float DEFAULT 0,
  `posrz` float DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `world` int(11) NOT NULL DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `drinkprice` int(11) NOT NULL DEFAULT 500,
  `product` int(11) NOT NULL DEFAULT 0,
  `visit` bigint(16) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `vendingmachine`
--

INSERT INTO `vendingmachine` (`ID`, `owner`, `price`, `posx`, `posy`, `posz`, `posrx`, `posry`, `posrz`, `interior`, `world`, `money`, `drinkprice`, `product`, `visit`) VALUES
(1, '-', 25000, 1928.55, -1773.32, 12.5469, 0, 0, 89.8, 0, 0, 0, 0, 0, 1675911283),
(0, '-', 80000, 1463.82, -1749.97, 14.4453, 0, 0, -179.9, 0, 0, 0, 0, 0, 1676042096),
(3, '-', 80000, 1751.49, -1865.07, 12.5736, 0, 0, 89.6, 0, 0, 0, 0, 0, 1677750252),
(5, '-', 1, 374.293, -2054.83, 7.01562, 0, 0, 89.8, 0, 0, 0, 0, 0, 1686584426),
(6, '-', 80000, -97.4743, -1574.7, 1.70312, 0, 0, 134.7, 0, 0, 0, 0, 0, 1676224793),
(7, '-', 80000, -82.4022, -1183.85, 0.75, 0, 0, -21.9, 0, 0, 0, 0, 0, 1676483799),
(8, '-', 80000, 1686.47, -1538.12, 12.5469, 0, 0, 0, 0, 0, 0, 0, 0, 1676623738),
(9, '-', 80000, 329.7, -1509.51, 35.0391, 0, 0, 51.6, 0, 0, 0, 0, 0, 1661848808),
(10, '-', 80000, 646.901, -1348.22, 12.5469, 0, 0, -91, 0, 0, 0, 0, 0, 1676134787),
(11, '-', 80000, 827.207, -1350.41, 12.5283, 0, 0, -89.9999, 0, 0, 0, 0, 0, 1676130800),
(12, '-', 80000, 1808.28, -1366.3, 14.085, 0, 0, 89.6, 0, 0, 0, 0, 0, 1676160180),
(14, '-', 25000, -179.674, 1157.94, 18.7422, 0, 0, 0, 0, 0, 0, 0, 0, 1676977687),
(2, '-', 180000, 581.122, 865.176, -44.5043, 0, 0, 0, 0, 0, 0, 0, 0, 1675757259);

-- --------------------------------------------------------

--
-- Table structure for table `vouchers`
--

CREATE TABLE `vouchers` (
  `id` int(11) NOT NULL,
  `code` int(11) NOT NULL DEFAULT 0,
  `vip` int(11) NOT NULL DEFAULT 0,
  `vip_time` int(11) NOT NULL DEFAULT 0,
  `gold` int(11) NOT NULL DEFAULT 0,
  `admin` varchar(16) NOT NULL DEFAULT 'None',
  `donature` varchar(16) NOT NULL DEFAULT 'None',
  `claim` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `vouchers`
--

INSERT INTO `vouchers` (`id`, `code`, `vip`, `vip_time`, `gold`, `admin`, `donature`, `claim`) VALUES
(0, 11242, 1, 7, 0, 'Gesture', 'Zero_Fredy', 1),
(1, 11332, 2, 7, 0, 'Gesture', 'Laugerth_Artur', 1),
(2, 34215, 3, 7, 0, 'Gesture', 'Takahiro_Hirosh', 1);

-- --------------------------------------------------------

--
-- Table structure for table `weaponsettings`
--

CREATE TABLE `weaponsettings` (
  `Owner` int(11) NOT NULL,
  `WeaponID` tinyint(4) NOT NULL,
  `PosX` float DEFAULT -0.116,
  `PosY` float DEFAULT 0.189,
  `PosZ` float DEFAULT 0.088,
  `RotX` float DEFAULT 0,
  `RotY` float DEFAULT 44.5,
  `RotZ` float DEFAULT 0,
  `Bone` tinyint(4) NOT NULL DEFAULT 1,
  `Hidden` tinyint(4) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `weaponsettings`
--

INSERT INTO `weaponsettings` (`Owner`, `WeaponID`, `PosX`, `PosY`, `PosZ`, `RotX`, `RotY`, `RotZ`, `Bone`, `Hidden`) VALUES
(38, 24, -0.116, 0.189, 0.088, 0, 44.5, 0, 1, 1);

-- --------------------------------------------------------

--
-- Table structure for table `workshop`
--

CREATE TABLE `workshop` (
  `ID` int(11) NOT NULL,
  `name` varchar(50) NOT NULL DEFAULT 'None',
  `leader` varchar(50) NOT NULL DEFAULT 'None',
  `price` int(11) NOT NULL DEFAULT 500000,
  `status` int(11) NOT NULL DEFAULT 1,
  `extposx` float DEFAULT 0,
  `extposy` float DEFAULT 0,
  `extposz` float DEFAULT 0,
  `extposa` float DEFAULT 0,
  `money` int(11) NOT NULL DEFAULT 0,
  `component` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `911calls`
--
ALTER TABLE `911calls`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `actors`
--
ALTER TABLE `actors`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `atms`
--
ALTER TABLE `atms`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `backpack_bags`
--
ALTER TABLE `backpack_bags`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_backpack_owner` (`owner_id`),
  ADD KEY `idx_backpack_state` (`state`);

--
-- Indexes for table `backpack_inventory_legacy_backup`
--
ALTER TABLE `backpack_inventory_legacy_backup`
  ADD PRIMARY KEY (`inv_id`);

--
-- Indexes for table `backpack_storage_items`
--
ALTER TABLE `backpack_storage_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_backpack_storage_slot` (`backpack_id`,`slot_id`),
  ADD KEY `idx_backpack_storage_item` (`backpack_id`,`item_name`);

--
-- Indexes for table `backpack_weapons`
--
ALTER TABLE `backpack_weapons`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_backpack_weapon_slot` (`backpack_id`,`slot_id`),
  ADD KEY `idx_backpack_weapon_id` (`backpack_id`,`weapon_id`);

--
-- Indexes for table `banneds`
--
ALTER TABLE `banneds`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `bisnis`
--
ALTER TABLE `bisnis`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `box_item_items`
--
ALTER TABLE `box_item_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_box_owner_expiry` (`owner_id`,`expires_at`),
  ADD KEY `idx_box_location` (`box_id`),
  ADD KEY `idx_box_expiry` (`expires_at`);

--
-- Indexes for table `box_item_locations`
--
ALTER TABLE `box_item_locations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `carstorage`
--
ALTER TABLE `carstorage`
  ADD PRIMARY KEY (`itemID`) USING BTREE;

--
-- Indexes for table `dealer`
--
ALTER TABLE `dealer`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `doors`
--
ALTER TABLE `doors`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `factions`
--
ALTER TABLE `factions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_factions_type_active` (`type`,`is_active`);

--
-- Indexes for table `faction_armor_stock`
--
ALTER TABLE `faction_armor_stock`
  ADD PRIMARY KEY (`faction_id`);

--
-- Indexes for table `faction_bank_points`
--
ALTER TABLE `faction_bank_points`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_bank_point` (`faction_id`,`point_type`,`active`);

--
-- Indexes for table `faction_crafting`
--
ALTER TABLE `faction_crafting`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_recipe` (`faction_id`,`recipe_key`);

--
-- Indexes for table `faction_craft_ingredients`
--
ALTER TABLE `faction_craft_ingredients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_recipe_ingredient` (`recipe_id`,`item_type`,`item_key`);

--
-- Indexes for table `faction_craft_recipes`
--
ALTER TABLE `faction_craft_recipes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_craft_table` (`faction_id`,`table_type`,`enabled`);

--
-- Indexes for table `faction_finance`
--
ALTER TABLE `faction_finance`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_finance` (`faction_id`,`created_at`);

--
-- Indexes for table `faction_food_recipes`
--
ALTER TABLE `faction_food_recipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_food_recipe` (`faction_id`,`recipe_key`);

--
-- Indexes for table `faction_garages`
--
ALTER TABLE `faction_garages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_garage` (`faction_id`,`garage_type`,`active`);

--
-- Indexes for table `faction_invoices`
--
ALTER TABLE `faction_invoices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_invoice_receiver_status` (`receiver_id`,`status`,`id`),
  ADD KEY `idx_invoice_sender` (`sender_id`,`id`),
  ADD KEY `fk_faction_invoice` (`faction_id`),
  ADD KEY `idx_invoice_due` (`status`,`due_at`,`id`);

--
-- Indexes for table `faction_locker_access`
--
ALTER TABLE `faction_locker_access`
  ADD PRIMARY KEY (`faction_id`,`category_key`);

--
-- Indexes for table `faction_logs`
--
ALTER TABLE `faction_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_logs` (`faction_id`,`created_at`);

--
-- Indexes for table `faction_mdc_points`
--
ALTER TABLE `faction_mdc_points`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_mdc_point` (`faction_id`,`active`);

--
-- Indexes for table `faction_permissions`
--
ALTER TABLE `faction_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_permission` (`faction_id`,`rank_level`,`permission_key`);

--
-- Indexes for table `faction_permission_presence`
--
ALTER TABLE `faction_permission_presence`
  ADD PRIMARY KEY (`player_id`),
  ADD KEY `idx_faction_permission_presence` (`faction_id`,`tier_id`),
  ADD KEY `fk_faction_permission_presence_tier` (`tier_id`);

--
-- Indexes for table `faction_permission_tiers`
--
ALTER TABLE `faction_permission_tiers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_tier_name` (`faction_id`,`tier_name`),
  ADD KEY `idx_faction_tier_order` (`faction_id`,`sort_order`,`id`);

--
-- Indexes for table `faction_points`
--
ALTER TABLE `faction_points`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_point` (`faction_id`,`point_type`,`point_code`);

--
-- Indexes for table `faction_ranks`
--
ALTER TABLE `faction_ranks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_rank` (`faction_id`,`rank_level`);

--
-- Indexes for table `faction_recipes`
--
ALTER TABLE `faction_recipes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_recipe_config` (`faction_id`,`recipe_key`);

--
-- Indexes for table `faction_services`
--
ALTER TABLE `faction_services`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_service` (`faction_id`,`service_code`);

--
-- Indexes for table `faction_storage`
--
ALTER TABLE `faction_storage`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_storage` (`faction_id`,`item_type`,`item_key`);

--
-- Indexes for table `faction_storage_catalog`
--
ALTER TABLE `faction_storage_catalog`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_storage_catalog` (`faction_id`,`item_type`,`item_key`);

--
-- Indexes for table `faction_storage_items`
--
ALTER TABLE `faction_storage_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_storage_slot` (`faction_id`,`slot_id`),
  ADD KEY `idx_faction_storage_item` (`faction_id`,`item_name`);

--
-- Indexes for table `faction_tier_permissions`
--
ALTER TABLE `faction_tier_permissions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_tier_permission` (`tier_id`,`permission_key`);

--
-- Indexes for table `faction_uniforms`
--
ALTER TABLE `faction_uniforms`
  ADD PRIMARY KEY (`faction_id`,`rank_level`);

--
-- Indexes for table `faction_uniform_options`
--
ALTER TABLE `faction_uniform_options`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_faction_uniform_option` (`faction_id`,`rank_level`,`skin_id`),
  ADD KEY `idx_faction_uniform_rank` (`faction_id`,`rank_level`,`id`);

--
-- Indexes for table `faction_vehicles`
--
ALTER TABLE `faction_vehicles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_faction_vehicles` (`faction_id`,`active`,`broke`);

--
-- Indexes for table `faction_vehpoint`
--
ALTER TABLE `faction_vehpoint`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `faction_vehpoint_legacy_backup`
--
ALTER TABLE `faction_vehpoint_legacy_backup`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `faction_weapon_settings`
--
ALTER TABLE `faction_weapon_settings`
  ADD PRIMARY KEY (`faction_id`,`weapon_id`);

--
-- Indexes for table `familys`
--
ALTER TABLE `familys`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `family_storage_items`
--
ALTER TABLE `family_storage_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_family_storage_slot` (`family_id`,`slot_id`),
  ADD KEY `idx_family_storage_item` (`family_id`,`item_name`);

--
-- Indexes for table `fish_centers`
--
ALTER TABLE `fish_centers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `fish_center_deposits`
--
ALTER TABLE `fish_center_deposits`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_fc_expiry` (`expires_at`),
  ADD KEY `idx_fc_owner` (`center_id`,`player_id`),
  ADD KEY `idx_fc_center` (`center_id`);

--
-- Indexes for table `fish_center_deposit_items`
--
ALTER TABLE `fish_center_deposit_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_fc_deposit` (`deposit_id`);

--
-- Indexes for table `fish_player_junk`
--
ALTER TABLE `fish_player_junk`
  ADD PRIMARY KEY (`player_id`,`junk_key`);

--
-- Indexes for table `fish_player_stock`
--
ALTER TABLE `fish_player_stock`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_player_species` (`player_id`,`species_key`),
  ADD KEY `idx_fish_player` (`player_id`);

--
-- Indexes for table `fish_points`
--
ALTER TABLE `fish_points`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `fish_species`
--
ALTER TABLE `fish_species`
  ADD PRIMARY KEY (`species_key`);

--
-- Indexes for table `fish_transaction_ledger`
--
ALTER TABLE `fish_transaction_ledger`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_fish_txn_player_state` (`player_id`,`state`),
  ADD KEY `idx_fish_txn_state_created` (`state`,`created_at`),
  ADD KEY `idx_fish_txn_entity` (`transaction_type`,`entity_id`);

--
-- Indexes for table `fish_vehicle_cargo`
--
ALTER TABLE `fish_vehicle_cargo`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_vehicle_species` (`vehicle_db_id`,`species_key`),
  ADD KEY `idx_vehicle_cargo` (`vehicle_db_id`);

--
-- Indexes for table `fish_vehicle_junk`
--
ALTER TABLE `fish_vehicle_junk`
  ADD PRIMARY KEY (`vehicle_db_id`,`junk_key`);

--
-- Indexes for table `garkot`
--
ALTER TABLE `garkot`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `gates`
--
ALTER TABLE `gates`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `gstations`
--
ALTER TABLE `gstations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `houses`
--
ALTER TABLE `houses`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `house_storage_items`
--
ALTER TABLE `house_storage_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_house_storage_slot` (`house_id`,`slot_id`),
  ADD KEY `idx_house_storage_item` (`house_id`,`item_name`);

--
-- Indexes for table `interior_instances`
--
ALTER TABLE `interior_instances`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_interior_world` (`world`),
  ADD KEY `idx_interior_cid` (`cid`);

--
-- Indexes for table `inventory`
--
ALTER TABLE `inventory`
  ADD PRIMARY KEY (`invID`);

--
-- Indexes for table `inventory_farm_legacy_backup`
--
ALTER TABLE `inventory_farm_legacy_backup`
  ADD PRIMARY KEY (`player_id`,`item_name`);

--
-- Indexes for table `jobprice`
--
ALTER TABLE `jobprice`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `lockers`
--
ALTER TABLE `lockers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `lockers_faction_legacy_backup`
--
ALTER TABLE `lockers_faction_legacy_backup`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `loglogin`
--
ALTER TABLE `loglogin`
  ADD PRIMARY KEY (`no`);

--
-- Indexes for table `mappingingame`
--
ALTER TABLE `mappingingame`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `matext`
--
ALTER TABLE `matext`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `npcfamily`
--
ALTER TABLE `npcfamily`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `payphone`
--
ALTER TABLE `payphone`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `pedagang`
--
ALTER TABLE `pedagang`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `phonebook`
--
ALTER TABLE `phonebook`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `plants`
--
ALTER TABLE `plants`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `players`
--
ALTER TABLE `players`
  ADD PRIMARY KEY (`reg_id`);

--
-- Indexes for table `player_paychecks`
--
ALTER TABLE `player_paychecks`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_paycheck_salary` (`source_salary_id`),
  ADD KEY `idx_paycheck_owner` (`owner`,`status`,`available_at`,`id`);

--
-- Indexes for table `privatefarm`
--
ALTER TABLE `privatefarm`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `privatefarm_storage_items`
--
ALTER TABLE `privatefarm_storage_items`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_privatefarm_storage_slot` (`farm_id`,`slot_id`),
  ADD KEY `idx_privatefarm_storage_item` (`farm_id`,`item_name`);

--
-- Indexes for table `privatefarm_storage_legacy_backup`
--
ALTER TABLE `privatefarm_storage_legacy_backup`
  ADD PRIMARY KEY (`farm_id`);

--
-- Indexes for table `rental`
--
ALTER TABLE `rental`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rental_custom_models`
--
ALTER TABLE `rental_custom_models`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_rental_custom_model` (`rental_id`,`model`),
  ADD KEY `idx_rental_custom_rental` (`rental_id`);

--
-- Indexes for table `rental_expiry_notices`
--
ALTER TABLE `rental_expiry_notices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rental_notice_owner_pending` (`owner_id`,`delivered_at`);

--
-- Indexes for table `rental_vehicle_prices`
--
ALTER TABLE `rental_vehicle_prices`
  ADD PRIMARY KEY (`rental_id`,`model`),
  ADD KEY `idx_rental_vehicle_price_rental` (`rental_id`);

--
-- Indexes for table `salary`
--
ALTER TABLE `salary`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `server`
--
ALTER TABLE `server`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `sigenal`
--
ALTER TABLE `sigenal`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `speedcam`
--
ALTER TABLE `speedcam`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `toys`
--
ALTER TABLE `toys`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `id` (`Owner`);

--
-- Indexes for table `toysveh`
--
ALTER TABLE `toysveh`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `id` (`Owner`);

--
-- Indexes for table `trashmaster`
--
ALTER TABLE `trashmaster`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `trees`
--
ALTER TABLE `trees`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `ucp`
--
ALTER TABLE `ucp`
  ADD PRIMARY KEY (`reg_id`);

--
-- Indexes for table `vehicle`
--
ALTER TABLE `vehicle`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `vendingmachine`
--
ALTER TABLE `vendingmachine`
  ADD PRIMARY KEY (`ID`);

--
-- Indexes for table `vouchers`
--
ALTER TABLE `vouchers`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `weaponsettings`
--
ALTER TABLE `weaponsettings`
  ADD PRIMARY KEY (`Owner`,`WeaponID`),
  ADD UNIQUE KEY `Owner` (`Owner`,`WeaponID`);

--
-- Indexes for table `workshop`
--
ALTER TABLE `workshop`
  ADD PRIMARY KEY (`ID`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `911calls`
--
ALTER TABLE `911calls`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `backpack_storage_items`
--
ALTER TABLE `backpack_storage_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `backpack_weapons`
--
ALTER TABLE `backpack_weapons`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `banneds`
--
ALTER TABLE `banneds`
  MODIFY `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `box_item_items`
--
ALTER TABLE `box_item_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `box_item_locations`
--
ALTER TABLE `box_item_locations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `carstorage`
--
ALTER TABLE `carstorage`
  MODIFY `itemID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `factions`
--
ALTER TABLE `factions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `faction_bank_points`
--
ALTER TABLE `faction_bank_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_crafting`
--
ALTER TABLE `faction_crafting`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_craft_ingredients`
--
ALTER TABLE `faction_craft_ingredients`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `faction_craft_recipes`
--
ALTER TABLE `faction_craft_recipes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_finance`
--
ALTER TABLE `faction_finance`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_food_recipes`
--
ALTER TABLE `faction_food_recipes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `faction_garages`
--
ALTER TABLE `faction_garages`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `faction_invoices`
--
ALTER TABLE `faction_invoices`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_logs`
--
ALTER TABLE `faction_logs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=58;

--
-- AUTO_INCREMENT for table `faction_mdc_points`
--
ALTER TABLE `faction_mdc_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `faction_permissions`
--
ALTER TABLE `faction_permissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1304;

--
-- AUTO_INCREMENT for table `faction_permission_tiers`
--
ALTER TABLE `faction_permission_tiers`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=64;

--
-- AUTO_INCREMENT for table `faction_points`
--
ALTER TABLE `faction_points`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `faction_ranks`
--
ALTER TABLE `faction_ranks`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=81;

--
-- AUTO_INCREMENT for table `faction_recipes`
--
ALTER TABLE `faction_recipes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `faction_services`
--
ALTER TABLE `faction_services`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `faction_storage`
--
ALTER TABLE `faction_storage`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_storage_catalog`
--
ALTER TABLE `faction_storage_catalog`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_storage_items`
--
ALTER TABLE `faction_storage_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_tier_permissions`
--
ALTER TABLE `faction_tier_permissions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `faction_uniform_options`
--
ALTER TABLE `faction_uniform_options`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `faction_vehicles`
--
ALTER TABLE `faction_vehicles`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `family_storage_items`
--
ALTER TABLE `family_storage_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `fish_centers`
--
ALTER TABLE `fish_centers`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `fish_center_deposits`
--
ALTER TABLE `fish_center_deposits`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `fish_center_deposit_items`
--
ALTER TABLE `fish_center_deposit_items`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `fish_player_stock`
--
ALTER TABLE `fish_player_stock`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `fish_transaction_ledger`
--
ALTER TABLE `fish_transaction_ledger`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `fish_vehicle_cargo`
--
ALTER TABLE `fish_vehicle_cargo`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `house_storage_items`
--
ALTER TABLE `house_storage_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `interior_instances`
--
ALTER TABLE `interior_instances`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `inventory`
--
ALTER TABLE `inventory`
  MODIFY `invID` int(12) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=163;

--
-- AUTO_INCREMENT for table `loglogin`
--
ALTER TABLE `loglogin`
  MODIFY `no` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=324;

--
-- AUTO_INCREMENT for table `phonebook`
--
ALTER TABLE `phonebook`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `players`
--
ALTER TABLE `players`
  MODIFY `reg_id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `player_paychecks`
--
ALTER TABLE `player_paychecks`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `privatefarm_storage_items`
--
ALTER TABLE `privatefarm_storage_items`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `rental_custom_models`
--
ALTER TABLE `rental_custom_models`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `rental_expiry_notices`
--
ALTER TABLE `rental_expiry_notices`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `salary`
--
ALTER TABLE `salary`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `toys`
--
ALTER TABLE `toys`
  MODIFY `Id` int(10) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `toysveh`
--
ALTER TABLE `toysveh`
  MODIFY `Id` int(10) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `ucp`
--
ALTER TABLE `ucp`
  MODIFY `reg_id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `vehicle`
--
ALTER TABLE `vehicle`
  MODIFY `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=94;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `faction_armor_stock`
--
ALTER TABLE `faction_armor_stock`
  ADD CONSTRAINT `fk_faction_armor_stock` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_bank_points`
--
ALTER TABLE `faction_bank_points`
  ADD CONSTRAINT `fk_faction_bank_point` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_crafting`
--
ALTER TABLE `faction_crafting`
  ADD CONSTRAINT `fk_faction_crafting` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_craft_ingredients`
--
ALTER TABLE `faction_craft_ingredients`
  ADD CONSTRAINT `fk_faction_craft_ingredient_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `faction_craft_recipes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_craft_recipes`
--
ALTER TABLE `faction_craft_recipes`
  ADD CONSTRAINT `fk_faction_craft_recipe_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_finance`
--
ALTER TABLE `faction_finance`
  ADD CONSTRAINT `fk_faction_finance` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_food_recipes`
--
ALTER TABLE `faction_food_recipes`
  ADD CONSTRAINT `fk_faction_food_recipe` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_garages`
--
ALTER TABLE `faction_garages`
  ADD CONSTRAINT `fk_faction_garage` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_invoices`
--
ALTER TABLE `faction_invoices`
  ADD CONSTRAINT `fk_faction_invoice` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`);

--
-- Constraints for table `faction_locker_access`
--
ALTER TABLE `faction_locker_access`
  ADD CONSTRAINT `fk_faction_locker_access_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_logs`
--
ALTER TABLE `faction_logs`
  ADD CONSTRAINT `fk_faction_logs` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_mdc_points`
--
ALTER TABLE `faction_mdc_points`
  ADD CONSTRAINT `fk_faction_mdc_point` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_permissions`
--
ALTER TABLE `faction_permissions`
  ADD CONSTRAINT `fk_faction_permissions` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_permission_presence`
--
ALTER TABLE `faction_permission_presence`
  ADD CONSTRAINT `fk_faction_permission_presence_tier` FOREIGN KEY (`tier_id`) REFERENCES `faction_permission_tiers` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `faction_permission_tiers`
--
ALTER TABLE `faction_permission_tiers`
  ADD CONSTRAINT `fk_faction_permission_tier_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_points`
--
ALTER TABLE `faction_points`
  ADD CONSTRAINT `fk_faction_points` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_ranks`
--
ALTER TABLE `faction_ranks`
  ADD CONSTRAINT `fk_faction_ranks` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_recipes`
--
ALTER TABLE `faction_recipes`
  ADD CONSTRAINT `fk_faction_recipe_config` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_services`
--
ALTER TABLE `faction_services`
  ADD CONSTRAINT `fk_faction_services` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_storage`
--
ALTER TABLE `faction_storage`
  ADD CONSTRAINT `fk_faction_storage` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_storage_catalog`
--
ALTER TABLE `faction_storage_catalog`
  ADD CONSTRAINT `fk_faction_storage_catalog_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_storage_items`
--
ALTER TABLE `faction_storage_items`
  ADD CONSTRAINT `fk_faction_storage_items` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_tier_permissions`
--
ALTER TABLE `faction_tier_permissions`
  ADD CONSTRAINT `fk_faction_tier_permission_tier` FOREIGN KEY (`tier_id`) REFERENCES `faction_permission_tiers` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_uniforms`
--
ALTER TABLE `faction_uniforms`
  ADD CONSTRAINT `fk_faction_uniform_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_uniform_options`
--
ALTER TABLE `faction_uniform_options`
  ADD CONSTRAINT `fk_faction_uniform_option_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_vehicles`
--
ALTER TABLE `faction_vehicles`
  ADD CONSTRAINT `fk_faction_vehicles` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `faction_weapon_settings`
--
ALTER TABLE `faction_weapon_settings`
  ADD CONSTRAINT `fk_faction_weapon_settings_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

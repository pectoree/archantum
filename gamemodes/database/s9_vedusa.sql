-- phpMyAdmin SQL Dump
-- version 5.2.1deb3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Waktu pembuatan: 11 Des 2026 pada 11.49
-- Versi server: 10.11.14-MariaDB-0ubuntu0.24.04.1
-- Versi PHP: 8.3.6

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
-- Prosedur
--
DROP PROCEDURE IF EXISTS `FactionBankTransfer`$$
CREATE PROCEDURE `FactionBankTransfer`(
    IN p_reg_id INT UNSIGNED,
    IN p_faction_id TINYINT UNSIGNED,
    IN p_amount BIGINT UNSIGNED,
    IN p_deposit TINYINT UNSIGNED
)
proc: BEGIN
    DECLARE v_money BIGINT DEFAULT NULL;
    DECLARE v_balance BIGINT UNSIGNED DEFAULT NULL;
    DECLARE v_not_found TINYINT UNSIGNED DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_not_found = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_reg_id IS NULL OR p_reg_id < 1
       OR p_faction_id IS NULL OR p_faction_id < 1
       OR p_amount IS NULL OR p_amount < 1 OR p_amount > 2000000000
       OR p_deposit IS NULL OR p_deposit NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid faction bank transfer arguments';
    END IF;

    START TRANSACTION;

    SELECT `money` INTO v_money
    FROM `players`
    WHERE `reg_id` = p_reg_id
    FOR UPDATE;

    SELECT `balance` INTO v_balance
    FROM `faction_finances`
    WHERE `faction_id` = p_faction_id
    FOR UPDATE;

    IF v_not_found = 1 OR v_money IS NULL OR v_balance IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Player or faction finance record not found';
    END IF;

    IF p_deposit = 1 THEN
        IF v_money < p_amount THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient player funds';
        END IF;

        UPDATE `players`
        SET `money` = `money` - p_amount
        WHERE `reg_id` = p_reg_id;

        UPDATE `faction_finances`
        SET `balance` = `balance` + p_amount
        WHERE `faction_id` = p_faction_id;

        INSERT INTO `faction_transactions`
            (`faction_id`, `actor_reg_id`, `transaction_type`, `amount`,
             `balance_before`, `balance_after`, `description`)
        VALUES
            (p_faction_id, p_reg_id, 'DEPOSIT', p_amount, v_balance,
             v_balance + p_amount, 'Deposit melalui Management Locker');

        SET v_money = v_money - p_amount;
        SET v_balance = v_balance + p_amount;
    ELSE
        IF v_balance < p_amount
           OR v_money > (2147483647 - CAST(p_amount AS SIGNED)) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient faction funds or player wallet limit exceeded';
        END IF;

        UPDATE `players`
        SET `money` = `money` + p_amount
        WHERE `reg_id` = p_reg_id;

        UPDATE `faction_finances`
        SET `balance` = `balance` - p_amount
        WHERE `faction_id` = p_faction_id;

        INSERT INTO `faction_transactions`
            (`faction_id`, `actor_reg_id`, `transaction_type`, `amount`,
             `balance_before`, `balance_after`, `description`)
        VALUES
            (p_faction_id, p_reg_id, 'WITHDRAW', p_amount, v_balance,
             v_balance - p_amount, 'Withdraw melalui Management Locker');

        SET v_money = v_money + p_amount;
        SET v_balance = v_balance - p_amount;
    END IF;

    COMMIT;
    SELECT 1 AS `success`, v_money AS `player_money`,
           CAST(v_balance AS CHAR) AS `faction_balance`;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `911calls`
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
-- Struktur dari tabel `actors`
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
-- Dumping data untuk tabel `actors`
--

INSERT INTO `actors` (`id`, `name`, `skinid`, `bizid`, `posx`, `posy`, `posz`, `posa`, `vuln`, `interior`, `world`, `anim`) VALUES
(1, 'Business Cashier', 172, 1, 2.38, -30.7, 1003.54, 356.98, 1, 10, 1, 0),
(2, 'Business Cashier', 172, 2, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 2, 0),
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
(0, 'Business Cashier', 172, 0, -23.28, -57.39, 1003.54, 0.189999, 1, 6, 0, 0),
(48, 'Nana', 150, -1, -23.4901, -57.3204, 1003.55, 347.597, 1, 6, 0, 5),
(47, 'None', 35, -1, 768.85, 10.382, 1000.71, 172.252, 1, 5, 4, 0),
(49, 'Join Job Otot Y', 71, -1, 905.101, 256.458, 1289.98, 265.467, 1, 0, 0, 0),
(50, 'Open Menu Pencet Y', 71, -1, 913.63, 256.45, 1289.98, 98.9777, 1, 0, 0, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `atms`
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
-- Dumping data untuk tabel `atms`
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
-- Struktur dari tabel `banneds`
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

--
-- Dumping data untuk tabel `banneds`
--

INSERT INTO `banneds` (`id`, `name`, `ip`, `longip`, `ban_expire`, `ban_date`, `last_activity_timestamp`, `admin`, `reason`) VALUES
(1, 'Khareem_Griffin', '116.206.43.77', 0, 0, 1683972956, 0, 'Lennz', '[ USING CLEO ILEGAL ]');

-- --------------------------------------------------------

--
-- Struktur dari tabel `bill`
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
  `phonetarget` int(5) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `bill`
--

INSERT INTO `bill` (`bid`, `type`, `name`, `oname`, `targetname`, `target`, `ammount`, `time`, `phonetarget`) VALUES
(0, 1, 'gery', 'Logan_Hernandez', 'Gery_Vito', 321, 1, 0, 0),
(1, 3, 'Low User Drugs', 'Ajel_Kenword', 'Abraham_Cocchiss', 207, 150, 0, 0),
(2, 1, 'tidak ak mempunyai SIM saat berkendara ', 'Logan_Hernandez', 'Valkrie_Cunny', 661, 200, 0, 0),
(4, 1, 'tidak ada plate', 'Logan_Hernandez', 'Diego_Declaruz', 622, 500, 0, 0),
(5, 1, 'Speeding and no plate', 'Deavon_Harell', 'Robert_Vaqruezz', 940, 500, 1674895687, 5239),
(3, 1, 'tes', 'Edgardo_Vicentte', 'Lennz', 1, 1000, 1683989801, 4229);

-- --------------------------------------------------------

--
-- Struktur dari tabel `bisnis`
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
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `bisnis`
--

INSERT INTO `bisnis` (`ID`, `owner`, `name`, `price`, `type`, `locked`, `money`, `prod`, `bprice0`, `bprice1`, `bprice2`, `bprice3`, `bprice4`, `bprice5`, `bprice6`, `bprice7`, `bprice8`, `bprice9`, `bint`, `extposx`, `extposy`, `extposz`, `extposa`, `intposx`, `intposy`, `intposz`, `intposa`, `pointx`, `pointy`, `pointz`, `visit`, `song_url`) VALUES
(0, 'Thomass_Buscetta', 'Las Venturas', 0, 2, 0, 37, 96, 2, 4, 15, 18, 5, 4, 4, 8, 9, 5, 6, 1456.53, 2773.17, 10.8203, 96.0432, -26.68, -57.92, 1003.54, 357.58, -22.9377, -55.66, 1003.55, 1799043614, '-'),
(1, 'Thomass_Buscetta', 'Market', 0, 5, 0, 0, 100, 3000, 5000, 7000, 10000, 3000, 6000, 9000, 0, 0, 0, 1, 1369, -1279.63, 13.5469, 262.629, 286.14, -40.64, 1001.51, 352.95, 295.071, -38.2298, 1001.52, 1799112765, '-'),
(2, 'Thomass_Buscetta', 'Santa Maria Beach', 1, 2, 0, 0, 100, 9, 5, 5, 7, 0, 0, 0, 0, 0, 0, 6, 392.97, -2064.59, 7.83594, 262.438, -26.68, -57.92, 1003.54, 357.58, -23.0658, -55.6539, 1003.55, 1799149634, '-'),
(3, 'Thomass_Buscetta', 'Santa Maria Beach', 1, 4, 0, 3, 97, 10, 12, 13, 13, 17, 10, 11, 1, 0, 0, 6, 393.811, -2070.08, 7.83594, 275.224, 316.34, -169.6, 999.6, 357.73, 313.505, -165.653, 999.594, 1799149732, '-');

-- --------------------------------------------------------

--
-- Struktur dari tabel `carstorage`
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
-- Struktur dari tabel `dealer`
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
-- Struktur dari tabel `doors`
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
-- Dumping data untuk tabel `doors`
--

INSERT INTO `doors` (`ID`, `name`, `password`, `icon`, `locked`, `admin`, `vip`, `faction`, `family`, `garage`, `custom`, `extvw`, `extint`, `extposx`, `extposy`, `extposz`, `extposa`, `intvw`, `intint`, `intposx`, `intposy`, `intposz`, `intposa`) VALUES
(2, 'Basement Police Departement', '', 19130, 0, 0, 0, 1, -1, 0, 1, 0, 0, 1568.53, -1690.1, 6.21875, 181.421, 0, 10, 227.231, 117.573, 999.025, 272.875),
(3, 'San Andreas City Hall', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1481.13, -1772.14, 18.7891, 349.68, 0, 0, 909.898, 235.439, 1289.99, 358.173),
(8, 'Medical Center', '', 19130, 0, 0, 0, 0, -1, 0, 1, 0, 0, 1172.39, -1323.4, 15.4031, 270.899, 0, 4, 1173.45, -1331.79, -35.4052, 92.1866),
(9, 'Backdoor Medical Center', '', 19130, 0, 0, 0, 3, -1, 0, 1, 0, 0, 1144.86, -1330.07, 13.5857, 82.9833, 0, 4, 1192.79, -1348.26, -35.4052, 77.2507),
(10, 'Rooftop Medical Center', '', 19130, 0, 0, 0, 3, -1, 0, 1, 0, 0, 1161.42, -1329.92, 31.4946, 357.043, 0, 4, 1164.16, -1359.71, -35.4052, 1.26315),
(11, 'News Agency', '', 19130, 0, 0, 0, 0, -1, 0, 1, 0, 0, 649.281, -1360.66, 14.1354, 106.763, 0, 0, 2364.15, -290.093, 1303.75, 358.49),
(12, 'Backend SANA', '', 19130, 0, 0, 0, 4, -1, 0, 1, 0, 0, 740.203, -1351.44, 14.7142, 263.263, 0, 0, 2367.7, -271.329, 1305.4, 186.637),
(13, 'Bank of Los Santos', '', 19130, 0, 0, 0, 0, -1, 0, 1, 0, 0, 1465.1, -1009.93, 26.8438, 176.237, 0, 0, -988.573, 1444.3, 1340.63, 0.340923),
(15, 'VIP Room', '', 19130, 0, 0, 1, 0, -1, 0, 1, 0, 0, 1015.47, -1549.41, 14.8594, 280.961, 0, 3, -2636.41, 1402.83, 906.461, 16.025),
(5, 'The Strip Club', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2421.63, -1219.44, 25.5489, 185.134, 0, 2, 1204.8, -13.6467, 1000.92, 359.948),
(22, 'Bar Room', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1752.59, 1073.04, -25.3858, 91.0427, 0, 0, 2081.47, 2345.46, -89.1952, 90.2477),
(28, 'Valet Tower Apartement', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 327.642, -1512.93, 36.0325, 231.505, 0, 0, -1760.04, 1109.86, -48.9807, 182.925),
(27, 'Meat Factory', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2008.76, -2066.07, 13.5469, 94.2386, 0, 1, 932.882, 2129.67, 1011.02, 268.562),
(14, 'Driving School', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1219.2, -1812.02, 16.5938, 180.641, 0, 3, -2029.82, -119.282, 1035.17, 359.469),
(17, 'Police Departement', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 10, 246.478, 107.299, 1003.22, 21.5055, 0, 0, 1555.49, -1675.5, 16.1953, 83.9701),
(21, 'Rooftop SANA', '', 19130, 0, 0, 0, 4, -1, 0, 0, 0, 0, 737.833, -1353.2, 25.2202, 266.396, 0, 0, 2368.88, -259.034, 1305.43, 89.3109),
(58, 'Casino', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1022.52, -1121.66, 23.872, 179.909, 0, 12, 1133.17, -15.4906, 1000.68, 358.832),
(60, 'Brankas', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, -990.334, 1460.98, 1340.63, 180.506, 0, 0, -987.758, 1480.63, 1336.3, 92.3523),
(56, 'Rehabilitation Hospital', '', 19130, 0, 0, 0, 3, -1, 0, 0, 0, 0, 2200.97, -63.459, 27.2676, 274.409, 0, 0, 1175.88, -1326.17, -44.2836, 92.4885),
(20, 'Rooftop SAGS', '', 19130, 0, 0, 0, 2, -1, 0, 0, 0, 0, 1437.87, -1789.83, 33.4297, 95.4358, 0, 0, 923.571, 262.405, 1289.98, 182.246),
(93, 'Basement Apartement', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 292.98, -1495.11, 24.9219, 241.008, 0, 0, -1749.57, 1102.75, -48.9885, 92.0796),
(25, 'BOLF Traphouse', 'lensa', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2457.46, -1759.61, 13.5903, 311.722, 0, 6, 744.303, 1443.57, 1102.7, 26.4906),
(0, 'Taxi Lounge', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 694.397, -449.836, 16.4964, 178.113, 0, 1, -2158.6, 643.128, 1052.38, 181.537),
(7, 'Crack House', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2165.99, -1671.37, 15.0789, 236.752, 0, 5, 318.66, 1114.67, 1083.88, 356.211),
(16, 'Cocaine House', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2351.76, -1170.35, 28.0673, 7.41934, 0, 5, 2352.81, -1180.95, 1027.98, 83.8099),
(18, 'Meth House', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 2002.5, -1782.41, 13.5469, 184.31, 0, 2, 1.95954, -3.07566, 999.428, 105.281),
(19, 'GARAGE (JANGAN DI HAPUS)', '1', 19130, 0, 0, 0, 0, -1, 1, 1, 0, 0, 1747.2, -2669.76, 13.5469, 329.481, 0, 0, 2486.9, -2562.1, 2501.09, 179.773),
(4, 'Balai Kota', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, -1514.83, 2519.03, 56.0703, 4.25947, 0, 0, 2318.92, -1786.32, 1600.75, 81.1519),
(6, 'Rooftop Police Departement', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1564.98, -1666.93, 28.3956, 346.838, 0, 10, 218.115, 123.567, 1007.3, 261.605),
(23, 'JANGAN DI HAPUS', '0', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1744.13, -2674.13, 13.5469, 329.567, 0, 1, 2260.57, -682.905, 1320.51, 7.49941),
(24, 'DEALER GLORYPEACE', '', 19130, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1286.77, -1329.39, 13.5591, 91.2592, 0, 11, 885.322, -1735.44, -55.5734, 265.285);

-- --------------------------------------------------------

--
-- Struktur dari tabel `factions`
--

CREATE TABLE `factions` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `faction_name` varchar(64) NOT NULL,
  `faction_type` varchar(16) NOT NULL DEFAULT 'NONE',
  `faction_color` int(10) UNSIGNED NOT NULL DEFAULT 4294967295,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `factions`
--

INSERT INTO `factions` (`faction_id`, `faction_name`, `faction_type`, `faction_color`, `enabled`, `created_at`, `updated_at`) VALUES
(1, 'Arch Police Center', 'SAPD', 4294967295, 1, '2026-12-07 15:18:10', '2026-12-10 12:49:14'),
(2, 'Arch Medical Center', 'SAMD', 4294967295, 1, '2026-12-07 15:18:10', '2026-12-10 12:49:14'),
(3, 'Arch News Center', 'SANA', 4294967295, 1, '2026-12-07 15:18:10', '2026-12-10 12:49:14'),
(4, 'Arch Government Center', 'SAGS', 4294967295, 1, '2026-12-07 15:18:10', '2026-12-10 12:49:14'),
(5, 'SACF', 'SACF', 4294967295, 1, '2026-12-07 15:18:10', '2026-12-10 12:49:14'),
(6, 'for', 'SAPD', 4294967295, 1, '2026-12-10 13:16:27', '2026-12-10 13:16:27');

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_component_boxes`
--

CREATE TABLE `faction_component_boxes` (
  `box_id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `buyer_id` int(10) UNSIGNED NOT NULL,
  `amount` int(10) UNSIGNED NOT NULL,
  `status` tinyint(3) UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=CARRIED, 1=LOADED, 2=DELIVERING, 3=DELIVERED, 4=PENDING_PAYMENT',
  `vehicle_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0 COMMENT 'faction_vehicles.vehicle_id while loaded',
  `delivery_id` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_component_deliveries`
--

CREATE TABLE `faction_component_deliveries` (
  `delivery_id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `amount` int(10) UNSIGNED NOT NULL,
  `applied` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_component_stock`
--

CREATE TABLE `faction_component_stock` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `component_stock` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `faction_component_stock`
--

INSERT INTO `faction_component_stock` (`faction_id`, `component_stock`, `updated_at`) VALUES
(1, 0, '2026-12-11 06:16:03'),
(2, 0, '2026-12-11 06:16:03'),
(3, 0, '2026-12-11 06:16:03'),
(4, 0, '2026-12-11 06:16:03'),
(5, 0, '2026-12-11 06:16:03'),
(6, 0, '2026-12-11 06:16:03');

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_finances`
--

CREATE TABLE `faction_finances` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `balance` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `faction_finances`
--

INSERT INTO `faction_finances` (`faction_id`, `balance`, `updated_at`) VALUES
(1, 0, '2026-12-07 15:18:10'),
(2, 0, '2026-12-07 15:18:10'),
(3, 0, '2026-12-07 15:18:10'),
(4, 0, '2026-12-07 15:18:10'),
(5, 0, '2026-12-07 15:18:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_locker_settings`
--

CREATE TABLE `faction_locker_settings` (
  `point_id` bigint(20) UNSIGNED NOT NULL,
  `take_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_payroll_config`
--

CREATE TABLE `faction_payroll_config` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `salary_amount` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `interval_seconds` int(10) UNSIGNED NOT NULL DEFAULT 3600,
  `enabled` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `faction_payroll_config`
--

INSERT INTO `faction_payroll_config` (`faction_id`, `salary_amount`, `interval_seconds`, `enabled`, `updated_at`) VALUES
(1, 0, 3600, 0, '2026-12-07 15:18:10'),
(2, 0, 3600, 0, '2026-12-07 15:18:10'),
(3, 0, 3600, 0, '2026-12-07 15:18:10'),
(4, 0, 3600, 0, '2026-12-07 15:18:10'),
(5, 0, 3600, 0, '2026-12-07 15:18:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_payroll_state`
--

CREATE TABLE `faction_payroll_state` (
  `player_reg_id` int(10) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `last_paid_at` datetime DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_points`
--

CREATE TABLE `faction_points` (
  `point_id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `point_type` varchar(32) NOT NULL,
  `point_name` varchar(80) NOT NULL DEFAULT '',
  `pos_x` double NOT NULL DEFAULT 0,
  `pos_y` double NOT NULL DEFAULT 0,
  `pos_z` double NOT NULL DEFAULT 0,
  `pos_a` double NOT NULL DEFAULT 0,
  `virtual_world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `min_rank` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `config` longtext DEFAULT NULL,
  `legacy_table` varchar(32) DEFAULT NULL,
  `legacy_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `active_locker_key` varchar(64) GENERATED ALWAYS AS (case when `enabled` = 1 and `point_type` in ('LOCKER','LOCKER_MANAGEMENT') then concat(`faction_id`,':',`point_type`) else NULL end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `faction_points`
--

INSERT INTO `faction_points` (`point_id`, `faction_id`, `point_type`, `point_name`, `pos_x`, `pos_y`, `pos_z`, `pos_a`, `virtual_world`, `interior`, `min_rank`, `enabled`, `config`, `legacy_table`, `legacy_id`, `created_at`, `updated_at`) VALUES
(1, 1, 'LOCKER', 'Faction Locker #0', 261.46099853515625, 110.6259994506836, 1004.6199951171875, 0, 0, 10, 0, 1, NULL, 'lockers', 0, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(2, 3, 'LOCKER', 'Faction Locker #1', 1165.699951171875, -1326.02001953125, -35.40520095825195, 0, 0, 4, 0, 1, NULL, 'lockers', 1, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(3, 2, 'LOCKER', 'Faction Locker #2', 890.5390014648438, 259.0530090332031, 1289.97998046875, 0, 0, 0, 0, 1, NULL, 'lockers', 2, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(4, 4, 'LOCKER', 'Faction Locker #3', 2372.64990234375, -271.8590087890625, 1305.4000244140625, 0, 0, 0, 0, 1, NULL, 'lockers', 3, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(5, 5, 'LOCKER', 'Faction Locker #4', -4117.60986328125, 863.8569946289062, 10.025699615478516, 0, 0, 0, 0, 1, NULL, 'lockers', 4, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(6, 5, 'LOCKER', 'Faction Locker #6', 327.70098876953125, -1832.719970703125, 4.4174699783325195, 0, 0, 0, 0, 0, NULL, 'lockers', 6, '2026-12-07 15:18:10', '2026-12-11 10:12:33'),
(8, 1, 'GARAGE', 'Faction Garage #0', 1531.31005859375, -1671.8399658203125, 6.21875, 197.6739959716797, 0, 0, 0, 1, NULL, 'faction_vehpoint', 0, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(9, 2, 'GARAGE', 'Faction Garage #1', 1479.9000244140625, -1826.530029296875, 13.546899795532227, 183.65199279785156, 0, 0, 0, 1, NULL, 'faction_vehpoint', 1, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(10, 3, 'GARAGE', 'Faction Garage #2', 1129.7900390625, -1323.7900390625, 13.744099617004395, 259.97198486328125, 0, 0, 0, 1, NULL, 'faction_vehpoint', 2, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(11, 4, 'GARAGE', 'Faction Garage #3', 743.2769775390625, -1345.81005859375, 13.841400146484375, 355.5159912109375, 0, 0, 0, 1, NULL, 'faction_vehpoint', 3, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(12, 3, 'GARAGE', 'Faction Garage #4', 1163.719970703125, -1311.3399658203125, 31.49049949645996, 9.272970199584961, 0, 0, 0, 1, NULL, 'faction_vehpoint', 4, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(13, 1, 'GARAGE', 'Faction Garage #5', 1557.8399658203125, -1654.510009765625, 28.395599365234375, 340.0220031738281, 0, 0, 0, 1, NULL, 'faction_vehpoint', 5, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(14, 2, 'GARAGE', 'Faction Garage #6', 1422.9000244140625, -1794.81005859375, 33.4296989440918, 34.19029998779297, 0, 0, 0, 1, NULL, 'faction_vehpoint', 6, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(15, 4, 'GARAGE', 'Faction Garage #7', 741.2930297851562, -1348.68994140625, 25.220199584960938, 184.8820037841797, 0, 0, 0, 1, NULL, 'faction_vehpoint', 7, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(16, 5, 'GARAGE', 'Faction Garage #8', 315.1990051269531, -1842.4200439453125, 3.5411999225616455, 81.78829956054688, 0, 0, 0, 1, NULL, 'faction_vehpoint', 8, '2026-12-07 15:18:10', '2026-12-07 15:18:10'),
(23, 5, 'GUDANG', 'Gudang SACF #0', 325.3299865722656, -1830.9300537109375, 4.4580302238464355, 0, 0, 0, 0, 1, NULL, 'pedagang', 0, '2026-12-07 15:18:10', '2026-12-07 15:18:10');

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_point_items`
--

CREATE TABLE `faction_point_items` (
  `item_id` bigint(20) UNSIGNED NOT NULL,
  `point_id` bigint(20) UNSIGNED NOT NULL,
  `item_type` varchar(32) NOT NULL DEFAULT 'ITEM',
  `item_name` varchar(80) NOT NULL,
  `item_model` int(11) NOT NULL DEFAULT 0,
  `quantity` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `price` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `min_rank` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_ranks`
--

CREATE TABLE `faction_ranks` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `rank_id` tinyint(3) UNSIGNED NOT NULL,
  `rank_name` varchar(32) NOT NULL,
  `rank_order` smallint(5) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `faction_ranks`
--

INSERT INTO `faction_ranks` (`faction_id`, `rank_id`, `rank_name`, `rank_order`) VALUES
(1, 1, 'Officer', 1),
(1, 2, 'Staff', 2),
(1, 3, 'Warden', 3),
(1, 4, 'Captain', 4),
(1, 5, 'Commander', 5),
(1, 6, 'General', 6),
(2, 1, 'Officer', 1),
(2, 2, 'Staff', 2),
(2, 3, 'Paramedic', 3),
(2, 4, 'Specialist', 4),
(2, 5, 'Commissioner', 5),
(2, 6, 'Doctor', 6),
(3, 1, 'Officer', 1),
(3, 2, 'Staff', 2),
(3, 3, 'Reporter', 3),
(3, 4, 'Producer', 4),
(3, 5, 'Manager', 5),
(3, 6, 'Director', 6),
(4, 1, 'Officer', 1),
(4, 2, 'Agent Staff', 2),
(4, 3, 'Regent', 3),
(4, 4, 'Mayor', 4),
(4, 5, 'Gubernur', 5),
(4, 6, 'President', 6),
(5, 1, 'Officer', 1),
(5, 2, 'Staff', 2),
(5, 3, 'Senior Staff', 3),
(5, 4, 'Juru Masak', 4),
(5, 5, 'Wakil Bos', 5),
(5, 6, 'Bos Pedagang', 6),
(6, 1, 'Officer', 1),
(6, 2, 'Staff', 2),
(6, 3, 'Warden', 3),
(6, 4, 'Captain', 4),
(6, 5, 'Commander', 5),
(6, 6, 'General', 6);

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_rank_payroll_config`
--

CREATE TABLE `faction_rank_payroll_config` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `rank_id` int(10) UNSIGNED NOT NULL,
  `salary_amount` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `interval_seconds` int(10) UNSIGNED NOT NULL DEFAULT 3600,
  `enabled` tinyint(1) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_rank_payroll_state`
--

CREATE TABLE `faction_rank_payroll_state` (
  `player_reg_id` int(10) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `rank_id` int(10) UNSIGNED NOT NULL,
  `accumulated_seconds` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `last_paid_at` datetime DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_rank_permissions`
--

CREATE TABLE `faction_rank_permissions` (
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `rank_id` tinyint(3) UNSIGNED NOT NULL,
  `permission_key` varchar(39) NOT NULL,
  `allowed` tinyint(3) UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_transactions`
--

CREATE TABLE `faction_transactions` (
  `transaction_id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `actor_reg_id` int(10) UNSIGNED DEFAULT NULL,
  `recipient_reg_id` int(10) UNSIGNED DEFAULT NULL,
  `transaction_type` varchar(32) NOT NULL,
  `amount` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `balance_before` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `balance_after` bigint(20) UNSIGNED NOT NULL DEFAULT 0,
  `description` varchar(255) NOT NULL DEFAULT '',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_uniforms`
--

CREATE TABLE `faction_uniforms` (
  `uniform_id` int(10) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `skin_id` smallint(5) UNSIGNED NOT NULL,
  `label` varchar(32) NOT NULL DEFAULT '',
  `sort_order` smallint(5) UNSIGNED NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_vehicles`
--

CREATE TABLE `faction_vehicles` (
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `faction_id` tinyint(3) UNSIGNED NOT NULL,
  `vehicle_name` varchar(80) NOT NULL DEFAULT '',
  `model_id` smallint(5) UNSIGNED NOT NULL,
  `color1` smallint(6) NOT NULL DEFAULT -1,
  `color2` smallint(6) NOT NULL DEFAULT -1,
  `paintjob` tinyint(3) UNSIGNED NOT NULL DEFAULT 3,
  `pos_x` double NOT NULL DEFAULT 0,
  `pos_y` double NOT NULL DEFAULT 0,
  `pos_z` double NOT NULL DEFAULT 0,
  `pos_a` double NOT NULL DEFAULT 0,
  `virtual_world` int(11) NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0,
  `respawn_delay` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `status` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `last_driver` varchar(25) NOT NULL DEFAULT '',
  `engine_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `body_cost` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `engine_fixed` tinyint(1) NOT NULL DEFAULT 0,
  `body_fixed` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;


--
-- Struktur dari tabel `faction_vehicle_mods`
--

CREATE TABLE `faction_vehicle_mods` (
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `component_id` smallint(5) UNSIGNED NOT NULL,
  PRIMARY KEY (`vehicle_id`, `slot_id`),
  CONSTRAINT `fk_faction_vehicle_mods_vehicle` FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_vehicle_attachments`
--

CREATE TABLE `faction_vehicle_attachments` (
  `vehicle_id` bigint(20) UNSIGNED NOT NULL,
  `slot_id` tinyint(3) UNSIGNED NOT NULL,
  `model_id` int(10) UNSIGNED NOT NULL,
  `offset_x` double NOT NULL DEFAULT 0,
  `offset_y` double NOT NULL DEFAULT 0,
  `offset_z` double NOT NULL DEFAULT 0,
  `rotation_x` double NOT NULL DEFAULT 0,
  `rotation_y` double NOT NULL DEFAULT 0,
  `rotation_z` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`vehicle_id`, `slot_id`),
  CONSTRAINT `fk_faction_vehicle_attachments_vehicle` FOREIGN KEY (`vehicle_id`) REFERENCES `faction_vehicles` (`vehicle_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `faction_vehpoint`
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

--
-- Dumping data untuk tabel `faction_vehpoint`
--

INSERT INTO `faction_vehpoint` (`id`, `owner`, `type`, `posx`, `posy`, `posz`, `posa`, `world`, `interior`) VALUES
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
-- Struktur dari tabel `familys`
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
  `Ammo15` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `garkot`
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
-- Dumping data untuk tabel `garkot`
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
(10, 1272.58, -1551.47, 13.5584, 175.805, 1284.52, -1552.12, 13.5519, 175.745, 0, 0),
(11, 373.008, -2034.59, 7.67188, 176.954, 369.793, -2043.32, 7.67188, 315.114, 0, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `gates`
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

--
-- Dumping data untuk tabel `gates`
--

INSERT INTO `gates` (`ID`, `model`, `password`, `admin`, `vip`, `faction`, `family`, `speed`, `cX`, `cY`, `cZ`, `cRX`, `cRY`, `cRZ`, `oX`, `oY`, `oZ`, `oRX`, `oRY`, `oRZ`) VALUES
(2, 19912, '2', 0, 0, 0, -1, 2, 782.383, -1330.31, 13.8469, 0, 0, 0, 782.383, -1330.31, 9.64686, 0, 0, 0),
(3, 19912, '25', 0, 0, 4, -1, 2, 782.599, -1384.81, 14.0708, 0, 0, -0.7, 782.599, -1384.81, 9.83082, 0, 0, -0.7),
(7, 19912, '2301', 0, 0, 0, -1, 2, 1251.28, -767.254, 91.7722, 0, 0, 0, 1251.28, -767.254, 88.0123, 0, 0, 0),
(8, 19912, '', 0, 0, 1, -1, 2, 1539.69, -1633.34, 14.1265, 0, 0, -89.5, 1539.69, -1633.34, 9.59418, 0, 0, -89.5),
(9, 1495, '', 0, 0, 1, -1, 2, 1539.65, -1618.65, 12.4869, 0, 0, -90.6, 1539.65, -1618.65, 12.4869, 0, 0, 1.3),
(10, 989, '', 0, 0, 3, -1, 2, 1146.33, -1291.35, 14.225, 0, 0, 106.6, 1146.33, -1291.35, 10.735, 0, 0, 106.6),
(11, 989, '', 0, 0, 3, -1, 2, 1146.37, -1369.35, 14.4153, 0, 0, -74, 1146.37, -1369.35, 10.8453, 0, 0, -74),
(12, 19912, 'ajel', 0, 0, 0, -1, 2, 174.963, -1350.54, 69.1015, 0, 0, -5, 166.766, -1349.85, 69.1015, 0, 0, 0),
(17, 19912, '222', 0, 0, 0, -1, 2, 408.245, -1254.79, 50.9459, 0, 2.1, 21.8, 408.151, -1254.82, 48.1577, 0, 2.1, 21.8),
(34, 1556, '1', 0, 0, 2, -1, 2, 917.466, 254.528, 1288.99, 0, 0, 89.9, 917.466, 254.528, 1288.99, 0, 0, 3.50004),
(35, 1556, '', 0, 0, 2, -1, 2, 902.806, 254.555, 1288.94, 0, 0, 91.3, 902.806, 254.555, 1288.94, 0, 0, -173.5),
(38, 975, '102', 0, 0, 0, -1, 2, 17.6047, -2669.93, 41.3259, 0, 0, -90.6, 17.515, -2678.5, 41.3259, 0, 0, -90.6),
(39, 975, '102', 0, 0, 0, -1, 2, 17.458, -2702.76, 41.3426, 0, 0, 88.5, 17.686, -2694.05, 41.3426, 0, 0, 88.5);

-- --------------------------------------------------------

--
-- Struktur dari tabel `gstations`
--

CREATE TABLE `gstations` (
  `id` int(11) NOT NULL DEFAULT 0,
  `stock` int(11) NOT NULL DEFAULT 10000,
  `posx` float DEFAULT 0,
  `posy` float DEFAULT 0,
  `posz` float DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `gstations`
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
-- Struktur dari tabel `houses`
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
  `houseAmmo10` int(12) DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `inventory`
--

CREATE TABLE `inventory` (
  `ID` int(12) DEFAULT 0,
  `invID` int(12) NOT NULL,
  `invItem` varchar(32) DEFAULT NULL,
  `invModel` int(12) DEFAULT 0,
  `invQuantity` int(12) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `inventory`
--

INSERT INTO `inventory` (`ID`, `invID`, `invItem`, `invModel`, `invQuantity`) VALUES
(1, 1, 'Sprunk', 2958, 8),
(1, 2, 'Snack', 2768, 7),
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
(1, 155, 'Sprunk', 2958, 10),
(1, 156, 'Snack', 2768, 10),
(1, 157, 'Phone', 18867, 1),
(1, 159, 'Fish Rod', 18632, 1),
(1, 160, 'Bait', 19566, 12),
(1, 161, 'Ikan', 19630, 2),
(1, 164, 'Antidepressant', 1575, 3),
(1, 166, 'Medicine', 1575, 7);

-- --------------------------------------------------------

--
-- Struktur dari tabel `jobprice`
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
-- Dumping data untuk tabel `jobprice`
--

INSERT INTO `jobprice` (`id`, `sjforklift`, `sjmower`, `sjsweeper`, `sjbus`, `sjtrashmaster`, `jobpizza`, `jobbutcher`, `jobpemerassusu`, `jobreflenish`, `jobtrucker`, `drugdealer1`, `drugdealer2`, `drugdealer3`, `jobminer`, `production1`, `production2`, `production3`, `hauling1`, `hauling2`, `hauling3`, `factionprice`) VALUES
(0, 450, 250, 175, 250, 40, 200, 275, 250, 250, 20, 87, 55, 85, 330, 125, 150, 200, 1250, 1230, 1150, 270);

-- --------------------------------------------------------

--
-- Struktur dari tabel `lockers`
--

CREATE TABLE `lockers` (
  `id` int(11) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `posx` float NOT NULL DEFAULT 0,
  `posy` float NOT NULL DEFAULT 0,
  `posz` float NOT NULL DEFAULT 0,
  `interior` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `lockers`
--

INSERT INTO `lockers` (`id`, `type`, `posx`, `posy`, `posz`, `interior`) VALUES
(0, 1, 261.461, 110.626, 1004.62, 10),
(1, 3, 1165.7, -1326.02, -35.4052, 4),
(2, 2, 890.539, 259.053, 1289.98, 0),
(3, 4, 2372.65, -271.859, 1305.4, 0),
(4, 5, -4117.61, 863.857, 10.0257, 0),
(6, 5, 327.701, -1832.72, 4.41747, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `loglogin`
--

CREATE TABLE `loglogin` (
  `no` int(11) NOT NULL,
  `username` varchar(40) NOT NULL DEFAULT 'None',
  `reg_id` int(11) NOT NULL DEFAULT 0,
  `password` varchar(40) NOT NULL DEFAULT 'None',
  `time` varchar(40) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `loglogin`
--

INSERT INTO `loglogin` (`no`, `username`, `reg_id`, `password`, `time`) VALUES
(1, 'Lennz', 3, 'Gioo1607', '2023-05-13 01:16:54'),
(2, 'Lennz', 3, 'Gioo1607', '2023-05-13 01:45:24'),
(3, 'Bertt', 9, 'xiaomi.com', '2023-05-13 02:00:32'),
(4, 'Bertt', 9, 'xiaomi.com', '2023-05-13 02:07:57'),
(5, 'Jexxy', 6, 'yondaime', '2023-05-13 02:15:06'),
(6, 'Bertt', 9, 'xiaomi.com', '2023-05-13 02:21:44'),
(7, 'Bertt', 9, 'xiaomi.com', '2023-05-13 03:16:01'),
(8, 'Jexxy', 6, 'yondaime', '2023-05-13 03:18:44'),
(9, 'EduardoBrindent', 18, '040413', '2023-05-13 03:31:35'),
(10, 'wayu1', 8, 'oktawahyu123', '2023-05-13 03:37:51'),
(11, 'Lennz', 3, 'Gioo1607', '2023-05-13 03:41:35'),
(12, 'Fanxz', 19, 'farhanxz', '2023-05-13 03:44:13'),
(13, 'EduardoBrindent', 18, '040413', '2023-05-13 03:44:51'),
(14, 'Jexxy', 6, 'yondaime', '2023-05-13 03:45:40'),
(15, 'Lennz', 3, 'Gioo1607', '2023-05-13 03:47:30'),
(16, 'Jexxy', 6, 'yondaime', '2023-05-13 03:53:36'),
(17, 'Fanxz', 19, 'farhanxz', '2023-05-13 03:54:40'),
(18, 'Lennz', 3, 'Gioo1607', '2023-05-13 04:39:24'),
(19, 'Bertt', 9, 'xiaomi.com', '2023-05-13 05:10:03'),
(20, 'Bertt', 9, 'xiaomi.com', '2023-05-13 05:24:46'),
(21, 'Lennz', 3, 'Gioo1607', '2023-05-13 06:27:31'),
(22, 'Lennz', 3, 'Gioo1607', '2023-05-13 06:42:15'),
(23, 'Lennz', 3, 'Gioo1607', '2023-05-13 06:47:23'),
(24, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 07:03:42'),
(25, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 07:04:40'),
(26, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 07:04:49'),
(27, 'varzyrel', 7, 'varzyvarel', '2023-05-13 07:21:50'),
(28, 'Lennz', 3, 'Gioo1607', '2023-05-13 07:22:10'),
(29, 'SHOKO', 25, 'wahdi789', '2023-05-13 07:22:19'),
(30, 'EduardoBrindent', 18, '040413', '2023-05-13 07:23:02'),
(31, 'Lennz', 3, 'Gioo1607', '2023-05-13 07:30:23'),
(32, 'Rasul', 16, 'Arief4321', '2023-05-13 07:35:28'),
(33, 'Fanxz', 19, 'farhanxz', '2023-05-13 07:35:42'),
(34, 'Bertt', 9, 'xiaomi.com', '2023-05-13 07:36:29'),
(35, 'Bertt', 9, 'xiaomi.com', '2023-05-13 07:42:04'),
(36, 'Bertt', 9, 'xiaomi.com', '2023-05-13 07:44:52'),
(37, 'wayu1', 8, 'oktawahyu123', '2023-05-13 07:45:57'),
(38, 'Jexxy', 6, 'yondaime', '2023-05-13 07:47:26'),
(39, 'Rasul', 16, 'Arief4321', '2023-05-13 07:51:42'),
(40, 'Jexxy', 6, 'yondaime', '2023-05-13 07:54:06'),
(41, 'Drayen', 32, 'apacobazz', '2023-05-13 07:55:52'),
(42, 'Drayen', 32, 'apacobazz', '2023-05-13 07:58:48'),
(43, 'Buble', 11, 'bocahepep', '2023-05-13 07:59:48'),
(44, 'Buble', 11, 'bocahepep', '2023-05-13 07:59:54'),
(45, 'Bertt', 9, 'xiaomi.com', '2023-05-13 08:00:54'),
(46, 'Drayen', 32, 'apacobazz', '2023-05-13 08:01:10'),
(47, 'varzyrel', 7, 'varzyvarel', '2023-05-13 08:02:39'),
(48, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 08:03:22'),
(49, 'Drayen', 32, 'apacobazz', '2023-05-13 08:03:56'),
(50, 'wayu1', 8, 'oktawahyu123', '2023-05-13 08:12:19'),
(51, 'varzyrel', 7, 'varzyvarel', '2023-05-13 08:13:51'),
(52, 'Fanxz', 19, 'farhanxz', '2023-05-13 08:15:46'),
(53, 'Bertt', 9, 'xiaomi.com', '2023-05-13 08:16:07'),
(54, 'Rasul', 16, 'Arief4321', '2023-05-13 08:18:09'),
(55, 'Fanxz', 19, 'farhanxz', '2023-05-13 08:18:19'),
(56, 'SHOKO', 25, 'wahdi789', '2023-05-13 08:18:33'),
(57, 'Rasul', 16, 'Arief4321', '2023-05-13 08:24:32'),
(58, 'Bertt', 9, 'xiaomi.com', '2023-05-13 08:25:56'),
(59, 'Jexxy', 6, 'yondaime', '2023-05-13 08:26:30'),
(60, 'Lennz', 3, 'Gioo1607', '2023-05-13 08:27:38'),
(61, 'varzyrel', 7, 'varzyvarel', '2023-05-13 08:29:42'),
(62, 'Broklyn', 31, 'akuada34', '2023-05-13 08:30:50'),
(63, 'Seznoz', 35, 'makassar15', '2023-05-13 08:31:37'),
(64, 'SHOKO', 25, 'wahdi789', '2023-05-13 08:35:23'),
(65, 'Buble', 11, 'bocahepep', '2023-05-13 08:41:26'),
(66, 'SHOKO', 25, 'wahdi789', '2023-05-13 08:41:41'),
(67, 'Rasul', 16, 'Arief4321', '2023-05-13 08:42:59'),
(68, 'Buble', 11, 'bocahepep', '2023-05-13 08:43:55'),
(69, 'Bertt', 9, 'xiaomi.com', '2023-05-13 08:48:21'),
(70, 'Buble', 11, 'bocahepep', '2023-05-13 08:49:00'),
(71, 'Habibi', 37, 'abi4321', '2023-05-13 08:52:38'),
(72, 'Rasul', 16, 'Arief4321', '2023-05-13 08:53:32'),
(73, 'SHOKO', 25, 'wahdi789', '2023-05-13 08:53:42'),
(74, 'Bertt', 9, 'xiaomi.com', '2023-05-13 09:02:27'),
(75, 'Fanxz', 19, 'farhanxz', '2023-05-13 09:03:57'),
(76, 'Bertt', 9, 'xiaomi.com', '2023-05-13 09:08:32'),
(77, 'Jexxy', 6, 'yondaime', '2023-05-13 09:09:44'),
(78, 'Lennz', 3, 'Gioo1607', '2023-05-13 09:10:54'),
(79, 'Habibi', 37, 'abi4321', '2023-05-13 09:12:40'),
(80, 'Robert', 21, '4954123786wahyu', '2023-05-13 09:16:42'),
(81, 'Zheans', 24, 'rafi1602', '2023-05-13 09:17:21'),
(82, 'Bertt', 9, 'xiaomi.com', '2023-05-13 09:27:13'),
(83, 'SHOKO', 25, 'wahdi789', '2023-05-13 09:27:20'),
(84, 'Rasul', 16, 'Arief4321', '2023-05-13 09:28:58'),
(85, 'SHOKO', 25, 'wahdi789', '2023-05-13 09:32:54'),
(86, 'Jexxy', 6, 'yondaime', '2023-05-13 09:35:54'),
(87, 'Maulle', 36, 'Arief4321', '2023-05-13 09:36:57'),
(88, 'Rasul', 16, 'Arief4321', '2023-05-13 09:37:21'),
(89, 'Rasul', 16, 'Arief4321', '2023-05-13 09:50:49'),
(90, 'Bertt', 9, 'xiaomi.com', '2023-05-13 09:52:44'),
(91, 'Robert', 21, '4954123786wahyu', '2023-05-13 09:56:10'),
(92, 'ibnuuu', 30, 'ibnu123', '2023-05-13 09:58:10'),
(93, 'Maulle', 36, 'Arief4321', '2023-05-13 09:59:15'),
(94, 'Bertt', 9, 'xiaomi.com', '2023-05-13 10:01:40'),
(95, 'Bertt', 9, 'xiaomi.com', '2023-05-13 10:04:04'),
(96, 'Robert', 21, '4954123786wahyu', '2023-05-13 10:04:11'),
(97, 'SHOKO', 25, 'wahdi789', '2023-05-13 10:06:34'),
(98, 'Jexxy', 6, 'yondaime', '2023-05-13 10:06:41'),
(99, 'Caramel', 40, 'fatir123', '2023-05-13 10:06:55'),
(100, 'Fanxz', 19, 'farhanxz', '2023-05-13 10:07:55'),
(101, 'Ralph', 41, 'GOrengan123', '2023-05-13 10:09:30'),
(102, 'Robert', 21, '4954123786wahyu', '2023-05-13 10:10:10'),
(103, 'Kazee', 38, 'mitinglagi', '2023-05-13 10:14:11'),
(104, 'Ralph', 41, 'GOrengan123', '2023-05-13 10:16:29'),
(105, 'Ipank', 20, 'dianasulistiani19', '2023-05-13 10:23:10'),
(106, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:26:37'),
(107, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:27:32'),
(108, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:28:51'),
(109, 'Vincent13', 1, 'vincent9090', '2023-05-13 10:29:19'),
(110, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:29:29'),
(111, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:30:09'),
(112, 'jhonkopinks', 14, 'rebankrb1', '2023-05-13 10:32:27'),
(113, 'Vincent13', 1, 'vincent9090', '2023-05-13 10:39:31'),
(114, 'Lennz', 3, 'Gioo1607', '2023-05-13 10:41:00'),
(115, 'Lennz', 3, 'Gioo1607', '2023-05-13 12:20:22'),
(116, 'Vincent13', 1, 'vincent9090', '2023-05-13 12:24:22'),
(117, 'Lennz', 3, 'Gioo1607', '2023-05-13 12:38:14'),
(118, 'SHOKO', 25, 'wahdi789', '2023-05-13 13:23:37'),
(119, 'Robert', 21, '4954123786wahyu', '2023-05-13 13:23:55'),
(120, 'Jexxy', 6, 'yondaime', '2023-05-13 13:26:38'),
(121, 'Maulle', 36, 'Arief4321', '2023-05-13 13:27:26'),
(122, 'Bertt', 9, 'xiaomi.com', '2023-05-13 13:27:26'),
(123, 'Rasul', 16, 'Arief4321', '2023-05-13 13:28:39'),
(124, 'Fanxz', 19, 'farhanxz', '2023-05-13 13:30:07'),
(125, 'Habibi', 37, 'abi4321', '2023-05-13 13:32:22'),
(126, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 13:32:58'),
(127, 'Jexxy', 6, 'yondaime', '2023-05-13 13:33:33'),
(128, 'Lennz', 3, 'Gioo1607', '2023-05-13 13:37:51'),
(129, 'Vincent13', 1, 'vincent9090', '2023-05-13 13:38:10'),
(130, 'Demon', 52, 'rosirosi88', '2023-05-13 13:42:04'),
(131, 'varzyrel', 7, 'varzyvarel', '2023-05-13 13:45:15'),
(132, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 13:48:58'),
(133, 'wahyu', 5, '1212ABCB', '2023-05-13 13:49:45'),
(134, 'Rasul', 16, 'Arief4321', '2023-05-13 13:56:08'),
(135, 'Ucups', 44, '080524', '2023-05-13 13:56:35'),
(136, 'Habibi', 37, 'abi4321', '2023-05-13 13:56:49'),
(137, 'varzyrel', 7, 'varzyvarel', '2023-05-13 13:57:57'),
(138, 'pardo', 57, 'pandi12', '2023-05-13 13:58:54'),
(139, 'Xpire', 64, 'wkwkwk', '2023-05-13 13:59:39'),
(140, 'Fanxz', 19, 'farhanxz', '2023-05-13 13:59:46'),
(141, 'Vincent13', 1, 'vincent9090', '2023-05-13 14:00:23'),
(142, 'Morgan', 53, 'AndrePku2009', '2023-05-13 14:01:24'),
(143, 'Xpire', 64, 'wkwkwk', '2023-05-13 14:02:02'),
(144, 'Rasul', 16, 'Arief4321', '2023-05-13 14:02:07'),
(145, 'Ucups', 44, '080524', '2023-05-13 14:02:15'),
(146, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 14:02:18'),
(147, 'pardo', 57, 'pandi12', '2023-05-13 14:02:29'),
(148, 'Cannavaro', 48, 'baim1234', '2023-05-13 14:02:40'),
(149, 'Maulle', 36, 'Arief4321', '2023-05-13 14:02:45'),
(150, 'Habibi', 37, 'abi4321', '2023-05-13 14:03:07'),
(151, 'Fanxz', 19, 'farhanxz', '2023-05-13 14:03:39'),
(152, 'Jexxy', 6, 'yondaime', '2023-05-13 14:03:51'),
(153, 'Robert', 21, '4954123786wahyu', '2023-05-13 14:04:23'),
(154, 'Bertt', 9, 'xiaomi.com', '2023-05-13 14:04:27'),
(155, 'SHOKO', 25, 'wahdi789', '2023-05-13 14:04:30'),
(156, 'Morgan', 53, 'AndrePku2009', '2023-05-13 14:05:15'),
(157, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 14:05:27'),
(158, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 14:06:02'),
(159, 'varzyrel', 7, 'varzyvarel', '2023-05-13 14:06:39'),
(160, 'wahyu', 5, '1212ABCB', '2023-05-13 14:07:38'),
(161, 'notyop', 34, '098890', '2023-05-13 14:07:46'),
(162, 'Lennz', 3, 'Gioo1607', '2023-05-13 14:10:34'),
(163, 'Cannavaro', 48, 'baim1234', '2023-05-13 14:15:46'),
(164, 'Vincent13', 1, 'vincent9090', '2023-05-13 14:15:58'),
(165, 'Jonkt', 15, 'franco', '2023-05-13 14:16:11'),
(166, 'wayu1', 8, 'oktawahyu123', '2023-05-13 14:19:02'),
(167, 'Rasul', 16, 'Arief4321', '2023-05-13 14:20:46'),
(168, 'wayu1', 8, 'oktawahyu123', '2023-05-13 14:23:16'),
(169, 'varzyrel', 7, 'varzyvarel', '2023-05-13 14:25:04'),
(170, 'ZynNoons', 67, 'FARELCOGAN', '2023-05-13 14:25:27'),
(171, 'Bianca', 68, 'ijal2804', '2023-05-13 14:25:51'),
(172, 'Ucups', 44, '080524', '2023-05-13 14:26:55'),
(173, 'Rasul', 16, 'Arief4321', '2023-05-13 14:28:17'),
(174, 'Drayen', 32, 'apacobazz', '2023-05-13 14:30:21'),
(175, 'Drayen', 32, 'apacobazz', '2023-05-13 14:32:25'),
(176, 'Zheans', 24, 'rafi1602', '2023-05-13 14:33:36'),
(177, 'Drayen', 32, 'apacobazz', '2023-05-13 14:35:35'),
(178, 'Habibi', 37, 'abi4321', '2023-05-13 14:39:01'),
(179, 'wahyu', 5, '1212ABCB', '2023-05-13 14:39:08'),
(180, 'Bianca', 68, 'ijal2804', '2023-05-13 14:44:09'),
(181, 'SHOKO', 25, 'wahdi789', '2023-05-13 14:47:30'),
(182, 'Robert', 21, '4954123786wahyu', '2023-05-13 15:00:04'),
(183, 'SHOKO', 25, 'wahdi789', '2023-05-13 15:03:28'),
(184, 'AlbernDx', 65, 'Albern.', '2023-05-13 15:04:21'),
(185, 'varzyrel', 7, 'varzyvarel', '2023-05-13 15:15:30'),
(186, 'wayu1', 8, 'oktawahyu123', '2023-05-13 15:20:44'),
(187, 'wayu1', 8, 'oktawahyu123', '2023-05-13 15:22:57'),
(188, 'Morgan', 53, 'AndrePku2009', '2023-05-13 15:30:18'),
(189, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 15:30:21'),
(190, 'wahyu', 5, '1212ABCB', '2023-05-13 15:32:00'),
(191, 'extzyy', 69, 'PERSIB1933', '2023-05-13 15:33:36'),
(192, 'Fanxz', 19, 'farhanxz', '2023-05-13 15:37:58'),
(193, 'Clementine', 47, 'DiyoOkta2009', '2023-05-13 15:39:41'),
(194, 'Bertt', 9, 'xiaomi.com', '2023-05-13 15:39:52'),
(195, 'Robert', 21, '4954123786wahyu', '2023-05-13 15:40:54'),
(196, 'Ipank', 20, 'dianasulistiani19', '2023-05-13 15:49:03'),
(197, 'varzyrel', 7, 'varzyvarel', '2023-05-13 15:49:40'),
(198, 'Bianca', 68, 'ijal2804', '2023-05-13 15:53:09'),
(199, 'varzyrel', 7, 'varzyvarel', '2023-05-13 15:58:19'),
(200, 'varzyrel', 7, 'varzyvarel', '2023-05-13 16:02:16'),
(201, 'Bianca', 68, 'ijal2804', '2023-05-13 16:03:01'),
(202, 'Robert', 21, '4954123786wahyu', '2023-05-13 16:05:38'),
(203, 'Robert', 21, '4954123786wahyu', '2023-05-13 16:06:59'),
(204, 'Robert', 21, '4954123786wahyu', '2023-05-13 16:07:45'),
(205, 'Buble', 11, 'bocahepep', '2023-05-13 16:11:24'),
(206, 'pardo', 57, 'pandi12', '2023-05-13 16:11:40'),
(207, 'Bianca', 68, 'ijal2804', '2023-05-13 16:13:20'),
(208, 'sander', 70, 'tinotinogeming', '2023-05-13 16:17:44'),
(209, 'Ucups', 44, '080524', '2023-05-13 16:38:12'),
(210, 'Vincent13', 1, 'vincent9090', '2023-05-13 16:40:52'),
(211, 'varzyrel', 7, 'varzyvarel', '2023-05-13 16:43:21'),
(212, 'Fanxz', 19, 'farhanxz', '2023-05-13 16:49:13'),
(213, 'Vincent13', 1, 'bagas1', '2025-03-19 19:30:25'),
(214, 'Vincent13', 1, 'bagas1', '2025-03-19 19:37:06'),
(215, 'Vincent13', 1, 'bagas1', '2025-03-19 19:54:47'),
(216, 'pectoree', 1, 'akunkecil', '2026-12-05 11:50:55'),
(217, 'pectoree', 1, 'akunkecil', '2026-12-05 13:32:42'),
(218, 'pectoree', 1, 'akunkecil', '2026-12-05 13:39:02'),
(219, 'pectoree', 1, 'akunkecil', '2026-12-05 14:07:07'),
(220, 'pectoree', 1, 'akunkecil', '2026-12-05 14:19:27'),
(221, 'pectoree', 1, 'akunkecil', '2026-12-05 14:35:13'),
(222, 'pectoree', 1, 'akunkecil', '2026-12-05 17:26:36'),
(223, 'pectoree', 1, 'akunkecil', '2026-12-05 18:54:38'),
(224, 'pectoree', 1, 'akunkecil', '2026-12-05 18:59:12'),
(225, 'pectoree', 1, 'akunkecil', '2026-12-05 19:12:57'),
(226, 'pectoree', 1, 'akunkecil', '2026-12-05 21:19:45'),
(227, 'pectoree', 1, 'akunkecil', '2026-12-05 21:29:19'),
(228, 'pectoree', 1, 'akunkecil', '2026-12-06 08:17:58'),
(229, 'pectoree', 1, 'akunkecil', '2026-12-06 08:57:40'),
(230, 'pectoree', 1, 'akunkecil', '2026-12-06 09:03:01'),
(231, 'pectoree', 1, 'akunkecil', '2026-12-06 09:08:30'),
(232, 'pectoree', 1, 'akunkecil', '2026-12-06 09:29:04'),
(233, 'pectoree', 1, 'akunkecil', '2026-12-06 18:21:23'),
(234, 'pectoree', 1, 'akunkecil', '2026-12-06 18:33:12'),
(235, 'pectoree', 1, 'akunkecil', '2026-12-06 19:43:57'),
(236, 'pectoree', 1, 'akunkecil', '2026-12-06 20:12:12'),
(237, 'pectoree', 1, 'akunkecil', '2026-12-06 21:13:54'),
(238, 'pectoree', 1, 'akunkecil', '2026-12-06 21:24:56'),
(239, 'pectoree', 1, 'akunkecil', '2026-12-06 21:42:34'),
(240, 'pectoree', 1, 'akunkecil', '2026-12-06 21:55:44'),
(241, 'pectoree', 1, 'akunkecil', '2026-12-06 22:11:40'),
(242, 'pectoree', 1, 'akunkecil', '2026-12-06 23:21:39'),
(243, 'pectoree', 1, 'akunkecil', '2026-12-07 00:20:13'),
(244, 'pectoree', 1, 'akunkecil', '2026-12-07 00:28:24'),
(245, 'pectoree', 1, 'akunkecil', '2026-12-07 09:05:31'),
(246, 'pectoree', 1, 'akunkecil', '2026-12-07 09:45:20'),
(247, 'pectoree', 1, 'akunkecil', '2026-12-07 09:48:37'),
(248, 'pectoree', 1, 'akunkecil', '2026-12-07 10:42:12'),
(249, 'pectoree', 1, 'akunkecil', '2026-12-07 13:03:19'),
(250, 'pectoree', 1, 'akunkecil', '2026-12-07 13:49:42'),
(251, 'pectoree', 1, 'akunkecil', '2026-12-07 13:54:31'),
(252, 'pectoree', 1, 'akunkecil', '2026-12-07 14:14:39'),
(253, 'pectoree', 1, 'akunkecil', '2026-12-07 14:26:20'),
(254, 'pectoree', 1, 'akunkecil', '2026-12-07 14:45:10'),
(255, 'pectoree', 1, 'akunkecil', '2026-12-07 15:35:56'),
(256, 'pectoree', 1, 'akunkecil', '2026-12-07 15:41:54'),
(257, 'pectoree', 1, 'akunkecil', '2026-12-07 17:46:45'),
(258, 'pectoree', 1, 'akunkecil', '2026-12-07 17:51:26'),
(259, 'pectoree', 1, 'akunkecil', '2026-12-07 18:01:16'),
(260, 'pectoree', 1, 'akunkecil', '2026-12-07 18:09:21'),
(261, 'pectoree', 1, 'akunkecil', '2026-12-07 18:15:28'),
(262, 'pectoree', 1, 'akunkecil', '2026-12-08 15:57:38'),
(263, 'pectoree', 1, 'akunkecil', '2026-12-08 21:59:11'),
(264, 'pectoree', 1, 'akunkecil', '2026-12-08 22:08:30'),
(265, 'pectoree', 1, 'akunkecil', '2026-12-08 22:15:12'),
(266, 'pectoree', 1, 'akunkecil', '2026-12-10 20:17:38'),
(267, 'pectoree', 1, 'akunkecil', '2026-12-10 20:50:07'),
(268, 'pectoree', 1, 'akunkecil', '2026-12-10 20:58:07'),
(269, 'pectoree', 1, 'akunkecil', '2026-12-10 21:12:40'),
(270, 'pectoree', 1, 'akunkecil', '2026-12-10 22:23:23'),
(271, 'pectoree', 1, 'akunkecil', '2026-12-10 22:37:19'),
(272, 'pectoree', 1, 'akunkecil', '2026-12-10 22:49:10'),
(273, 'pectoree', 1, 'akunkecil', '2026-12-10 22:51:40'),
(274, 'pectoree', 1, 'akunkecil', '2026-12-11 16:24:41'),
(275, 'pectoree', 1, 'akunkecil', '2026-12-11 16:25:27'),
(276, 'pectoree', 1, 'akunkecil', '2026-12-11 16:29:40');

-- --------------------------------------------------------

--
-- Struktur dari tabel `logpay`
--

CREATE TABLE `logpay` (
  `player` varchar(40) NOT NULL DEFAULT 'None',
  `playerid` int(11) NOT NULL DEFAULT 0,
  `toplayer` varchar(40) NOT NULL DEFAULT 'None',
  `toplayerid` int(11) NOT NULL DEFAULT 0,
  `ammount` int(11) NOT NULL DEFAULT 0,
  `time` bigint(15) NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `logpay`
--

INSERT INTO `logpay` (`player`, `playerid`, `toplayer`, `toplayerid`, `ammount`, `time`) VALUES
('Derby_Sutejo', 1, 'Kane_Vasquez', 28, 5000, 1683967880),
('Derby_Sutejo', 1, 'Ido_Prasetyo', 5, 10000, 1683969387),
('Derby_Sutejo', 1, 'Fanxz_Oconner', 15, 10000, 1683969605),
('Derby_Sutejo', 1, 'Dilles_Carmello', 2, 146000, 1683970323),
('Derby_Sutejo', 1, 'Robert_Dreschler', 19, 20000, 1683971318),
('Francesco_Bidognetti', 17, 'Luciano_Francesco', 12, 20000, 1683972077),
('Robert_Dreschler', 19, 'Francesco_Bidognetti', 17, 650, 1683985859),
('Robert_Dreschler', 19, 'Francesco_Bidognetti', 17, 750, 1683985921),
('Robert_Dreschler', 19, 'Francesco_Bidognetti', 17, 4500, 1683986031),
('Robert_Dreschler', 19, 'Francesco_Bidognetti', 17, 2600, 1683987483),
('Lennz_Tsuu', 1, 'Francesco_Bidognetti', 17, 10000, 1683990958),
('Lennz_Tsuu', 1, 'Robert_Dreschler', 19, 20000, 1683990972),
('Lennz_Tsuu', 1, 'Arthur_Levozsky', 45, 10000, 1683990988),
('Lennz_Tsuu', 1, 'Drayen_Charleson', 55, 5000, 1683991117),
('Lennz_Tsuu', 1, 'Greyson_Salvador', 36, 5000, 1683991137),
('Lennz_Tsuu', 1, 'Ido_Prasetyo', 5, 5000, 1683991148),
('Lennz_Tsuu', 1, 'Jimmy_Cannavaro', 50, 5000, 1683991164),
('Lennz_Tsuu', 1, 'Keijer_Occonner', 54, 5000, 1683991175),
('Lennz_Tsuu', 1, 'Fanxz_Oconner', 15, 5000, 1683991186),
('Lennz_Tsuu', 1, 'Gerardo_Gerald', 51, 5000, 1683991196),
('Lennz_Tsuu', 1, 'Morgan_Lozky', 41, 5000, 1683991227),
('Lennz_Tsuu', 1, 'Jeff_Robinson', 3, 5000, 1683991238),
('Lennz_Tsuu', 1, 'Jeffrey_Wesley', 40, 5000, 1683991912);

-- --------------------------------------------------------

--
-- Struktur dari tabel `logstaff`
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
-- Dumping data untuk tabel `logstaff`
--

INSERT INTO `logstaff` (`command`, `admin`, `adminid`, `player`, `playerid`, `str`, `time`) VALUES
('SETLEADER', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '1', 1683963093),
('SETADMINLEVEL', 'Derby_Sutejo(Lennz)', 1, 'Jeff_Robinson', 3, '2', 1683963166),
('SETADMINLEVEL', 'Derby_Sutejo(Lennz)', 1, 'Jeff_Robinson', 3, '3', 1683963203),
('SETFACTION', 'Derby_Sutejo(Lennz)', 1, 'Rey_Bryant', 10, '3(6 rank)', 1683963364),
('SETADMINLEVEL', 'Derby_Sutejo(Lennz)', 1, 'Luciano_Francesco', 12, '6', 1683963381),
('GIVEMONEY', 'Luciano_Francesco(BabangBro)', 12, 'Luciano_Francesco', 12, '5000', 1683963686),
('SETLEADER', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '2', 1683967190),
('SETLEADER', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '3', 1683967280),
('GIVEMONEY', 'Luciano_Francesco(BabangBro)', 12, 'Steven_Charlie', 29, '4000', 1683967423),
('GIVEMONEY', 'Luciano_Francesco(BabangBro)', 12, 'Steven_Charlie', 29, '5000', 1683967530),
('SETMONEY', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '5000', 1683967665),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Atlas_Blaze', 30, '3500', 1683968308),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Fanxz_Oconner', 15, '42500', 1683969226),
('SETMONEY', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '500000', 1683969376),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Francesco_Bidognetti', 17, '267000', 1683969565),
('SETVIP', 'Derby_Sutejo(Lennz)', 1, 'Dilles_Carmello', 2, '1(7 days)', 1683969887),
('SETMONEY', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '0', 1683972495),
('SETFACTION', 'Derby_Sutejo(Lennz)', 1, 'Derby_Sutejo', 1, '0(1 rank)', 1683973254),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Greyson_Salvador', 36, '35000', 1683973436),
('SETVIP', 'Jaze_Redro(Lennz)', 1, 'Jaze_Redro', 1, '3(0 days)', 1683976657),
('SETFACTION', 'Edgardo_Vicentte(Vincent13)', 38, 'Edgardo_Vicentte', 38, '3(6 rank)', 1683980701),
('SETFACTION', 'Edgardo_Vicentte(Vincent13)', 38, 'Edgardo_Vicentte', 38, '3(6 rank)', 1683980712),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Luciano_Francesco', 12, '1230', 1683985650),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Jimmy_Cannavaro', 50, '2500', 1683986800),
('SETLEADER', 'Edgardo_Vicentte(Vincent13)', 38, 'Edgardo_Vicentte', 38, '1', 1683988175),
('SETADMINLEVEL', 'Luciano_Francesco(Rasul)', 12, 'Jhon_Cuirass', 11, '2', 1683988367),
('GIVEMONEY', 'Luciano_Francesco(Rasul)', 12, 'Drayen_Charleson', 55, '800', 1683988741),
('SETMONEY', 'Lennz_Tsuu(Lennz)', 1, 'Bianca_Yue', 52, '10000', 1683990360),
('SETMONEY', 'Lennz_Tsuu(Lennz)', 1, 'Lennz_Tsuu', 1, '100000', 1683990951),
('SETLEADER', 'Edgardo_Vicentte(Vincent13)', 38, 'Edgardo_Vicentte', 38, '3', 1742387630),
('SETVIP', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '3(0 days)', 1796520760),
('SETMONEY', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1000000', 1796520848),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1(5 rank)', 1796636985),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1(6 rank)', 1796636988),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '5(6 rank)', 1796637818),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1(6 rank)', 1796637909),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '0(1 rank)', 1796716950),
('SETFACTION', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1(6 rank)', 1796738412),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1', 1796739198),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '6', 1796739399),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1', 1796908478),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '6', 1796908593),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1', 1796914202),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '1', 1796977642),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '2', 1796977722),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '2', 1796977754),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '3', 1796977820),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '4', 1796977958),
('SETLEADER', 'Thomass_Buscetta(pectoree)', 1, 'Thomass_Buscetta', 1, '2', 1796978047);

-- --------------------------------------------------------

--
-- Struktur dari tabel `mappingingame`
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
-- Dumping data untuk tabel `mappingingame`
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
-- Struktur dari tabel `matext`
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
-- Dumping data untuk tabel `matext`
--

INSERT INTO `matext` (`id`, `text`, `size`, `color`, `bold`, `x`, `y`, `z`, `rx`, `ry`, `rz`, `interior`, `world`) VALUES
(12, 'APARTEMENT', 80, 2, 1, 338.382, -1521.4, 32.6394, 0, -30.6, -35.6048, 0, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `npcfamily`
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
-- Struktur dari tabel `payphone`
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
-- Struktur dari tabel `pedagang`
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
-- Dumping data untuk tabel `pedagang`
--

INSERT INTO `pedagang` (`id`, `type`, `posx`, `posy`, `posz`, `interior`, `gandum`, `daging`, `susuolah`, `burger`, `roti`, `steak`, `milk`) VALUES
(0, 1, 325.33, -1830.93, 4.45803, 0, 0, 0, 0, 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `phonebook`
--

CREATE TABLE `phonebook` (
  `id` bigint(20) NOT NULL,
  `owner` int(11) DEFAULT 0,
  `cname` varchar(46) DEFAULT '',
  `cnumber` int(11) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `phonebook`
--

INSERT INTO `phonebook` (`id`, `owner`, `cname`, `cnumber`) VALUES
(1, 15, 'ido', 4636),
(2, 45, 'Vhanz Thimoty', 2786);

-- --------------------------------------------------------

--
-- Struktur dari tabel `plants`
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
-- Struktur dari tabel `players`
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
  `phone` mediumint(11) UNSIGNED NOT NULL DEFAULT 0,
  `phonecredit` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `phonebook` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `gpsins` int(11) NOT NULL DEFAULT 0,
  `twtins` int(11) NOT NULL DEFAULT 0,
  `aonains` int(11) NOT NULL DEFAULT 0,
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
  `sick` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `hospital` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `injured` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `duty` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `dutytime` int(11) UNSIGNED NOT NULL DEFAULT 0,
  `faction` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `factionrank` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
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
  `stress` float NOT NULL DEFAULT 0,
  `stress_critical` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `players`
--

INSERT INTO `players` (`reg_id`, `username`, `ucp_name`, `adminname`, `twittername`, `ip`, `password`, `salt`, `email`, `admin`, `helper`, `level`, `levelup`, `vip`, `vip_time`, `gold`, `reg_date`, `last_login`, `money`, `bmoney`, `brek`, `phone`, `phonecredit`, `phonebook`, `gpsins`, `twtins`, `aonains`, `wt`, `hours`, `minutes`, `seconds`, `paycheck`, `skin`, `facskin`, `gender`, `age`, `indoor`, `inbiz`, `inhouse`, `posx`, `posy`, `posz`, `posa`, `interior`, `world`, `health`, `armour`, `hunger`, `energy`, `sick`, `hospital`, `injured`, `duty`, `dutytime`, `faction`, `factionrank`, `factionlead`, `family`, `familyrank`, `workshop`, `workshoprank`, `jail`, `jail_time`, `rehab`, `rehab_time`, `robbing`, `robbing_time`, `arrest`, `arrest_time`, `warn`, `job`, `job2`, `jobtime`, `sidejobtime`, `exitjob`, `taxitime`, `medicine`, `medkit`, `mask`, `helmet`, `fightingstyle`, `snack`, `sprunk`, `gas`, `bandage`, `gps`, `material`, `component`, `food`, `seed`, `potato`, `wheat`, `orange`, `price1`, `price2`, `price3`, `price4`, `marijuana`, `ephedrine`, `cocaine`, `meth`, `muriatic`, `plant`, `plant_time`, `fishtool`, `fish`, `worm`, `idcard`, `idcard_time`, `drivelic`, `drivelic_time`, `trucklic`, `trucklic_time`, `lumberlic`, `lumberlic_time`, `weaponlic`, `weaponlic_time`, `hbemode`, `togpm`, `toglog`, `togads`, `togwt`, `daging`, `gandum`, `susu`, `susuolah`, `staterpack`, `Gun1`, `Gun2`, `Gun3`, `Gun4`, `Gun5`, `Gun6`, `Gun7`, `Gun8`, `Gun9`, `Gun10`, `Gun11`, `Gun12`, `Gun13`, `Ammo1`, `Ammo2`, `Ammo3`, `Ammo4`, `Ammo5`, `Ammo6`, `Ammo7`, `Ammo8`, `Ammo9`, `Ammo10`, `Ammo11`, `Ammo12`, `Ammo13`, `togreport`, `togask`, `togadminchat`, `togspeedcam`, `stress`, `stress_critical`) VALUES
(1, 'Thomass_Buscetta', 'pectoree', 'pectoree', 'None', '140.213.42.18', '', '', 'None', 6, 0, 10, 3, 3, 0, 0, '2026-12-05 11:35:43', '2026-12-11 16:38:28', 999995, 500, 940920, 2168, 12, 1, 1, 0, 0, 0, 3, 39, 51, 13191, 137, 276, 1, '22/04/1999', 3, -1, -1, 908.624, 252.127, 1290.29, 288.866, 0, 0, 100, 0, 78, 72, 0, 0, 0, 1, 0, 2, 6, 2, -1, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 1, 1797748255, 1, 1797748798, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 56.5273, 0);

-- --------------------------------------------------------

--
-- Struktur dari tabel `privatefarm`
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

-- --------------------------------------------------------

--
-- Struktur dari tabel `rental`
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
-- Dumping data untuk tabel `rental`
--

INSERT INTO `rental` (`id`, `type`, `price`, `extposx`, `extposy`, `extposz`, `extposa`, `vehposx`, `vehposy`, `vehposz`, `vehposa`) VALUES
(0, 1, 30, 1762.17, -1862.84, 13.5745, 21.9981, 1758.44, -1862.65, 13.576, 2.24123);

-- --------------------------------------------------------

--
-- Struktur dari tabel `salary`
--

CREATE TABLE `salary` (
  `id` bigint(20) NOT NULL,
  `owner` int(11) DEFAULT 0,
  `info` varchar(46) DEFAULT '',
  `money` int(11) NOT NULL DEFAULT 0,
  `date` varchar(36) DEFAULT ''
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `salary`
--

INSERT INTO `salary` (`id`, `owner`, `info`, `money`, `date`) VALUES
(1, 1, 'Duty(SAPD)', 270, '2026-12-10 23:52:40'),
(2, 1, 'Duty(SAPD)', 270, '2026-12-11 00:52:40'),
(3, 1, 'Duty(SAPD)', 270, '2026-12-11 01:52:40'),
(4, 1, 'Duty(SAPD)', 270, '2026-12-11 02:52:40'),
(5, 1, 'Duty(SAPD)', 270, '2026-12-11 03:52:40'),
(6, 1, 'Duty(SAPD)', 270, '2026-12-11 04:52:40'),
(7, 1, 'Duty(SAPD)', 270, '2026-12-11 05:52:40'),
(8, 1, 'Duty(SAPD)', 270, '2026-12-11 06:52:40'),
(9, 1, 'Duty(SAPD)', 270, '2026-12-11 07:52:40'),
(10, 1, 'Duty(SAPD)', 270, '2026-12-11 08:52:40'),
(11, 1, 'Duty(SAPD)', 270, '2026-12-11 09:52:40'),
(12, 1, 'Duty(SAPD)', 270, '2026-12-11 10:52:40'),
(13, 1, 'Duty(SAPD)', 270, '2026-12-11 11:52:40'),
(14, 1, 'Duty(SAPD)', 270, '2026-12-11 12:52:40'),
(15, 1, 'Duty(SAPD)', 270, '2026-12-11 13:52:40'),
(16, 1, 'Duty(SAPD)', 270, '2026-12-11 14:52:40'),
(17, 1, 'Duty(SAPD)', 270, '2026-12-11 15:52:40');

-- --------------------------------------------------------

--
-- Struktur dari tabel `server`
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
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `server`
--

INSERT INTO `server` (`id`, `servermoney`, `material`, `materialprice`, `lumberprice`, `component`, `componentprice`, `metalprice`, `coalprice`, `product`, `productprice`, `apotek`, `medicineprice`, `medkitprice`, `food`, `foodprice`, `seedprice`, `potatoprice`, `gandum`, `gandumprice`, `wheatprice`, `orangeprice`, `marijuana`, `marijuanaprice`, `ephedrine`, `ephedrineprice`, `cocaine`, `cocaineprice`, `fishprice`, `gstationprice`, `firstspawnprice`, `daging`, `dagingprice`, `susu`, `susuprice`, `milkprice`) VALUES
(0, 1778219, 670, 15, 250, 1670, 25, 20, 15, 62, 40, 500, 100, 250, 11974, 7, 10, 10, 435, 10, 9, 10, 200, 500, 447, 170, 0, 200, 25, 50, 1000, 497, 10, 320, 10, 7);

-- --------------------------------------------------------

--
-- Struktur dari tabel `sigenal`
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
-- Dumping data untuk tabel `sigenal`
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
(8, 1, 894.316, 236.728, 1288.98, 0, 0, 0, 0, 0),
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
-- Struktur dari tabel `speedcam`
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
-- Dumping data untuk tabel `speedcam`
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
-- Struktur dari tabel `toys`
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
-- Struktur dari tabel `toysveh`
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
-- Struktur dari tabel `trashmaster`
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
-- Dumping data untuk tabel `trashmaster`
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
-- Struktur dari tabel `trees`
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
-- Dumping data untuk tabel `trees`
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
-- Struktur dari tabel `ucp`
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
-- Dumping data untuk tabel `ucp`
--

INSERT INTO `ucp` (`reg_id`, `ucp_name`, `ip`, `password`, `salt`, `register`, `pin_code`, `discordid`, `reg_date`, `last_login`) VALUES
(1, 'pectoree', '103.83.0.62', '6ACB41747F20A5C438A45C006BF747CE8D93E97AD440989C9CC3483CFC5F7DC0', 'w,e17;3oH)t$MdpN', 1, 29887, '1525888770040398006', '2026-12-05 11:35:20', '');

-- --------------------------------------------------------

--
-- Struktur dari tabel `vehicle`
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
  `rental` bigint(16) NOT NULL DEFAULT 0
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data untuk tabel `vehicle`
--

INSERT INTO `vehicle` (`id`, `owner`, `model`, `name`, `color1`, `color2`, `paintjob`, `neon`, `locked`, `insu`, `claim`, `claim_time`, `plate`, `plate_time`, `ticket`, `parkid`, `price`, `health`, `fuel`, `x`, `y`, `z`, `a`, `int`, `vw`, `damage0`, `damage1`, `damage2`, `damage3`, `mod0`, `mod1`, `mod2`, `mod3`, `mod4`, `mod5`, `mod6`, `mod7`, `mod8`, `mod9`, `mod10`, `mod11`, `mod12`, `mod13`, `mod14`, `mod15`, `mod16`, `lumber`, `product`, `Weapon1`, `Ammo1`, `Weapon2`, `Ammo2`, `Weapon3`, `Ammo3`, `Weapon4`, `Ammo4`, `Weapon5`, `Ammo5`, `component`, `material`, `seed`, `marijuana`, `money`, `gasoil`, `rental`) VALUES
(2, 2, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1949.91, 100, 1325.2, -934.77, 36.5386, 0.021553, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684028692),
(3, 4, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10, 1925.15, 100, 1338.98, -626.285, 109.002, 283.874, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684028950),
(4, 5, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1870, 100, -60.7285, -1129.35, 0.657535, 237.447, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684029272),
(5, 6, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1952.27, 100, -53.9997, -1130.91, 1.07933, 272.922, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684029526),
(6, 7, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1901.83, -1932.97, 12.9951, 90.209, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684030003),
(7, 8, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1184.74, -1320.07, 13.1801, 132.234, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684030622),
(8, 9, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1000, 100, 1545.69, -1679.95, 13.1502, 124.822, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031208),
(9, 10, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1937.19, 100, -83.3616, -1131.21, 1.28797, 204.351, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031233),
(10, 11, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1962, 100, -803.615, -120.555, 63.4706, 33.6794, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031461),
(11, 12, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, -76.3191, -1131.92, 1.30432, 269.139, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684031492),
(12, 13, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1995.32, 100, 1711.2, -1054.87, 24.1778, 76.4855, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684032905),
(13, 15, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1987.24, 100, 2090.47, -1786.79, 13.1636, 178.848, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684035934),
(14, 16, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1992.4, 100, 1272.37, -1312.73, 13.1053, 341.169, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684035941),
(38, 32, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1693.72, -1533.94, 13.1478, 18.7649, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058413),
(16, 19, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, -80.59, -1112.89, 1.21087, 232.564, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047275),
(17, 20, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1455.85, -1020.62, 23.8879, 358.486, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047432),
(18, 21, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1999.32, 100, 2301.92, -2339.76, 13.1571, 36.1384, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684047452),
(19, 22, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1981.1, 100, 2090, -1814.49, 13.0008, 182.893, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684048721),
(20, 3, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1700.96, -1499.26, 13.0898, 234.392, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684048961),
(21, 14, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10, 1863.48, 100, 1124.7, -1378.22, 13.9703, 353.722, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684049062),
(22, 23, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1985.76, 100, 829.079, -1386.91, 13.2167, 39.949, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684049780),
(23, 24, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1286.08, -1309.17, 13.1586, 173.109, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684050466),
(24, 25, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 900.449, -1411.97, 12.95, 245.05, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684050977),
(25, 26, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 2302.09, -2122.41, 13.6211, 81.409, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684051172),
(26, 27, 509, 'Bike', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1961.85, 100, 2095.79, -1806.43, 13.2595, 313.212, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684051874),
(27, 28, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 22347.5, 100, -77.6881, -1134.67, 0.689819, 251.051, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684053210),
(28, 29, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1993, 100, -54.8034, -1140.12, 0.684023, 20.0964, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684053720),
(29, 29, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 2, 1, 1683996112, 'None', 0, 0, -1, 100, 1644.34, 1000, 1462.08, -834.383, 60.1793, 356.33, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(30, 28, 581, 'BF-400', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 5000, 22311, 99, 1279.51, -1299.17, 13.0396, 180.676, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(31, 30, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1717.22, -1544.77, 13.2205, 293.207, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684054386),
(32, 29, 468, 'Sanchez', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 6800, 658, 981, 636.559, 833.88, -43.1913, 259.403, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(33, 15, 579, 'Huntley', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 6, 28000, 1880.27, 83, -684.177, 966.232, 12.2602, 274.864, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(39, 17, 560, 'Sultan', 2, 3, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 78000, 1000, 80, 262.23, -1221.79, 74.8671, 213.439, 0, 0, 0, 0, 0, 0, 1139, 1010, 1169, 1140, 1029, 0, 0, 0, 1033, 1031, 1030, 0, 0, 0, 0, 1080, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(36, 2, 403, 'Linerunner', 147, 201, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 9000, 1931.86, 86, 261.02, -1370.14, 53.8229, 133.831, 0, 0, 3145731, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(40, 12, 403, 'Linerunner', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 9000, 2454.18, 67, 288.799, -1159.79, 82.0201, 49.816, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(41, 33, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1743.01, -1860.7, 13.2265, 357.153, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058632),
(42, 31, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1981.72, 100, 1475.89, -1740.75, 13.1513, 234.717, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684058843),
(43, 35, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 821.102, -1344.13, 13.1317, 178.568, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059338),
(44, 36, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1991.07, 100, 2162.33, -1971.77, 13.4646, 316.996, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059350),
(45, 37, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 1269.79, -1327.7, 13.1083, 221.046, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059563),
(46, 37, 543, 'Sadler', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 7500, 2000, 96, -529.694, -2217.25, 41.5867, 36.848, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684059870),
(48, 39, 509, 'Bike', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 822.796, -1347.27, 12.9561, 111.824, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684060439),
(49, 38, 515, 'Roadtrain', 1, 4, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 19000, 1915.82, 41, 1180.52, -1338.55, 15.2829, 122.774, 0, 0, 3145762, 131074, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(50, 1, 481, 'BMX', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 80, 2000, 100, 1361.34, -1437.95, 19.2398, 167.904, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(51, 1, 462, 'Faggio', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 3000, 1792.08, 55, 1121.44, -1410.13, 15.3664, 324.256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(52, 41, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1882.56, 74, -775.782, -29.2794, 47.7677, 245.323, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071035),
(53, 42, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1965.42, 86, 1272.36, -1315.27, 13.1862, 77.9766, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071162),
(54, 40, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1954.77, 56, 1465.91, -1743.07, 13.1359, 265.606, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071215),
(55, 44, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1852.7, 84, -69.3186, -1109.56, 0.875446, 315.605, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684071805),
(56, 19, 507, 'Elegant', 126, 126, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 18000, 1831.95, 92, -826.245, -26.4156, 44.6675, 358.372, 0, 0, 0, 0, 0, 0, 0, 1010, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1080, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(57, 45, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1903, 56, 1108.79, -1382.62, 13.4745, 92.1185, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072000),
(58, 46, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 98, 1831.67, -1868.02, 13.0815, 88.8332, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072296),
(59, 47, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 824.692, -1357.73, -0.407813, 107.37, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072579),
(60, 48, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1970.66, 97, 1481.05, -1771.31, 18.4889, 215.251, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072813),
(75, 56, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 98, 1535.52, -1664.4, 13.0739, 258.711, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684075842),
(61, 49, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1989.86, 93, -772.697, -87.9755, 65.5399, 272.92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684072964),
(62, 50, 462, 'Faggio', 1, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 0, 1983.29, 92, 1285.74, -1324.35, 13.2507, 1.95606, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073069),
(63, 12, 521, 'FCR-900', 0, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 10500, 2000, 95, 2760.02, -2400.49, 13.454, 273.28, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(64, 3, 550, 'Sunrise', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, -1, 974.896, 996, 557.946, -1235.33, 17.0578, 89.156, 0, 0, 1048577, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(65, 50, 510, 'Mountain Bike', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 100, 1982.94, 100, 1215.52, -1298.91, 16.3659, 276.305, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(66, 5, 560, 'Sultan', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 6, 25000, 1658.63, 96, -683.487, 966.015, 11.9379, 272.256, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(67, 15, 560, 'Sultan', 0, 0, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 25000, 1587.94, 85, 1100.37, -1380.15, 13.5877, 155.414, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(68, 51, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 0, 1983.26, 32, 1180.2, -1337.33, 13.4326, 144.016, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073642),
(69, 52, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1917.46, 56, 1130.27, -1748.02, 13.2829, 354.198, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684073964),
(70, 17, 415, 'Cheetah', 1, 3, -1, 0, 1, 3, 0, 0, 'None', 0, 0, -1, 50000, 1000, 914, 251.873, -1228.25, 74.6919, 218.479, 0, 0, 0, 0, 0, 0, 1003, 1010, 0, 0, 1018, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(71, 53, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 822.57, -1348.24, 13.2179, 88.385, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074246),
(72, 54, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, 1, 0, 928.913, 90, 1179.62, -1338.51, 13.5201, 119.593, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074289),
(73, 36, 543, 'Sadler', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 7500, 1864.39, 62, -653.489, -2533.43, 52.0766, 199.681, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(74, 55, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1990.43, 72, -748.768, -95.1229, 66.059, 118.445, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684074984),
(76, 4, 468, 'Sanchez', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 6800, 1978.81, 88, 592.659, 864.372, -43.6996, 93.1203, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
(77, 58, 462, 'Faggio', 1, 0, -1, 0, 0, 2, 1, 1683999606, 'None', 0, 0, -1, 0, 1998.03, 1000, 1828.56, -1844.67, 13.2773, 261.049, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684078686),
(78, 59, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 1982.67, 87, 1004.5, -1805.55, 13.7453, 61.9809, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684079605),
(79, 60, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 95, 1135.17, -2034.66, 68.7052, 266.719, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684081127),
(80, 61, 462, 'Faggio', 1, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 0, 2000, 100, 816.798, -1341.89, 13.2198, 78.8446, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684081260),
(81, 16, 422, 'Bobcat', 0, 0, -1, 0, 0, 3, 0, 0, 'None', 0, 0, -1, 10000, 2000, 99, 1124.02, -1385.57, 13.8427, 89.4088, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1684082769);

-- --------------------------------------------------------

--
-- Struktur dari tabel `vendingmachine`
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
-- Dumping data untuk tabel `vendingmachine`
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
-- Struktur dari tabel `vouchers`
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
-- Dumping data untuk tabel `vouchers`
--

INSERT INTO `vouchers` (`id`, `code`, `vip`, `vip_time`, `gold`, `admin`, `donature`, `claim`) VALUES
(0, 11242, 1, 7, 0, 'Gesture', 'Zero_Fredy', 1),
(1, 11332, 2, 7, 0, 'Gesture', 'Laugerth_Artur', 1),
(2, 34215, 3, 7, 0, 'Gesture', 'Takahiro_Hirosh', 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `weaponsettings`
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
-- Dumping data untuk tabel `weaponsettings`
--

INSERT INTO `weaponsettings` (`Owner`, `WeaponID`, `PosX`, `PosY`, `PosZ`, `RotX`, `RotY`, `RotZ`, `Bone`, `Hidden`) VALUES
(38, 24, -0.116, 0.189, 0.088, 0, 44.5, 0, 1, 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `workshop`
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
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `911calls`
--
ALTER TABLE `911calls`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `actors`
--
ALTER TABLE `actors`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `atms`
--
ALTER TABLE `atms`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `banneds`
--
ALTER TABLE `banneds`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `bisnis`
--
ALTER TABLE `bisnis`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `carstorage`
--
ALTER TABLE `carstorage`
  ADD PRIMARY KEY (`itemID`) USING BTREE;

--
-- Indeks untuk tabel `dealer`
--
ALTER TABLE `dealer`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `doors`
--
ALTER TABLE `doors`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `factions`
--
ALTER TABLE `factions`
  ADD PRIMARY KEY (`faction_id`);

--
-- Indeks untuk tabel `faction_component_boxes`
--
ALTER TABLE `faction_component_boxes`
  ADD PRIMARY KEY (`box_id`),
  ADD KEY `idx_faction_box_buyer_status` (`buyer_id`,`faction_id`,`status`),
  ADD KEY `idx_faction_box_vehicle_status` (`vehicle_id`,`status`),
  ADD KEY `idx_faction_box_delivery` (`delivery_id`,`status`);

--
-- Indeks untuk tabel `faction_component_deliveries`
--
ALTER TABLE `faction_component_deliveries`
  ADD PRIMARY KEY (`delivery_id`),
  ADD KEY `idx_faction_delivery_pending` (`applied`,`faction_id`),
  ADD KEY `idx_faction_delivery_vehicle` (`vehicle_id`);

--
-- Indeks untuk tabel `faction_component_stock`
--
ALTER TABLE `faction_component_stock`
  ADD PRIMARY KEY (`faction_id`);

--
-- Indeks untuk tabel `faction_finances`
--
ALTER TABLE `faction_finances`
  ADD PRIMARY KEY (`faction_id`);

--
-- Indeks untuk tabel `faction_locker_settings`
--
ALTER TABLE `faction_locker_settings`
  ADD PRIMARY KEY (`point_id`);

--
-- Indeks untuk tabel `faction_payroll_config`
--
ALTER TABLE `faction_payroll_config`
  ADD PRIMARY KEY (`faction_id`);

--
-- Indeks untuk tabel `faction_payroll_state`
--
ALTER TABLE `faction_payroll_state`
  ADD PRIMARY KEY (`player_reg_id`),
  ADD KEY `idx_faction_payroll_state_faction` (`faction_id`);

--
-- Indeks untuk tabel `faction_points`
--
ALTER TABLE `faction_points`
  ADD PRIMARY KEY (`point_id`),
  ADD UNIQUE KEY `uq_faction_point_legacy` (`legacy_table`,`legacy_id`),
  ADD UNIQUE KEY `uq_faction_active_locker_point` (`active_locker_key`),
  ADD KEY `idx_faction_point_owner_type` (`faction_id`,`point_type`,`enabled`);

--
-- Indeks untuk tabel `faction_point_items`
--
ALTER TABLE `faction_point_items`
  ADD PRIMARY KEY (`item_id`),
  ADD KEY `idx_faction_point_items_point` (`point_id`,`enabled`);

--
-- Indeks untuk tabel `faction_ranks`
--
ALTER TABLE `faction_ranks`
  ADD PRIMARY KEY (`faction_id`,`rank_id`),
  ADD UNIQUE KEY `uq_faction_rank_order` (`faction_id`,`rank_order`);

--
-- Indeks untuk tabel `faction_rank_payroll_config`
--
ALTER TABLE `faction_rank_payroll_config`
  ADD PRIMARY KEY (`faction_id`,`rank_id`),
  ADD KEY `idx_faction_rank_payroll_enabled` (`faction_id`,`enabled`);

--
-- Indeks untuk tabel `faction_rank_payroll_state`
--
ALTER TABLE `faction_rank_payroll_state`
  ADD PRIMARY KEY (`player_reg_id`),
  ADD KEY `idx_faction_rank_payroll_state_faction` (`faction_id`,`rank_id`);

--
-- Indeks untuk tabel `faction_rank_permissions`
--
ALTER TABLE `faction_rank_permissions`
  ADD PRIMARY KEY (`faction_id`,`rank_id`,`permission_key`);

--
-- Indeks untuk tabel `faction_transactions`
--
ALTER TABLE `faction_transactions`
  ADD PRIMARY KEY (`transaction_id`),
  ADD KEY `idx_faction_transactions_faction_date` (`faction_id`,`created_at`),
  ADD KEY `idx_faction_transactions_recipient` (`recipient_reg_id`);

--
-- Indeks untuk tabel `faction_uniforms`
--
ALTER TABLE `faction_uniforms`
  ADD PRIMARY KEY (`uniform_id`),
  ADD UNIQUE KEY `uq_faction_uniform_skin` (`faction_id`,`skin_id`),
  ADD KEY `idx_faction_uniform_order` (`faction_id`,`sort_order`,`uniform_id`);

--
-- Indeks untuk tabel `faction_vehicles`
--
ALTER TABLE `faction_vehicles`
  ADD PRIMARY KEY (`vehicle_id`),
  ADD KEY `idx_faction_vehicles_faction` (`faction_id`),
  ADD KEY `idx_faction_vehicles_enabled` (`enabled`),
  ADD KEY `idx_faction_vehicles_faction_enabled` (`faction_id`,`enabled`);

--
-- Indeks untuk tabel `faction_vehpoint`
--
ALTER TABLE `faction_vehpoint`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `familys`
--
ALTER TABLE `familys`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `garkot`
--
ALTER TABLE `garkot`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `gates`
--
ALTER TABLE `gates`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `gstations`
--
ALTER TABLE `gstations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `houses`
--
ALTER TABLE `houses`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `inventory`
--
ALTER TABLE `inventory`
  ADD PRIMARY KEY (`invID`);

--
-- Indeks untuk tabel `jobprice`
--
ALTER TABLE `jobprice`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `lockers`
--
ALTER TABLE `lockers`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `loglogin`
--
ALTER TABLE `loglogin`
  ADD PRIMARY KEY (`no`);

--
-- Indeks untuk tabel `mappingingame`
--
ALTER TABLE `mappingingame`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `matext`
--
ALTER TABLE `matext`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `npcfamily`
--
ALTER TABLE `npcfamily`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `payphone`
--
ALTER TABLE `payphone`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `pedagang`
--
ALTER TABLE `pedagang`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `phonebook`
--
ALTER TABLE `phonebook`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `plants`
--
ALTER TABLE `plants`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `players`
--
ALTER TABLE `players`
  ADD PRIMARY KEY (`reg_id`);

--
-- Indeks untuk tabel `privatefarm`
--
ALTER TABLE `privatefarm`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `rental`
--
ALTER TABLE `rental`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `salary`
--
ALTER TABLE `salary`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `server`
--
ALTER TABLE `server`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `sigenal`
--
ALTER TABLE `sigenal`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `speedcam`
--
ALTER TABLE `speedcam`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `toys`
--
ALTER TABLE `toys`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `id` (`Owner`);

--
-- Indeks untuk tabel `toysveh`
--
ALTER TABLE `toysveh`
  ADD PRIMARY KEY (`Id`),
  ADD UNIQUE KEY `id` (`Owner`);

--
-- Indeks untuk tabel `trashmaster`
--
ALTER TABLE `trashmaster`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `trees`
--
ALTER TABLE `trees`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `ucp`
--
ALTER TABLE `ucp`
  ADD PRIMARY KEY (`reg_id`);

--
-- Indeks untuk tabel `vehicle`
--
ALTER TABLE `vehicle`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `vendingmachine`
--
ALTER TABLE `vendingmachine`
  ADD PRIMARY KEY (`ID`);

--
-- Indeks untuk tabel `vouchers`
--
ALTER TABLE `vouchers`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `weaponsettings`
--
ALTER TABLE `weaponsettings`
  ADD PRIMARY KEY (`Owner`,`WeaponID`),
  ADD UNIQUE KEY `Owner` (`Owner`,`WeaponID`);

--
-- Indeks untuk tabel `workshop`
--
ALTER TABLE `workshop`
  ADD PRIMARY KEY (`ID`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `911calls`
--
ALTER TABLE `911calls`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `banneds`
--
ALTER TABLE `banneds`
  MODIFY `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `carstorage`
--
ALTER TABLE `carstorage`
  MODIFY `itemID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT untuk tabel `faction_component_boxes`
--
ALTER TABLE `faction_component_boxes`
  MODIFY `box_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `faction_component_deliveries`
--
ALTER TABLE `faction_component_deliveries`
  MODIFY `delivery_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `faction_points`
--
ALTER TABLE `faction_points`
  MODIFY `point_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT untuk tabel `faction_point_items`
--
ALTER TABLE `faction_point_items`
  MODIFY `item_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `faction_transactions`
--
ALTER TABLE `faction_transactions`
  MODIFY `transaction_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `faction_uniforms`
--
ALTER TABLE `faction_uniforms`
  MODIFY `uniform_id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `faction_vehicles`
--
ALTER TABLE `faction_vehicles`
  MODIFY `vehicle_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `inventory`
--
ALTER TABLE `inventory`
  MODIFY `invID` int(12) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=167;

--
-- AUTO_INCREMENT untuk tabel `loglogin`
--
ALTER TABLE `loglogin`
  MODIFY `no` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=277;

--
-- AUTO_INCREMENT untuk tabel `phonebook`
--
ALTER TABLE `phonebook`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `players`
--
ALTER TABLE `players`
  MODIFY `reg_id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `salary`
--
ALTER TABLE `salary`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT untuk tabel `toys`
--
ALTER TABLE `toys`
  MODIFY `Id` int(10) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `toysveh`
--
ALTER TABLE `toysveh`
  MODIFY `Id` int(10) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `ucp`
--
ALTER TABLE `ucp`
  MODIFY `reg_id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `vehicle`
--
ALTER TABLE `vehicle`
  MODIFY `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=83;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `faction_ranks`
--
ALTER TABLE `faction_ranks`
  ADD CONSTRAINT `fk_faction_ranks_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`faction_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `faction_rank_permissions`
--
ALTER TABLE `faction_rank_permissions`
  ADD CONSTRAINT `fk_faction_rank_permissions_rank` FOREIGN KEY (`faction_id`,`rank_id`) REFERENCES `faction_ranks` (`faction_id`, `rank_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Ketidakleluasaan untuk tabel `faction_uniforms`
--
ALTER TABLE `faction_uniforms`
  ADD CONSTRAINT `fk_faction_uniforms_faction` FOREIGN KEY (`faction_id`) REFERENCES `factions` (`faction_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

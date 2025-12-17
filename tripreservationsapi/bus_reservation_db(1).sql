-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 17, 2025 at 07:19 AM
-- Server version: 8.0.30
-- PHP Version: 8.3.7

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `bus_reservation_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `company_id` int NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `position` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `user_id`, `company_id`, `first_name`, `last_name`, `phone`, `position`) VALUES
(2, 9, 2, 'Innocent', 'Munyemana', '69834237', 'IT');

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `id` int NOT NULL,
  `company_id` int NOT NULL,
  `trip_id` int DEFAULT NULL,
  `alert_type` enum('delay','cancellation','boarding','arrival','promotion') NOT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `severity` enum('info','warning','critical') DEFAULT 'info',
  `scheduled_time` datetime DEFAULT NULL,
  `sent_time` datetime DEFAULT NULL,
  `status` enum('scheduled','sent','failed') DEFAULT 'scheduled',
  `recipients` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `buses`
--

CREATE TABLE `buses` (
  `id` int NOT NULL,
  `company_id` int NOT NULL,
  `bus_number` varchar(20) NOT NULL,
  `plate_number` varchar(20) NOT NULL,
  `brand` varchar(50) DEFAULT NULL,
  `model` varchar(50) DEFAULT NULL,
  `year` year DEFAULT NULL,
  `capacity` int NOT NULL,
  `amenities` text,
  `status` enum('active','maintenance','inactive') DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `buses`
--

INSERT INTO `buses` (`id`, `company_id`, `bus_number`, `plate_number`, `brand`, `model`, `year`, `capacity`, `amenities`, `status`, `created_at`, `updated_at`) VALUES
(1, 2, 'B2568', 'A256K', 'mercedes', 'BMW', 2020, 10, 'WIFI,CLIM', 'active', '2025-12-16 15:57:28', '2025-12-16 15:57:28');

-- --------------------------------------------------------

--
-- Table structure for table `cities`
--

CREATE TABLE `cities` (
  `id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `region` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'Maroc'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `cities`
--

INSERT INTO `cities` (`id`, `name`, `region`, `country`) VALUES
(1, 'Casablanca', 'Casablanca-Settat', 'Maroc'),
(2, 'Rabat', 'Rabat-Salé-Kénitra', 'Maroc'),
(3, 'Marrakech', 'Marrakech-Safi', 'Maroc'),
(4, 'Fès', 'Fès-Meknès', 'Maroc'),
(5, 'Tanger', 'Tanger-Tétouan-Al Hoceïma', 'Maroc'),
(6, 'Agadir', 'Souss-Massa', 'Maroc');

-- --------------------------------------------------------

--
-- Table structure for table `clients`
--

CREATE TABLE `clients` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `cin` varchar(20) NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `address` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `clients`
--

INSERT INTO `clients` (`id`, `user_id`, `first_name`, `last_name`, `phone`, `cin`, `date_of_birth`, `address`) VALUES
(7, 8, 'INNOCENT', 'MUNYEMANA', '71950254', 'hdhdhh53627', '1993-12-02', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `client_notifications`
--

CREATE TABLE `client_notifications` (
  `id` int NOT NULL,
  `client_id` int NOT NULL,
  `alert_id` int DEFAULT NULL,
  `notification_type` varchar(50) DEFAULT NULL,
  `title` varchar(200) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT '0',
  `read_at` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `companies`
--

CREATE TABLE `companies` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `company_name` varchar(100) NOT NULL,
  `rc_number` varchar(50) NOT NULL,
  `tax_id` varchar(50) DEFAULT NULL,
  `phone` varchar(20) NOT NULL,
  `address` text NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `website` varchar(100) DEFAULT NULL,
  `logo_url` varchar(255) DEFAULT NULL,
  `description` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `companies`
--

INSERT INTO `companies` (`id`, `user_id`, `company_name`, `rc_number`, `tax_id`, `phone`, `address`, `email`, `website`, `logo_url`, `description`) VALUES
(2, 9, 'Doucement ', '19936867', '96653839', '25232336', 'Buja cotebu', '', '', NULL, '');

-- --------------------------------------------------------

--
-- Table structure for table `login_logs`
--

CREATE TABLE `login_logs` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text,
  `attempt_time` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `success` tinyint(1) DEFAULT '0'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `login_logs`
--

INSERT INTO `login_logs` (`id`, `user_id`, `ip_address`, `user_agent`, `attempt_time`, `success`) VALUES
(1, 8, '10.192.52.133', 'Dart/3.10 (dart:io)', '2025-12-02 14:34:45', 1),
(2, 8, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 21:48:07', 1),
(3, 9, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 21:51:25', 1),
(4, 8, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 22:08:42', 1),
(5, 8, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 22:12:54', 1),
(6, 8, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 22:35:56', 1),
(7, 9, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 22:40:38', 1),
(8, 8, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 23:28:41', 1),
(9, 9, '10.16.221.106', 'Dart/3.10 (dart:io)', '2025-12-02 23:31:49', 1),
(10, 8, '10.122.183.4', 'Dart/3.10 (dart:io)', '2025-12-04 21:21:33', 1),
(11, 9, '10.122.183.4', 'Dart/3.10 (dart:io)', '2025-12-04 21:43:34', 1),
(12, 8, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 09:20:53', 1),
(13, 9, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 09:24:47', 1),
(14, 9, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 09:51:51', 1),
(15, 9, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 10:07:46', 1),
(16, 9, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 10:22:52', 1),
(17, 9, '10.44.51.159', 'Dart/3.10 (dart:io)', '2025-12-14 10:32:47', 1),
(18, 9, '10.101.173.181', 'Dart/3.10 (dart:io)', '2025-12-15 17:37:54', 1),
(19, 10, '10.101.173.181', 'Dart/3.10 (dart:io)', '2025-12-15 17:52:31', 1),
(20, 8, '10.101.173.181', 'Dart/3.10 (dart:io)', '2025-12-15 18:39:42', 1),
(21, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 14:58:05', 1),
(22, 10, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 15:10:55', 1),
(23, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 15:13:27', 1),
(24, 9, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 15:14:45', 1),
(25, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 16:14:47', 1),
(26, 9, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 16:23:28', 1),
(27, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 16:24:38', 1),
(28, 9, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 19:08:50', 1),
(29, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-16 19:13:29', 1),
(30, 9, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-17 06:47:05', 1),
(31, 8, '127.0.0.1', 'Dart/3.10 (dart:io)', '2025-12-17 06:49:37', 1);

-- --------------------------------------------------------

--
-- Table structure for table `reservations`
--

CREATE TABLE `reservations` (
  `id` int NOT NULL,
  `client_id` int NOT NULL,
  `trip_id` int NOT NULL,
  `seat_id` int NOT NULL,
  `reservation_code` varchar(20) NOT NULL,
  `reservation_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `status` enum('confirmed','pending','cancelled','completed') DEFAULT 'confirmed',
  `payment_status` enum('paid','pending','failed') DEFAULT 'pending',
  `payment_method` enum('cash','card','mobile') DEFAULT 'cash',
  `total_amount` decimal(10,2) NOT NULL,
  `notes` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Table structure for table `seats`
--

CREATE TABLE `seats` (
  `id` int NOT NULL,
  `bus_id` int NOT NULL,
  `seat_number` varchar(10) NOT NULL,
  `class` enum('economy','business','first') DEFAULT 'economy',
  `is_available` tinyint(1) DEFAULT '1',
  `features` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `seats`
--

INSERT INTO `seats` (`id`, `bus_id`, `seat_number`, `class`, `is_available`, `features`) VALUES
(1, 1, '1', 'economy', 1, NULL),
(2, 1, '2', 'economy', 1, NULL),
(3, 1, '3', 'economy', 1, NULL),
(4, 1, '4', 'economy', 1, NULL),
(5, 1, '5', 'economy', 1, NULL),
(6, 1, '6', 'economy', 1, NULL),
(7, 1, '7', 'economy', 1, NULL),
(8, 1, '8', 'economy', 1, NULL),
(9, 1, '9', 'economy', 1, NULL),
(10, 1, '10', 'economy', 1, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `stations`
--

CREATE TABLE `stations` (
  `id` int NOT NULL,
  `city_id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `address` text,
  `phone` varchar(20) DEFAULT NULL,
  `amenities` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `stations`
--

INSERT INTO `stations` (`id`, `city_id`, `name`, `address`, `phone`, `amenities`) VALUES
(1, 1, 'Gare Routière Ouled Ziane', 'Bd Hassan II, Casablanca', NULL, NULL),
(2, 1, 'Gare CTM Casa-Voyageurs', 'Avenue des FAR, Casablanca', NULL, NULL),
(3, 2, 'Gare Routière Rabat Ville', 'Avenue Mohamed V, Rabat', NULL, NULL),
(4, 3, 'Gare Routière Marrakech', 'Bd Hassan II, Marrakech', NULL, NULL),
(5, 4, 'Gare Routière Fès', 'Avenue des FAR, Fès', NULL, NULL),
(6, 5, 'Gare Routière Tanger', 'Place de la Gare, Tanger', NULL, NULL),
(7, 6, 'Gare Routière Agadir', 'Avenue Hassan II, Agadir', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `trips`
--

CREATE TABLE `trips` (
  `id` int NOT NULL,
  `company_id` int NOT NULL,
  `bus_id` int NOT NULL,
  `departure_station_id` int NOT NULL,
  `arrival_station_id` int NOT NULL,
  `departure_time` datetime NOT NULL,
  `estimated_arrival_time` datetime NOT NULL,
  `actual_arrival_time` datetime DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `available_seats` int NOT NULL,
  `status` enum('scheduled','boarding','departed','arrived','delayed','cancelled') DEFAULT 'scheduled',
  `delay_minutes` int DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `trips`
--

INSERT INTO `trips` (`id`, `company_id`, `bus_id`, `departure_station_id`, `arrival_station_id`, `departure_time`, `estimated_arrival_time`, `actual_arrival_time`, `price`, `available_seats`, `status`, `delay_minutes`, `created_at`, `updated_at`) VALUES
(1, 2, 1, 7, 2, '2025-12-16 17:11:00', '2025-12-16 19:12:00', NULL, '2500.00', 10, 'scheduled', 0, '2025-12-16 16:12:48', '2025-12-16 16:12:48'),
(2, 2, 1, 7, 2, '2025-12-17 08:48:00', '2025-12-17 11:48:00', NULL, '3000.00', 10, 'scheduled', 0, '2025-12-17 06:49:04', '2025-12-17 06:49:04');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('client','admin') NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `is_active` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `email`, `password`, `role`, `created_at`, `is_active`) VALUES
(8, 'innocent@gmail.com', '$2y$10$.aBQ.KduzHSCBYp8Z2caCuqfVr.Cl7UewUD3fFrbjKfG/ivMD5jdy', 'client', '2025-12-02 14:34:13', 1),
(9, 'munyemana@gmail.com', '$2y$10$BQyyy7k0EFMtHCvz7ehVi.YBWCHzRpPw7OgUxSknIYGO3kISWvay2', 'admin', '2025-12-02 21:51:07', 1),
(10, 'clientinnocent@gmail.com', '$2y$10$T05RuToQPTKTH2EYYabStucnplxRgGRbn65jwwkaejUgTZoQ5rdye', 'client', '2025-12-15 17:50:06', 1);

-- --------------------------------------------------------

--
-- Table structure for table `user_sessions`
--

CREATE TABLE `user_sessions` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `token` varchar(255) NOT NULL,
  `device_info` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `is_active` tinyint(1) DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `user_sessions`
--

INSERT INTO `user_sessions` (`id`, `user_id`, `token`, `device_info`, `created_at`, `expires_at`, `is_active`) VALUES
(17, 9, '968215a9714859a85422c8abeaca33b90f0b559f43ec494f1ff6bba0b691f8f4', '{\"ip\":\"10.44.51.159\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-14 10:32:47', '2026-01-13 10:32:47', 1),
(18, 9, 'f8fc0106f44bf4bde27e10fb04d080710b985c919dcc83636eb04f25b7397e20', '{\"ip\":\"10.101.173.181\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-15 17:37:54', '2026-01-14 17:37:54', 1),
(19, 10, '6d0579b6517beb0739e4e13172800d16072eb64eb8cec04ece95abbec81c0536', '{\"ip\":\"10.101.173.181\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-15 17:52:31', '2026-01-14 17:52:31', 0),
(20, 8, 'f45a03a04d2400aeb2315515d58fc8090285b13c0dec0cc339d47fbfb40137a2', '{\"ip\":\"10.101.173.181\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-15 18:39:42', '2026-01-14 18:39:42', 1),
(21, 8, 'bfd09654eab17821f7485254c77534272c428c72672b07648d0679c7bc114ace', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 14:58:05', '2026-01-15 14:58:05', 0),
(22, 10, '69dbafe65d7f91b37599899db39aeef42b32b244219878e3d34083a8b011ba20', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 15:10:55', '2026-01-15 15:10:55', 0),
(23, 8, 'efd79d5810a7801c5e8bda13baebe03ddb0061580c2b2462a92cb6e8805b6917', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 15:13:27', '2026-01-15 15:13:27', 0),
(24, 9, 'c4119c97ad6096cd564e916a1a70dc8442fc417cc726daadc896f31da677e326', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 15:14:45', '2026-01-15 15:14:45', 1),
(25, 8, 'f328296887c3280decc9fbf2eeb5301942c93da6bbebe88f47cf1c7f9c3e302a', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 16:14:47', '2026-01-15 16:14:47', 0),
(26, 9, '39142ea1623b7a58ced2c859711b636a747f26ed8f1bf6c0cafd0a976d7b1c77', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 16:23:28', '2026-01-15 16:23:28', 1),
(27, 8, '3d1eac72f7e11af8185fb717c4093db3c27c47ce5914ac6c9193a4c2c7b4933b', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 16:24:38', '2026-01-15 16:24:38', 0),
(28, 9, '603c00e0a898b3ce204d0687bdc294016aad9f470e104eeb21ebb59fe9206340', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 19:08:50', '2026-01-15 19:08:50', 1),
(29, 8, '99cad9233e0dadd82e82e3abb2a0e2806957c7382bc8d2de12aff11e196eee20', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-16 19:13:29', '2026-01-15 19:13:29', 0),
(30, 9, 'a2baa3ed9def6b69d3f60760d5d019798e130cff11058434f55d7d8ab8b707de', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-17 06:47:05', '2026-01-16 06:47:05', 1),
(31, 8, '6f6dcccbf2b68e320dd18fd754342d4bdbf4930423f9b9becde2a3abd141f25d', '{\"ip\":\"127.0.0.1\",\"user_agent\":\"Dart\\/3.10 (dart:io)\",\"platform\":\"mobile\"}', '2025-12-17 06:49:37', '2026-01-16 06:49:37', 1);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD KEY `company_id` (`company_id`);

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `company_id` (`company_id`),
  ADD KEY `trip_id` (`trip_id`);

--
-- Indexes for table `buses`
--
ALTER TABLE `buses`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `bus_number` (`bus_number`),
  ADD UNIQUE KEY `plate_number` (`plate_number`),
  ADD KEY `company_id` (`company_id`);

--
-- Indexes for table `cities`
--
ALTER TABLE `cities`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD UNIQUE KEY `cin` (`cin`);

--
-- Indexes for table `client_notifications`
--
ALTER TABLE `client_notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `alert_id` (`alert_id`);

--
-- Indexes for table `companies`
--
ALTER TABLE `companies`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `user_id` (`user_id`),
  ADD UNIQUE KEY `rc_number` (`rc_number`);

--
-- Indexes for table `login_logs`
--
ALTER TABLE `login_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `reservations`
--
ALTER TABLE `reservations`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `reservation_code` (`reservation_code`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `trip_id` (`trip_id`),
  ADD KEY `seat_id` (`seat_id`);

--
-- Indexes for table `seats`
--
ALTER TABLE `seats`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_bus_seat` (`bus_id`,`seat_number`);

--
-- Indexes for table `stations`
--
ALTER TABLE `stations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `city_id` (`city_id`);

--
-- Indexes for table `trips`
--
ALTER TABLE `trips`
  ADD PRIMARY KEY (`id`),
  ADD KEY `company_id` (`company_id`),
  ADD KEY `bus_id` (`bus_id`),
  ADD KEY `departure_station_id` (`departure_station_id`),
  ADD KEY `arrival_station_id` (`arrival_station_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token` (`token`),
  ADD KEY `idx_user_sessions_token` (`token`),
  ADD KEY `idx_user_sessions_user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `buses`
--
ALTER TABLE `buses`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cities`
--
ALTER TABLE `cities`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `clients`
--
ALTER TABLE `clients`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `client_notifications`
--
ALTER TABLE `client_notifications`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `companies`
--
ALTER TABLE `companies`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `login_logs`
--
ALTER TABLE `login_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- AUTO_INCREMENT for table `reservations`
--
ALTER TABLE `reservations`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `seats`
--
ALTER TABLE `seats`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `stations`
--
ALTER TABLE `stations`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `trips`
--
ALTER TABLE `trips`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `user_sessions`
--
ALTER TABLE `user_sessions`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=32;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `admins`
--
ALTER TABLE `admins`
  ADD CONSTRAINT `admins_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `admins_ibfk_2` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `alerts_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `alerts_ibfk_2` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `buses`
--
ALTER TABLE `buses`
  ADD CONSTRAINT `buses_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `clients`
--
ALTER TABLE `clients`
  ADD CONSTRAINT `clients_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `client_notifications`
--
ALTER TABLE `client_notifications`
  ADD CONSTRAINT `client_notifications_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `client_notifications_ibfk_2` FOREIGN KEY (`alert_id`) REFERENCES `alerts` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `companies`
--
ALTER TABLE `companies`
  ADD CONSTRAINT `companies_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `login_logs`
--
ALTER TABLE `login_logs`
  ADD CONSTRAINT `login_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `reservations`
--
ALTER TABLE `reservations`
  ADD CONSTRAINT `reservations_ibfk_1` FOREIGN KEY (`client_id`) REFERENCES `clients` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `reservations_ibfk_2` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`id`),
  ADD CONSTRAINT `reservations_ibfk_3` FOREIGN KEY (`seat_id`) REFERENCES `seats` (`id`);

--
-- Constraints for table `seats`
--
ALTER TABLE `seats`
  ADD CONSTRAINT `seats_ibfk_1` FOREIGN KEY (`bus_id`) REFERENCES `buses` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stations`
--
ALTER TABLE `stations`
  ADD CONSTRAINT `stations_ibfk_1` FOREIGN KEY (`city_id`) REFERENCES `cities` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `trips`
--
ALTER TABLE `trips`
  ADD CONSTRAINT `trips_ibfk_1` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `trips_ibfk_2` FOREIGN KEY (`bus_id`) REFERENCES `buses` (`id`),
  ADD CONSTRAINT `trips_ibfk_3` FOREIGN KEY (`departure_station_id`) REFERENCES `stations` (`id`),
  ADD CONSTRAINT `trips_ibfk_4` FOREIGN KEY (`arrival_station_id`) REFERENCES `stations` (`id`);

--
-- Constraints for table `user_sessions`
--
ALTER TABLE `user_sessions`
  ADD CONSTRAINT `user_sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

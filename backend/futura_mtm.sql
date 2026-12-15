-- phpMyAdmin SQL Dump
-- version 5.2.1deb3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Jun 01, 2026 at 11:43 PM
-- Server version: 8.0.45-0ubuntu0.24.04.1
-- PHP Version: 8.3.6

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `futura_mtm`
--

-- --------------------------------------------------------

--
-- Table structure for table `audit_logs`
--

CREATE TABLE `audit_logs` (
  `id` int NOT NULL,
  `user_id` int NOT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `module` enum('Competency Leveling','IDP','System') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `details` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `ip_address` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cl_approvals`
--

CREATE TABLE `cl_approvals` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `cl_header_id` int DEFAULT NULL,
  `approver_id` int NOT NULL,
  `role` enum('Manager','HR') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision` enum('Pending','Approved','Returned') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `decided_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Triggers `cl_approvals`
--
DELIMITER $$
CREATE TRIGGER `trg_cl_approvals_bi_headerid_from_clid` BEFORE INSERT ON `cl_approvals` FOR EACH ROW BEGIN
  IF NEW.cl_header_id IS NULL AND NEW.cl_id IS NOT NULL THEN
    SET NEW.cl_header_id = NEW.cl_id$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_cl_approvals_bu_headerid_from_clid` BEFORE UPDATE ON `cl_approvals` FOR EACH ROW BEGIN
  IF NEW.cl_header_id IS NULL AND NEW.cl_id IS NOT NULL THEN
    SET NEW.cl_header_id = NEW.cl_id$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `cl_employee_logs`
--

CREATE TABLE `cl_employee_logs` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cl_employee_logs`
--

INSERT INTO `cl_employee_logs` (`id`, `cl_id`, `employee_id`, `action`, `remarks`, `created_at`) VALUES
(23, 42, 48, 'RETURNED', 'first employee retyurn to sv', '2026-01-28 14:21:03'),
(24, 42, 48, 'RETURNED', '2nd employee return', '2026-01-28 14:27:47'),
(25, 42, 48, 'APPROVED', 'sent to hr', '2026-01-28 14:35:28');

-- --------------------------------------------------------

--
-- Table structure for table `cl_headers`
--

CREATE TABLE `cl_headers` (
  `id` int NOT NULL,
  `cycle_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `department_id` int DEFAULT NULL,
  `manager_id` int DEFAULT NULL,
  `supervisor_id` int DEFAULT NULL,
  `hr_id` int DEFAULT NULL,
  `hr_decision` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hr_decided_at` datetime DEFAULT NULL,
  `hr_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `status` enum('DRAFT','PENDING_EMPLOYEE','PENDING_MANAGER','PENDING_AM','PENDING_HR','APPROVED','RETURNED','CANCELLED') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DRAFT',
  `awaiting_approval_from` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `supervisor_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `manager_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `employee_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cl_headers`
--

INSERT INTO `cl_headers` (`id`, `cycle_id`, `employee_id`, `department_id`, `manager_id`, `supervisor_id`, `hr_id`, `hr_decision`, `hr_decided_at`, `hr_remarks`, `status`, `awaiting_approval_from`, `remarks`, `supervisor_remarks`, `manager_remarks`, `employee_remarks`, `created_at`, `updated_at`) VALUES
(2, 1, 82, 6, 746, 746, NULL, NULL, NULL, NULL, 'PENDING_AM', NULL, NULL, NULL, NULL, NULL, '2026-04-23 11:55:43', '2026-04-23 11:56:06');

--
-- Triggers `cl_headers`
--
DELIMITER $$
CREATE TRIGGER `trg_cl_headers_bi_manager_from_supervisor` BEFORE INSERT ON `cl_headers` FOR EACH ROW BEGIN
  IF NEW.manager_id IS NULL AND NEW.supervisor_id IS NOT NULL THEN
    SET NEW.manager_id = NEW.supervisor_id$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_cl_headers_bu_manager_from_supervisor` BEFORE UPDATE ON `cl_headers` FOR EACH ROW BEGIN
  IF NEW.supervisor_id IS NOT NULL AND (NEW.manager_id IS NULL OR NEW.manager_id <> NEW.supervisor_id) THEN
    SET NEW.manager_id = NEW.supervisor_id$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `cl_hr_logs`
--

CREATE TABLE `cl_hr_logs` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `hr_id` int NOT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cl_hr_logs`
--

INSERT INTO `cl_hr_logs` (`id`, `cl_id`, `hr_id`, `action`, `remarks`, `created_at`) VALUES
(29, 42, 49, 'RETURNED', 'first he return to sv', '2026-01-28 15:02:43'),
(30, 42, 49, 'RETURNED', '2nd resubmit of hr to sv', '2026-01-28 15:05:13'),
(31, 42, 21, 'APPROVED', 'approved by ghr', '2026-01-28 15:14:43');

-- --------------------------------------------------------

--
-- Table structure for table `cl_items`
--

CREATE TABLE `cl_items` (
  `id` int NOT NULL,
  `cl_id` int DEFAULT NULL,
  `cl_header_id` int DEFAULT NULL,
  `competency_id` int NOT NULL,
  `mplr_level` int DEFAULT NULL,
  `assigned_level` int DEFAULT NULL,
  `weight` decimal(10,2) NOT NULL DEFAULT '0.00',
  `justification` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `current_level` int DEFAULT NULL,
  `target_level` int DEFAULT NULL,
  `employee_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `manager_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `hr_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `score` decimal(10,2) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `pdf_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cl_items`
--

INSERT INTO `cl_items` (`id`, `cl_id`, `cl_header_id`, `competency_id`, `mplr_level`, `assigned_level`, `weight`, `justification`, `current_level`, `target_level`, `employee_remarks`, `manager_remarks`, `hr_remarks`, `score`, `created_at`, `updated_at`, `pdf_path`) VALUES
(189, 42, 42, 67, 3, 2, 25.00, '', NULL, NULL, NULL, NULL, NULL, 0.50, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(190, 42, 42, 68, 3, 2, 25.00, '', NULL, NULL, NULL, NULL, NULL, 0.50, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(191, 42, 42, 69, 3, 1, 25.00, '', NULL, NULL, NULL, NULL, NULL, 0.25, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(192, 42, 42, 70, 3, 1, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.10, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(193, 42, 42, 71, 3, 1, 5.00, '', NULL, NULL, NULL, NULL, NULL, 0.05, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(194, 42, 42, 72, 3, 3, 5.00, '', NULL, NULL, NULL, NULL, NULL, 0.15, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(195, 42, 42, 73, 3, 3, 5.00, '', NULL, NULL, NULL, NULL, NULL, 0.15, '2026-01-28 13:17:43', '2026-01-28 15:05:37', NULL),
(218, 47, 47, 103, 3, 3, 100.00, '', NULL, NULL, NULL, NULL, NULL, 3.00, '2026-04-14 09:17:13', '2026-04-14 09:17:37', NULL),
(232, 5, 5, 105, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(233, 5, 5, 106, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(234, 5, 5, 107, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(235, 5, 5, 108, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(236, 5, 5, 229, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(237, 5, 5, 230, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(238, 5, 5, 232, 3, 3, 40.00, '', NULL, NULL, NULL, NULL, NULL, 1.20, '2026-04-15 13:48:01', '2026-04-15 13:48:24', NULL),
(252, 2, 2, 103, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(253, 2, 2, 104, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(254, 2, 2, 105, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(255, 2, 2, 106, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(256, 2, 2, 107, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(257, 2, 2, 108, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(258, 2, 2, 229, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(259, 2, 2, 230, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(260, 2, 2, 231, 3, 3, 10.00, '', NULL, NULL, NULL, NULL, NULL, 0.30, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(261, 2, 2, 232, 3, 3, 2.00, '', NULL, NULL, NULL, NULL, NULL, 0.06, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(262, 2, 2, 233, 3, 3, 2.00, '', NULL, NULL, NULL, NULL, NULL, 0.06, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(263, 2, 2, 234, 3, 3, 2.00, '', NULL, NULL, NULL, NULL, NULL, 0.06, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL),
(264, 2, 2, 235, 3, 3, 4.00, '', NULL, NULL, NULL, NULL, NULL, 0.12, '2026-04-23 11:55:43', '2026-04-23 11:56:05', NULL);

--
-- Triggers `cl_items`
--
DELIMITER $$
CREATE TRIGGER `trg_cl_items_bi_clid_from_header` BEFORE INSERT ON `cl_items` FOR EACH ROW BEGIN
  IF NEW.cl_id IS NULL AND NEW.cl_header_id IS NOT NULL THEN
    SET NEW.cl_id = NEW.cl_header_id$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_cl_items_bu_clid_from_header` BEFORE UPDATE ON `cl_items` FOR EACH ROW BEGIN
  IF NEW.cl_header_id IS NOT NULL AND (NEW.cl_id IS NULL OR NEW.cl_id <> NEW.cl_header_id) THEN
    SET NEW.cl_id = NEW.cl_header_id$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `cl_manager_logs`
--

CREATE TABLE `cl_manager_logs` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `manager_id` int NOT NULL,
  `action` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cl_manager_logs`
--

INSERT INTO `cl_manager_logs` (`id`, `cl_id`, `manager_id`, `action`, `remarks`, `created_at`) VALUES
(41, 42, 46, 'RETURNED', 'AM RETURNS', '2026-01-28 13:20:55'),
(42, 42, 46, 'RETURNED', 'returned again', '2026-01-28 13:44:47'),
(43, 42, 46, 'RETURNED', 'DASDASDSAD', '2026-01-28 13:52:54'),
(44, 42, 46, 'RETURNED', 'last amreturn', '2026-01-28 14:02:52'),
(45, 42, 46, 'APPROVED', NULL, '2026-01-28 14:04:27'),
(46, 42, 47, 'RETURNED', 'first manager return to supervisor', '2026-01-28 14:08:13'),
(47, 42, 47, 'APPROVED', '2nd return from manager to sv', '2026-01-28 14:09:10');

-- --------------------------------------------------------

--
-- Table structure for table `cl_submissions`
--

CREATE TABLE `cl_submissions` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `submitted_by` int NOT NULL,
  `submitted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cl_supervisor_logs`
--

CREATE TABLE `cl_supervisor_logs` (
  `id` int NOT NULL,
  `cl_id` int NOT NULL,
  `supervisor_id` int DEFAULT NULL,
  `action` varchar(64) NOT NULL DEFAULT 'SUBMITTED',
  `remarks` text,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `cl_supervisor_logs`
--

INSERT INTO `cl_supervisor_logs` (`id`, `cl_id`, `supervisor_id`, `action`, `remarks`, `created_at`) VALUES
(1, 42, 45, 'SUBMITTED', 'rseubmitted again by the supervisoor1212', '2026-01-28 13:17:43'),
(2, 42, 45, 'RESUBMITTED', 'R4', '2026-01-28 13:58:40'),
(3, 42, 45, 'RESUBMITTED', 'last sv return', '2026-01-28 14:03:13'),
(4, 42, 45, 'RESUBMITTED', 'first resubmit from sv to m', '2026-01-28 14:08:44'),
(5, 42, 45, 'RESUBMITTED', 'first reusbmit from sv to emploeye', '2026-01-28 14:26:44'),
(6, 42, 45, 'RESUBMITTED', '3rd sv return', '2026-01-28 14:34:55'),
(7, 42, 45, 'RESUBMITTED', 'first sv resubmit to hr', '2026-01-28 15:04:27'),
(8, 42, 45, 'RESUBMITTED', '2nd resubmit sv to hr\n', '2026-01-28 15:05:37');

-- --------------------------------------------------------

--
-- Table structure for table `competencies`
--

CREATE TABLE `competencies` (
  `id` int NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `competency_area` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `category` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `competencies`
--

INSERT INTO `competencies` (`id`, `name`, `description`, `competency_area`, `category`, `created_at`) VALUES
(1, 'Understanding of claims processing flow', NULL, 'Claims Processing Knowledge', 'Technical Skill', NULL),
(2, 'Data Entry and Accuracy', NULL, 'Attention to Detail', 'Technical Skill', NULL),
(3, 'Claim Analysis', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(4, 'Regulatory Knowledge', NULL, 'Knowledge of Regulations', 'Technical Skill', NULL),
(5, 'Technology Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(6, 'Knowledge of Reimbursement Processes', NULL, 'Claims Processing and Mgmt.', 'Technical Skill', NULL),
(7, 'Regulatory Compliance', NULL, 'Regulatory Knowledge', 'Technical Skill', NULL),
(8, 'Analytical Skills', NULL, 'Data Analysis and Reporting', 'Technical Skill', NULL),
(9, 'Technology and Tools Proficiency', NULL, 'Technical Proficiency', 'Technical Skill', NULL),
(10, 'Project Management', NULL, 'Project Management', 'Leadership Skill', NULL),
(11, 'Knowledge of Medical Billing', NULL, 'Knowledge of Healthcare Reg.', 'Technical Skill', NULL),
(12, 'Regulatory Compliance', NULL, 'Regulatory Compliance', 'Technical Skill', NULL),
(13, 'Claims Processing', NULL, 'Claims Processing Expertise', 'Technical Skill', NULL),
(14, 'Data Analysis', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(15, 'Team Leadership', NULL, 'Leadership and Team Mgmt.', 'Leadership Skill', NULL),
(16, 'Technology and Tools Proficiency', NULL, 'Technology and Systems Prof.', 'Technical Skill', NULL),
(17, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(18, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(19, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(20, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(21, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skills', NULL),
(22, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skills', NULL),
(23, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(24, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(25, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(26, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(27, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skills', NULL),
(28, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skills', NULL),
(29, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skills', NULL),
(30, 'Operational Management', NULL, 'Management Skills', 'Leadership Skills', NULL),
(31, 'Performance Metrics', NULL, 'Performance Metrics', 'Technical Skills', NULL),
(32, 'Claims Processing', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(33, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skills', NULL),
(34, 'Technology Utilization', NULL, 'Technical Skills', 'Technical Skills', NULL),
(35, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skills', NULL),
(36, 'Operational Management', NULL, 'Management Skills', 'Leadership Skills', NULL),
(37, 'Performance Metrics', NULL, 'Performance Metrics', 'Technical Skills', NULL),
(38, 'Claims Processing', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(39, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skills', NULL),
(40, 'Technology Utilization', NULL, 'Technical Skills', 'Technical Skills', NULL),
(41, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skills', NULL),
(42, 'Operational Management', NULL, 'Management Skills', 'Leadership Skills', NULL),
(43, 'Performance Metrics', NULL, 'Performance Metrics', 'Technical Skills', NULL),
(44, 'Claims Processing', NULL, 'Job Knowledge', 'Technical Skills', NULL),
(45, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skills', NULL),
(46, 'Technology Utilization', NULL, 'Technical Skills', 'Technical Skills', NULL),
(47, 'Process Optimization', NULL, 'Operational Excellence', 'Technical Skill', NULL),
(48, 'Performance Management', NULL, 'Operational Excellence', 'Leadership Skill', NULL),
(49, 'Resource Planning', NULL, 'Operational Excellence', 'Leadership Skill', NULL),
(50, 'SLA Management', NULL, 'Client Relationship Management', 'Technical Skill', NULL),
(51, 'Team Development', NULL, 'Leadership and People Management', 'Leadership Skill', NULL),
(52, 'Change Management', NULL, 'Leadership and People Management', 'Leadership Skill', NULL),
(53, 'Strategic Planning', NULL, 'Leadership and People Management', 'Leadership Skill', NULL),
(54, 'Compliance Management', NULL, 'Risk and Compliance', 'Technical Skill', NULL),
(55, 'Risk Assessment', NULL, 'Risk and Compliance', 'Technical Skill', NULL),
(56, 'Data Security', NULL, 'Risk and Compliance', 'Technical Skill', NULL),
(57, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(58, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(59, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(60, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(61, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(62, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skill', NULL),
(63, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(64, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(65, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(66, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(67, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(68, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skill', NULL),
(69, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skill', NULL),
(70, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skill', NULL),
(71, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(72, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(73, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(74, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(75, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(76, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skill', NULL),
(77, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(78, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(79, 'Coding Systems', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(80, 'Claims Review', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(81, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skill', NULL),
(82, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(83, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skill', NULL),
(84, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skill', NULL),
(85, 'Operational Management', NULL, 'Management Skills', 'Leadership Skill', NULL),
(86, 'Performance Metrics', NULL, 'Performance Metrics', 'Technical Skill', NULL),
(87, 'Claims Processing', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(88, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(89, 'Technology Utilization', NULL, 'Technical Skills', 'Technical Skill', NULL),
(90, 'Leadership', NULL, 'Leadership Skills', 'Leadership Skill', NULL),
(91, 'Operational Management', NULL, 'Management Skills', 'Leadership Skill', NULL),
(92, 'Performance Metrics', NULL, 'Performance Metrics', 'Technical Skill', NULL),
(93, 'Claims Processing', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(94, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(95, 'Technology Utilization', NULL, 'Technical Skills', 'Technical Skill', NULL),
(96, 'Workflow Efficiency', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(97, 'Medical Terminology', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(98, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(99, 'Problem Resolution', NULL, 'Technical Skills', 'Technical Skill', NULL),
(100, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical', NULL),
(101, 'Product Training', NULL, '', 'Technical', NULL),
(102, 'Probing & Skip Tracing', NULL, '', 'Technical', NULL),
(103, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical', NULL),
(104, 'Product Training', NULL, '', 'Technical', NULL),
(105, 'Penalty Exposure', NULL, '', 'Technical', NULL),
(106, 'Data Privacy & InfoSec Compliance', NULL, '', 'Technical', NULL),
(107, 'Client/Customer Complaint', NULL, '', 'Technical', NULL),
(108, 'Bank Requirements', NULL, '', 'Technical', NULL),
(109, 'New Hire Support', NULL, '', 'Leadership', NULL),
(110, 'Task Coverage', NULL, 'Administrative Skills', 'Leadership', NULL),
(111, 'Account Monitoring', NULL, '', 'Technical', NULL),
(112, 'Reporting', NULL, '', 'Technical', NULL),
(113, 'Communication with Senior Management', NULL, '', 'Leadership', NULL),
(114, 'Collaboration with Supervisor', NULL, '', 'Leadership', NULL),
(115, 'Problem-Solving in Absence of Supervisor', NULL, '', 'Leadership', NULL),
(116, 'Activity Planning', NULL, '', 'Leadership', NULL),
(117, 'Team Performance Management', NULL, 'People Skills', 'Leadership', NULL),
(118, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(119, 'Report Preparation', NULL, 'Reportorial Skills', 'Technical', NULL),
(120, 'Information Dissemination', NULL, 'Administrative Skills', 'Leadership', NULL),
(121, 'Task Monitoring', NULL, '', 'Leadership', NULL),
(122, 'Escalation Handling', NULL, 'Customer Service', 'Leadership', NULL),
(123, 'Service Level Management', NULL, '', 'Leadership', NULL),
(124, 'Communication with Senior Management', NULL, 'Communication Skills', 'Leadership', NULL),
(125, 'Articulation and Business Correspondence', NULL, '', 'Leadership', NULL),
(126, 'Problem-Solving', NULL, '', 'Leadership', NULL),
(127, 'Delegation', NULL, '', 'Leadership', NULL),
(128, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical', NULL),
(129, 'Application Knowledge', NULL, '', 'Technical', NULL),
(130, 'Traction on contractual SLAs', NULL, 'Tactical', 'Leadership', NULL),
(131, 'Program Performance Reviews', NULL, 'Performance Review', 'Leadership', NULL),
(132, 'Manage Controls on both QMS & ISMS processes', NULL, 'ISO Compliance', 'Leadership', NULL),
(133, 'Structured & Actionable', NULL, 'Succession Plan', 'Leadership', NULL),
(134, 'Structured, Actionable & Timely Execution', NULL, 'Business Continuity Plan', 'Leadership', NULL),
(135, 'Short, Mid & Long Range Planning', NULL, 'Goal Setting & Strategic Planning', 'Leadership', NULL),
(136, 'Process Improvements', NULL, 'Innovation', 'Leadership', NULL),
(137, 'Mentorship & Subordinate Development', NULL, 'Mentorship', 'Leadership', NULL),
(138, 'Trust & Integrity', NULL, 'Client Relations & Engagement', 'Leadership', NULL),
(139, 'Profit & Loss', NULL, 'Financials', 'Leadership', NULL),
(140, 'Report preparation', NULL, 'Reporting Skills', 'Technical Skill', NULL),
(141, 'Team Performance Management', NULL, 'Leadership', 'Leadership', NULL),
(142, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(143, 'Team Development', NULL, '', 'Leadership', NULL),
(144, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(145, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(146, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(147, 'Report preparation', NULL, 'Reporting Skills', 'Technical Skill', NULL),
(148, 'Team Performance Management', NULL, 'Leadership', 'Leadership', NULL),
(149, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(150, 'Team Development', NULL, '', 'Leadership', NULL),
(151, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(152, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(153, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(154, 'Report preparation', NULL, 'Reporting Skills', 'Technical Skill', NULL),
(155, 'Team Performance Management', NULL, 'Leadership', 'Leadership', NULL),
(156, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(157, 'Team Development', NULL, '', 'Leadership', NULL),
(158, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(159, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(160, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(161, 'Report preparation', NULL, 'Reporting Skills', 'Technical Skill', NULL),
(162, 'Team Performance Management', NULL, 'Leadership', 'Leadership', NULL),
(163, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(164, 'Team Development', NULL, '', 'Leadership', NULL),
(165, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(166, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(167, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(168, 'Knoweledge in Underwriting process', NULL, 'Process Knowledge', 'Technical Skill', NULL),
(169, 'Data Entry & Accuracy', NULL, 'Data Entry & Accuracy', 'Technical Skill', NULL),
(170, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(171, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(172, 'Knoweledge in DPC Processing', NULL, 'Process Knowledge', 'Technical Skill', NULL),
(173, 'Data Entry & Accuracy', NULL, 'Data Entry & Accuracy', 'Technical Skill', NULL),
(174, 'Data Security & Confidentiality', NULL, 'Data Security & Confidentiality', 'Technical Skill', NULL),
(175, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(176, 'Quality Assurance Knowledge', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(177, 'Problem-Solving', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(178, 'Process Improvement', NULL, 'Analytical Skills', 'Leadership', NULL),
(179, 'Computer and Scanner Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(180, 'Application Knowledge', NULL, 'Technical Skills', 'Technical Skill', NULL),
(181, 'Training and Development', NULL, 'Technical Skills', 'Leadership', NULL),
(182, 'Claims Supervison', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(183, 'Regulatory Compliance', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(184, 'Data Analysis', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(185, 'Process Improvement', NULL, 'Analytical Skills', 'Leadership', NULL),
(186, 'Team Leadership', NULL, 'Leadership Skills', 'Leadership', NULL),
(187, 'Coaching and Mentoring', NULL, 'Leadership Skills', 'Leadership', NULL),
(188, 'Technology Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(189, 'Computer and Scanner Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(190, 'Application Knowledge', NULL, 'Technical Skills', 'Technical Skill', NULL),
(191, 'Strategic Claims Supervision', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(192, 'Regulatory Compliance', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(193, 'Regulatory Leadership', NULL, 'Leadership Skills', 'Leadership', NULL),
(194, 'Leadership & Talent Development', NULL, 'Leadership Skills', 'Leadership', NULL),
(195, 'Advanced Data Analytics', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(196, 'Process Optimization', NULL, 'Analytical Skills', 'Leadership', NULL),
(197, 'Technology Leadership', NULL, 'Technical Skills', 'Leadership', NULL),
(198, 'Computer and Scanner Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(199, 'Application Knowledge', NULL, 'Technical Skills', 'Technical Skill', NULL),
(200, 'Technical Knowledge', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(201, 'Operational Efficiency', NULL, 'Operational Management', 'Leadership', NULL),
(202, 'Compliance and Risk Management', NULL, 'Operational Management', 'Technical Skill', NULL),
(203, 'Project Management', NULL, 'Operational Management', 'Leadership', NULL),
(204, 'Financial Management', NULL, 'Operational Management', 'Leadership', NULL),
(205, 'Problem-Solving and Decision Making', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(206, 'Data Analysis and Reporting', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(207, 'Leadership and Team Development', NULL, 'Leadership SKills', 'Leadership', NULL),
(208, 'Technology Leadership', NULL, ' ', 'Leadership', NULL),
(209, 'Computer and Scanner Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(210, 'Application Knowledge', NULL, 'Technical Skills', 'Technical Skill', NULL),
(211, 'Scanning Knowledge', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(212, 'Scanning Accuracy', NULL, '', 'Technical Skill', NULL),
(213, 'Document Handling', NULL, '', 'Technical Skill', NULL),
(214, 'Problem-Solving', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(215, 'Computer and Scanner Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(216, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(217, 'Claims Reception', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(218, 'Claims Registration', NULL, '', 'Technical Skill', NULL),
(219, 'Problem-Solving', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(220, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(221, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(222, 'ICD Coding Knowledge', NULL, 'Job Knowledge', 'Technical Skill', NULL),
(223, 'Code Assignment Accuracy', NULL, '', 'Technical Skill', NULL),
(224, 'Clinical Knowledge', NULL, '', 'Technical Skill', NULL),
(225, 'Regulatory Compliance', NULL, 'Compliance and Regulations', 'Technical Skill', NULL),
(226, 'Problem-Solving', NULL, 'Analytical Skills', 'Technical Skill', NULL),
(227, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(228, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(229, 'Product Knowledge', NULL, '', 'Technical Skill', NULL),
(230, 'Approval Process', NULL, 'Administrative Skills', 'Technical Skill', NULL),
(231, 'Document Handling', NULL, '', 'Technical Skill', NULL),
(232, 'Report Accuracy', NULL, '', 'Technical Skill', NULL),
(233, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(234, 'Medical Terminology', NULL, '', 'Technical Skill', NULL),
(235, 'Product Training', NULL, '', 'Technical Skill', NULL),
(236, 'New Hire Support', NULL, '', 'Leadership', NULL),
(237, 'Task Coverage', NULL, 'Administrative Skills', 'Technical Skill', NULL),
(238, 'Transaction Monitoring', NULL, '', 'Technical Skill', NULL),
(239, 'Reporting', NULL, '', 'Technical Skill', NULL),
(240, 'Communication with Senior Management', NULL, '', 'Leadership', NULL),
(241, 'Collaboration with Team Leaders', NULL, '', 'Leadership', NULL),
(242, 'Problem-Solving in Absence of Team Leader', NULL, '', 'Leadership', NULL),
(243, 'Support for Team Members', NULL, 'Team Collaboration', 'Leadership', NULL),
(244, 'Collaboration with Senior Lead Mavens', NULL, '', 'Leadership', NULL),
(245, 'Activity Planning', NULL, '', 'Leadership', NULL),
(246, 'Report Preparation', NULL, 'Skills', 'Technical Skill', NULL),
(247, 'Information Coordination', NULL, 'Administrative Skills', 'Technical Skill', NULL),
(248, 'Task Monitoring', NULL, '', 'Leadership', NULL),
(249, 'Team Performance Management', NULL, 'Leadership', 'Leadership', NULL),
(250, 'Coaching and Mentoring', NULL, '', 'Leadership', NULL),
(251, 'Service Level Management', NULL, '', 'Leadership', NULL),
(252, 'Communication with Senior Management', NULL, 'Communication Skills', 'Leadership', NULL),
(253, 'Problem-Solving', NULL, '', 'Leadership', NULL),
(254, 'Computer Proficiency', NULL, 'Technical Skills', 'Technical Skill', NULL),
(255, 'Application Knowledge', NULL, '', 'Technical Skill', NULL),
(256, 'Achievement of Performance Targets', NULL, 'Performance Management', 'Leadership', NULL),
(257, 'Compliance', NULL, 'Compliance and Governance', 'Technical Skill', NULL),
(258, 'Leadership and People Management', NULL, 'Leadership and Management', 'Leadership', NULL),
(259, 'Opex Management', NULL, 'Financial Management', 'Technical Skill', NULL),
(260, 'Team Management', NULL, 'Operations Management', 'Leadership', NULL),
(261, 'Monitoring and Reporting', NULL, 'Performance Monitoring', 'Leadership', NULL),
(262, 'Training and Development', NULL, 'Learning and Development', 'Leadership', NULL),
(263, 'Technical Knowledge', NULL, 'Technical Proficiency', 'Technical Skill', NULL),
(264, 'Attention to Detail', NULL, 'Quality and Compliance', 'Technical Skill', NULL),
(265, 'Computer Proficiency', NULL, 'Computer Skills', 'Technical Skill', NULL),
(266, 'Operational Strategy & Planning', NULL, 'Operational Strategy & Planning', 'Leadership', NULL),
(267, 'Operations Monitoring & Improvement', NULL, 'Operations Monitoring & Improvement', 'Technical Skill', NULL),
(268, 'Cross-Department Coordination', NULL, 'Cross-Department Collaboration', 'Leadership', NULL),
(269, 'Retention and Staffing Management', NULL, 'Workforce Management', 'Leadership', NULL),
(270, 'SLA Management', NULL, 'Service Level Management', 'Leadership', NULL),
(271, 'Project and Change Management', NULL, 'Project and Change Management', 'Leadership', NULL),
(272, 'Employee Development & Succession Planning', NULL, 'Learning and Development', 'Leadership', NULL),
(273, 'Client Satisfaction & Strategy Development', NULL, 'Client Satisfaction and Strategy', 'Leadership', NULL),
(274, 'Administrative Tasks & Reporting', NULL, 'Administrative Management', 'Technical Skill', NULL),
(275, 'IT & Incident Management', NULL, 'Incident and Risk Management', 'Technical Skill', NULL),
(276, 'Technical Skills', NULL, 'Technical Proficiency', 'Technical Skill', NULL),
(277, 'Operational Strategy & Planning', NULL, 'Operational Strategy & Planning', 'Leadership', NULL),
(278, 'Operations Monitoring & Improvement', NULL, 'Operations Monitoring & Improvement', 'Technical Skill', NULL),
(279, 'Cross-Department Coordination', NULL, 'Cross-Department Collaboration', 'Leadership', NULL),
(280, 'Retention and Staffing Management', NULL, 'Workforce Management', 'Leadership', NULL),
(281, 'SLA Management', NULL, 'Service Level Management', 'Leadership', NULL),
(282, 'Project and Change Management', NULL, 'Project and Change Management', 'Leadership', NULL),
(283, 'Employee Development & Succession Planning', NULL, 'Learning and Development', 'Leadership', NULL),
(284, 'Client Satisfaction & Relationship Management', NULL, 'Client Relationship Management', 'Leadership', NULL),
(285, 'Administrative Tasks & Reporting', NULL, 'Administrative Management', 'Technical Skill', NULL),
(286, 'IT & Incident Management', NULL, 'Incident and Risk Management', 'Technical Skill', NULL),
(287, 'Technical Skills', NULL, 'Technical Proficiency', 'Technical Skill', NULL),
(288, 'Policy Implementation', NULL, 'Compliance and Policy Enforcement', 'Technical Skill', NULL),
(289, 'Business Acumen', NULL, 'Business Acumen', 'Leadership', NULL),
(290, 'Financial Management', NULL, 'Financial Management', 'Leadership', NULL),
(291, 'Data Analysis & Reporting Tools', NULL, 'Data Analysis & Reporting', 'Technical Skill', NULL),
(292, 'Process Improvement Tools', NULL, 'Process Improvement', 'Technical Skill', NULL),
(293, 'Process Knowledge', NULL, 'Process Adherance', 'Technical', NULL),
(294, 'Talent Sourcing', NULL, '', 'Technical', NULL),
(295, 'Screening,Shortlisting, Interview, Assessment and  Evaluation', NULL, '', 'Technical', NULL),
(296, 'Monitoring, Documentation & Updating Records ', NULL, '', 'Technical', NULL),
(297, 'Compliance to Process and Policy', NULL, 'Regulatory Compliance', 'Leadership', NULL),
(298, 'Process Knowledge', NULL, 'Process Adherance', 'Technical', NULL),
(299, 'Documentation & Monitoring ', NULL, '', 'Technical', NULL),
(300, 'Data Accuracy & Completeness', NULL, '', 'Technical', NULL),
(301, 'Compliance to Process and Policy', NULL, 'Regulatory Compliance', 'Leadership', NULL),
(302, 'Process Knowledge', NULL, 'Process Adherance', 'Technical', NULL),
(303, 'Talent Sourcing', NULL, '', 'Technical', NULL),
(304, 'Screening,Shortlisting, Interview, Assessment and  Evaluation', NULL, '', 'Technical', NULL),
(305, 'Monitoring, Documentation & Updating Records ', NULL, '', 'Technical', NULL),
(306, 'Compliance to Process and Policy', NULL, 'Regulatory Compliance', 'Leadership', NULL),
(307, 'Process Knowledge', NULL, 'Process Adherance', 'Technical', NULL),
(308, 'Talent Sourcing', NULL, '', 'Technical', NULL),
(309, 'Screening,Shortlisting, Interview, Assessment and  Evaluation', NULL, '', 'Technical', NULL),
(310, 'Monitoring, Documentation & Updating Records ', NULL, '', 'Technical', NULL),
(311, 'Team Leadership', NULL, '', 'Leadership', NULL),
(312, 'Compliance to Process and Policy', NULL, 'Regulatory Compliance', 'Leadership', NULL),
(313, 'Strategic Recruitment Planning', NULL, 'Strategic Thinking', 'Leadership', NULL),
(314, 'Data-Driven Recruitment & Analytics ', NULL, '', 'Technical', NULL),
(315, 'Budgeting', NULL, '', 'Leadership', NULL),
(316, 'Team Management', NULL, 'Leadership', 'Leadership', NULL),
(317, 'Compliance to Process and Policy', NULL, 'Regulatory Compliance', 'Leadership', NULL),
(318, 'Technical Skills', NULL, 'Windows OS Proficiency', 'Technical Skills', NULL),
(319, 'Technical Skills', NULL, 'Basic Networking Concepts', 'Technical Skills', NULL),
(320, 'Technical Skills', NULL, 'Desktop Support', 'Technical Skills', NULL),
(321, 'Problem-Solving', NULL, 'Troubleshooting Skills', 'Technical Skills', NULL),
(322, 'Technical Skills', NULL, 'Routing and Switching Protocols', 'Technical Skills', NULL),
(323, 'Technical Skills', NULL, 'Cloud Networking', 'Technical Skills', NULL),
(324, 'Problem Solving', NULL, 'Troubleshooting and Maintenance', 'Technical Skills', NULL),
(325, 'Leadership and Teamwork', NULL, 'Vendor Collaboration', 'Leadership Skills', NULL),
(326, 'Leadership and Teamwork', NULL, 'Cross-functional Collaboration', 'Leadership Skills', NULL),
(327, 'IT Operations', NULL, 'Systems Maintenance', 'Technical Skills', NULL),
(328, 'Project Management', NULL, 'Project Ownership', 'Leadership Skills', NULL),
(329, 'Infrastructure Management', NULL, 'Server & Cloud Administration', 'Technical Skills', NULL),
(330, 'Monitoring & Response', NULL, 'System Monitoring', 'Technical Skills', NULL),
(331, 'Security', NULL, 'Cybersecurity Awareness', 'Technical Skills', NULL),
(332, 'Backup & Recovery', NULL, 'Data Backup and Auditing', 'Technical Skills', NULL),
(333, 'Technical Support', NULL, 'Troubleshooting & Issue Resolution', 'Technical Skills', NULL),
(334, 'Process Improvement', NULL, 'Continuous Improvement', 'Leadership Skills', NULL),
(335, 'Financial Management', NULL, 'Budgeting & Expense Monitoring', 'Leadership Skills', NULL),
(336, 'Technical Skills', NULL, 'Windows OS Proficiency', 'Technical Skills', NULL),
(337, 'Technical Skills', NULL, 'Basic Networking Concepts', 'Technical Skills', NULL),
(338, 'Systems Administration', NULL, 'Server Maintenance & Performance Management', 'Technical Skills', NULL),
(339, 'Network Administration', NULL, 'Network Configuration & Security', 'Technical Skills', NULL),
(340, 'Dialer Systems Management', NULL, 'Dialer & PABX System Optimization', 'Technical Skills', NULL),
(341, 'Troubleshooting & Support', NULL, 'Problem Resolution & User Support', 'Technical Skills', NULL),
(342, 'Budget & Expense Management', NULL, 'Financial Planning & Cost Control', 'Leadership Skills', NULL),
(343, 'Vendor Management', NULL, 'Vendor Relations & Coordination', 'Leadership Skills', NULL),
(344, 'Security Management', NULL, 'Network Security & Compliance', 'Technical Skills', NULL),
(345, 'Performance Monitoring', NULL, 'System Performance Analysis', 'Technical Skills', NULL),
(346, 'Technical Expertise', NULL, 'Operating Systems (Linux/Unix)', 'Technical Skills', NULL),
(347, 'Technical Expertise', NULL, 'Dialer & PABX Systems', 'Technical Skills', NULL),
(348, 'Technical Expertise', NULL, 'Network Protocols & Technologies', 'Technical Skills', NULL),
(349, 'Technical Expertise', NULL, 'Scripting & Automation', 'Technical Skills', NULL),
(350, 'IT Operations Management', NULL, 'Systems Infrastructure Maintenance', 'Leadership Skills', NULL),
(351, 'Leadership & Management', NULL, 'Team Performance Management', 'Leadership Skills', NULL),
(352, 'Leadership & Compliance', NULL, 'Policy Enforcement', 'Leadership Skills', NULL),
(353, 'Project & Change Management', NULL, 'Change Management Process', 'Leadership Skills', NULL),
(354, 'IT Operations Management', NULL, 'Systems Monitoring & Analysis', 'Technical Skills', NULL),
(355, 'Continuous Improvement', NULL, 'Process Automation', 'Leadership Skills', NULL),
(356, 'Infrastructure Planning', NULL, 'Infrastructure Planning & Upgrades', 'Leadership Skills', NULL),
(357, 'Technical Skills', NULL, 'Windows OS Proficiency', 'Technical Skills', NULL),
(358, 'Technical Skills', NULL, 'Basic Networking Concepts', 'Technical Skills', NULL),
(359, 'Technical Knowledge', NULL, 'Networking & Systems', 'Technical Skills', NULL),
(360, 'Leadership & Management', NULL, 'Supervisory Skills', 'Leadership Skills', NULL),
(361, 'Strategic Thinking', NULL, 'Planning & Executing Initiatives', 'Leadership Skills', NULL),
(362, 'Technical Knowledge', NULL, 'Networking & Systems', 'Technical Skills', NULL),
(363, 'Project Management', NULL, 'IT Project Management', 'Leadership Skills', NULL),
(364, 'Budget Management', NULL, 'Financial Planning & Control', 'Leadership Skills', NULL),
(365, 'Transaction Monitoring', NULL, 'Quality Monitoring', 'Technical Skill', NULL),
(366, 'Quality Data Compilation', NULL, 'Data Management', 'Technical Skill', NULL),
(367, 'Coaching Framework', NULL, 'Coaching and Development', 'Leadership', NULL),
(368, 'Root Cause Analysis', NULL, 'Analytical Thinking', 'Technical Skill', NULL),
(369, 'Quality Improvement', NULL, 'Process Improvement', 'Leadership', NULL),
(370, 'Test Case/Script Creation', NULL, 'Technical Proficiency', 'Technical Skill', NULL),
(371, 'Team Management', NULL, 'Leadership', 'Leadership', NULL),
(372, 'Quality Assurance Process', NULL, 'Process Improvement', 'Leadership', NULL),
(373, 'Performance Metrics', NULL, 'Analytical Thinking', 'Technical Skill', NULL),
(374, 'Mentoring', NULL, 'Coaching and Development', 'Leadership', NULL),
(375, 'Resource Management', NULL, 'Operational Planning', 'Leadership', NULL),
(376, 'Data Management Systems', NULL, 'Technology Proficiency', 'Technical Skill', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `competency_approvals`
--

CREATE TABLE `competency_approvals` (
  `id` int NOT NULL,
  `leveling_id` int NOT NULL,
  `approver_id` int NOT NULL,
  `decision` enum('Pending','Approved','Returned') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `decided_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `competency_leveling`
--

CREATE TABLE `competency_leveling` (
  `id` int NOT NULL,
  `cycle_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `manager_id` int NOT NULL,
  `hr_id` int DEFAULT NULL,
  `status` enum('Draft','Submitted','In Review','Approved','Returned','Cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Draft',
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `competency_leveling_attachments`
--

CREATE TABLE `competency_leveling_attachments` (
  `id` int NOT NULL,
  `leveling_id` int NOT NULL,
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `uploaded_by` int NOT NULL,
  `uploaded_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `competency_workflow_steps`
--

CREATE TABLE `competency_workflow_steps` (
  `id` int NOT NULL,
  `template_id` int NOT NULL,
  `step_order` int NOT NULL,
  `role` enum('Employee','Manager','HR') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_required` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `competency_workflow_templates`
--

CREATE TABLE `competency_workflow_templates` (
  `id` int NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cycles`
--

CREATE TABLE `cycles` (
  `id` int NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cycles`
--

INSERT INTO `cycles` (`id`, `name`, `start_date`, `end_date`, `is_active`, `created_at`) VALUES
(1, '1st Cycle Performance Review', '2026-01-01', '2026-12-31', 1, '2026-01-08 16:54:52'),
(2, '2nd Cycle Performance Review', '2026-07-01', '2026-12-31', 1, '2026-01-26 17:14:05');

-- --------------------------------------------------------

--
-- Table structure for table `departments`
--

CREATE TABLE `departments` (
  `id` int NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `has_am` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `departments`
--

INSERT INTO `departments` (`id`, `name`, `is_active`, `description`, `has_am`, `created_at`) VALUES
(4, 'HUMAN RESOURCES', 1, NULL, 0, NULL),
(5, 'INFORMATION TECHNOLOGY', 1, NULL, 0, NULL),
(6, 'Contact Center Department', 1, NULL, 1, NULL),
(9, 'QA', 1, NULL, 0, NULL),
(10, 'RECRUITMENT', 1, NULL, 0, NULL),
(11, 'INTEGRATED MANAGEMENT SYSTEM', 1, NULL, 0, NULL),
(12, 'ADMINISTRATION', 1, NULL, 0, NULL),
(13, 'Reg & Scanning', 1, NULL, 0, NULL),
(14, 'URG & DPC', 1, NULL, 0, NULL),
(15, 'Financial Accounts', 1, NULL, 0, NULL),
(16, 'OP Claims', 1, NULL, 0, NULL),
(17, 'Asst Manager Operations', 1, NULL, 0, NULL),
(18, 'IP Claims', 1, NULL, 0, NULL),
(19, 'Reimbursement Claims', 1, NULL, 0, NULL),
(20, 'Claims & Scanning', 1, NULL, 0, NULL),
(21, 'Teleconsult', 1, NULL, 0, NULL),
(22, 'Myhealth', 1, NULL, 0, NULL),
(24, 'FINANCE', 1, NULL, 0, NULL),
(25, 'Underwriting', 1, NULL, 0, NULL),
(26, 'TRAINING', 1, NULL, 0, NULL),
(27, 'WORKFORCE', 1, NULL, 0, NULL),
(28, 'SALES AND BUSINESS DEVELOPMENT', 1, NULL, 0, NULL),
(29, 'Document Processing Center', 1, NULL, 0, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `department_competencies`
--

CREATE TABLE `department_competencies` (
  `department_id` int NOT NULL,
  `competency_id` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `equimetrics_integration`
--

CREATE TABLE `equimetrics_integration` (
  `id` int NOT NULL,
  `external_employee_id` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_id` int NOT NULL,
  `payload` json DEFAULT NULL,
  `synced_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idp`
--

CREATE TABLE `idp` (
  `id` int NOT NULL,
  `cycle_id` int NOT NULL,
  `employee_id` int NOT NULL,
  `manager_id` int NOT NULL,
  `hr_id` int DEFAULT NULL,
  `status` enum('Draft','Submitted','In Review','Approved','Returned','Cancelled') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Draft',
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idp_approvals`
--

CREATE TABLE `idp_approvals` (
  `id` int NOT NULL,
  `idp_id` int NOT NULL,
  `approver_id` int NOT NULL,
  `role` enum('Manager','HR') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `decision` enum('Pending','Approved','Returned') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pending',
  `remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `decided_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idp_areas_of_exposure`
--

CREATE TABLE `idp_areas_of_exposure` (
  `id` int NOT NULL,
  `extra_table_id` int NOT NULL,
  `area` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('Not Started','On Going','Completed') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Not Started',
  `datetime` datetime DEFAULT NULL,
  `duration_hours` decimal(10,2) DEFAULT NULL,
  `date_time` datetime DEFAULT NULL,
  `duration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `trainer_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comments` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `idp_areas_of_exposure`
--

INSERT INTO `idp_areas_of_exposure` (`id`, `extra_table_id`, `area`, `status`, `datetime`, `duration_hours`, `date_time`, `duration`, `trainer_name`, `comments`, `created_at`, `updated_at`) VALUES
(264, 104, 'aoe1', 'Completed', '2026-01-28 11:37:00', 8.00, NULL, NULL, 'trainer', 'comments', '2026-01-27 11:38:56', '2026-01-27 11:38:56'),
(265, 104, 'aoe2', 'Completed', '2026-01-30 11:37:00', 8.00, NULL, NULL, 'trainer', 'comments', '2026-01-27 11:38:56', '2026-01-27 11:38:56');

-- --------------------------------------------------------

--
-- Table structure for table `idp_development_activities`
--

CREATE TABLE `idp_development_activities` (
  `id` int NOT NULL,
  `idp_item_id` int NOT NULL,
  `type` enum('Education','Experience','Exposure','Other') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Education',
  `activity` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `target_completion_date` date DEFAULT NULL,
  `actual_completion_date` date DEFAULT NULL,
  `completion_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pdf_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `education_justification` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `education_justification_pdf` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `expected_results` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `sharing_method` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `application_method` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `score` int DEFAULT '1',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idp_extra_tables`
--

CREATE TABLE `idp_extra_tables` (
  `id` int NOT NULL,
  `idp_item_id` int NOT NULL,
  `quarter` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT 'Q1',
  `development_activity` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `target_completion_date` date DEFAULT NULL,
  `actual_completion_date` date DEFAULT NULL,
  `completion_status` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `score` int DEFAULT '1',
  `expected_results` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `sharing_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `application_method` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `pdf_path` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `education_justification_pdf` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `exposure_start_date` date DEFAULT NULL,
  `learning` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `idp_extra_tables`
--

INSERT INTO `idp_extra_tables` (`id`, `idp_item_id`, `quarter`, `development_activity`, `target_completion_date`, `actual_completion_date`, `completion_status`, `score`, `expected_results`, `sharing_method`, `application_method`, `pdf_path`, `education_justification_pdf`, `exposure_start_date`, `learning`, `created_at`, `updated_at`) VALUES
(104, 103, NULL, 'Activity1', '2026-12-30', '2026-01-30', 'Not Started/In Progress (<50%)', 1, NULL, NULL, NULL, 'uploads/idp/idpfile_1769485125711.pdf', NULL, '2026-01-28', NULL, '2026-01-27 11:38:56', '2026-01-27 11:38:56');

-- --------------------------------------------------------

--
-- Table structure for table `idp_headers`
--

CREATE TABLE `idp_headers` (
  `id` int NOT NULL,
  `idp_id` int DEFAULT NULL,
  `employee_id` int DEFAULT NULL,
  `supervisor_id` int DEFAULT NULL,
  `cycle_id` int DEFAULT NULL,
  `review_period` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `next_review_date` date DEFAULT NULL,
  `manager_id` int DEFAULT NULL,
  `manager_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `am_remarks` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `am_id` int DEFAULT NULL,
  `cl_header_id` int DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `idp_items`
--

CREATE TABLE `idp_items` (
  `id` int NOT NULL,
  `header_id` int NOT NULL,
  `idp_header_id` int DEFAULT NULL,
  `competency_id` int DEFAULT NULL,
  `target_level` int DEFAULT NULL,
  `development_action` json DEFAULT NULL,
  `timeline_months` int DEFAULT NULL,
  `goal` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `action_plan` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `target_date` date DEFAULT NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'PLANNED',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `review_period` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `next_review_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `idp_items`
--

INSERT INTO `idp_items` (`id`, `header_id`, `idp_header_id`, `competency_id`, `target_level`, `development_action`, `timeline_months`, `goal`, `action_plan`, `target_date`, `status`, `created_at`, `updated_at`, `review_period`, `next_review_date`) VALUES
(103, 74, 74, 67, 3, '{\"type\": \"Experience\", \"score\": 1, \"status\": \"Not Started/In Progress (<50%)\", \"activity\": \"\", \"pdf_path\": \"\", \"actualDate\": \"\", \"targetDate\": \"2026-12-30\", \"sharingMethod\": \"\", \"expectedResults\": \"\", \"applicationMethod\": \"\", \"educationJustification\": \"\", \"educationJustificationPdf\": \"\"}', 12, NULL, NULL, NULL, 'PLANNED', '2026-01-27 11:32:15', '2026-01-27 11:38:56', NULL, NULL),
(104, 75, 75, 67, 3, '{\"type\": \"Education\", \"score\": 1, \"status\": \"Not Started/In Progress (<50%)\", \"activity\": \"sdasdasdsa\", \"pdf_path\": null, \"actualDate\": null, \"targetDate\": \"2026-12-30\", \"currentLevel\": 2, \"sharingMethod\": \"\", \"developmentArea\": \"Administrative Skills\", \"expectedResults\": \"\", \"applicationMethod\": \"\", \"educationJustificationPdf\": null}', 12, NULL, NULL, NULL, 'PLANNED', '2026-01-28 18:08:47', '2026-01-28 18:08:47', NULL, NULL),
(107, 78, 78, 67, 3, '{\"type\": \"Education\", \"score\": 1, \"status\": \"Completed & Met Expectations\", \"activity\": \"asd\", \"pdf_path\": \"uploads/idp/idpfile_1775364413526.pdf\", \"actualDate\": \"2026-04-05\", \"targetDate\": \"2027-01-29\", \"sharingMethod\": \"asd\", \"expectedResults\": \"asd\", \"applicationMethod\": \"asd\", \"educationJustification\": \"\", \"educationJustificationPdf\": \"\"}', 12, NULL, NULL, NULL, 'PLANNED', '2026-04-05 12:27:43', '2026-04-05 12:47:07', NULL, NULL);

--
-- Triggers `idp_items`
--
DELIMITER $$
CREATE TRIGGER `trg_idp_items_bi_sync_header_ids` BEFORE INSERT ON `idp_items` FOR EACH ROW BEGIN
  IF NEW.idp_header_id IS NULL AND NEW.header_id IS NOT NULL THEN
    SET NEW.idp_header_id = NEW.header_id$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_idp_items_bu_sync_header_ids` BEFORE UPDATE ON `idp_items` FOR EACH ROW BEGIN
  IF NEW.idp_header_id IS NULL AND NEW.header_id IS NOT NULL THEN
    SET NEW.idp_header_id = NEW.header_id$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` int NOT NULL,
  `recipient_id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `message` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `module` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `read_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notifications`
--

INSERT INTO `notifications` (`id`, `recipient_id`, `user_id`, `title`, `message`, `module`, `type`, `status`, `is_read`, `read_at`, `created_at`) VALUES
(3, 82, NULL, NULL, 'CL #2 created for you by REYES, NEIL', 'CL', NULL, 'Unread', 0, NULL, '2026-04-23 11:56:34'),
(4, 889, NULL, NULL, 'CL #2 for AJUK, LAIDYLYN submitted by REYES, NEIL is awaiting your approval.', 'CL', NULL, 'Unread', 0, NULL, '2026-04-23 11:56:34');

-- --------------------------------------------------------

--
-- Table structure for table `positions`
--

CREATE TABLE `positions` (
  `id` int NOT NULL,
  `title` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `has_am` tinyint(1) NOT NULL DEFAULT '0',
  `department_id` int DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `positions`
--

INSERT INTO `positions` (`id`, `title`, `name`, `description`, `has_am`, `department_id`, `is_active`, `created_at`) VALUES
(1, 'Cards Operations Staff', 'Cards Operations Staff', NULL, 0, 15, 1, NULL),
(2, 'Customer Service Specialist', 'Customer Service Specialist', NULL, 0, 6, 1, NULL),
(3, 'Cashiering & Medical Data Encoder', 'Cashiering & Medical Data Encoder', NULL, 0, 22, 1, NULL),
(4, 'Claims Processor', 'Claims Processor', NULL, 0, 20, 1, NULL),
(5, 'Recruitment Specialist', 'Recruitment Specialist', NULL, 0, 10, 1, NULL),
(6, 'Sr. Claims Processor', 'Sr. Claims Processor', NULL, 0, 20, 1, NULL),
(7, 'Telemed Doctor', 'Telemed Doctor', NULL, 0, 21, 1, NULL),
(8, 'Operations Supervisor', 'Operations Supervisor', NULL, 0, 20, 1, NULL),
(9, 'Reimbursement Claims Analyst', 'Reimbursement Claims Analyst', NULL, 0, 20, 1, NULL),
(10, 'PayMate Merchant Services Assistant', 'PayMate Merchant Services Assistant', NULL, 0, 15, 1, NULL),
(11, 'Sr. Accounting Specialist - Billing', 'Sr. Accounting Specialist - Billing', NULL, 0, 24, 1, NULL),
(12, 'Scanning Specialist', 'Scanning Specialist', NULL, 0, 20, 1, NULL),
(13, 'Sr. Customer Service Specialist', 'Sr. Customer Service Specialist', NULL, 0, 6, 1, NULL),
(14, 'Training Assistant', 'Training Assistant', NULL, 0, 26, 1, NULL),
(15, 'Workforce Analyst', 'Workforce Analyst', NULL, 0, 27, 1, NULL),
(16, 'QA Analyst', 'QA Analyst', NULL, 0, 6, 1, NULL),
(17, 'ICD Coder', 'ICD Coder', NULL, 0, 20, 1, NULL),
(18, 'Recruitment Lead', 'Recruitment Lead', NULL, 0, 10, 1, NULL),
(19, 'Collection Specialist', 'Collection Specialist', NULL, 0, 15, 1, NULL),
(20, 'Sr. Operations Supervisor', 'Sr. Operations Supervisor', NULL, 0, 6, 1, NULL),
(21, 'Claims Reimbursement Analyst', 'Claims Reimbursement Analyst', NULL, 0, 20, 1, NULL),
(22, 'Verification Specialist', 'Verification Specialist', NULL, 0, 15, 1, NULL),
(23, 'HR Officer ', 'HR Officer ', NULL, 0, 4, 1, NULL),
(24, 'Paymate Onboarding Assistant', 'Paymate Onboarding Assistant', NULL, 0, 15, 1, NULL),
(25, 'Sr. Product Trainer', 'Sr. Product Trainer', NULL, 0, 26, 1, NULL),
(26, 'Tele-med /Tele-consult Doctor', 'Tele-med /Tele-consult Doctor', NULL, 0, 21, 1, NULL),
(27, 'L1 IT Engineer', 'L1 IT Engineer', NULL, 0, 5, 1, NULL),
(28, 'HR Generalist', 'HR Generalist', NULL, 0, 4, 1, NULL),
(29, 'Asst. Operation Manager', 'Asst. Operation Manager', NULL, 0, 15, 1, NULL),
(30, 'Fraud & Authorization Analyst', 'Fraud & Authorization Analyst', NULL, 0, 15, 1, NULL),
(31, 'Admin Supervisor', 'Admin Supervisor', NULL, 0, 12, 1, NULL),
(32, 'Recruitment Associate', 'Recruitment Associate', NULL, 0, 10, 1, NULL),
(33, 'Workforce Manager', 'Workforce Manager', NULL, 0, 27, 1, NULL),
(34, 'Merchant Services Assistant', 'Merchant Services Assistant', NULL, 0, 15, 1, NULL),
(35, 'IMS Manager', 'IMS Manager', NULL, 0, 11, 1, NULL),
(36, 'L3 Network Engineer', 'L3 Network Engineer', NULL, 0, 5, 1, NULL),
(37, 'Clinic Supervisor', 'Clinic Supervisor', NULL, 0, 12, 1, NULL),
(38, 'Sr. HR Specialist', 'Sr. HR Specialist', NULL, 0, 4, 1, NULL),
(39, 'Medical Affairs Supervisor', 'Medical Affairs Supervisor', NULL, 0, 21, 1, NULL),
(40, 'Claims Pending and Validation Analyst', 'Claims Pending and Validation Analyst', NULL, 0, 20, 1, NULL),
(41, 'Operations Manager', 'Operations Manager', NULL, 0, 6, 1, NULL),
(42, 'Quality Analyst', 'Quality Analyst', NULL, 0, 6, 1, NULL),
(43, 'Finance Head', 'Finance Head', NULL, 0, 24, 1, NULL),
(44, 'Assistant to the Vice President - Operations', 'Assistant to the Vice President - Operations', NULL, 0, 6, 1, NULL),
(45, 'Cards Resolution Agent', 'Cards Resolution Agent', NULL, 0, 15, 1, NULL),
(46, 'OHI Support Agent', 'OHI Support Agent', NULL, 0, 6, 1, NULL),
(47, 'Data Analyst', 'Data Analyst', NULL, 0, 27, 1, NULL),
(48, 'Claims Support Specialist', 'Claims Support Specialist', NULL, 0, 20, 1, NULL),
(49, 'Product Trainer II', 'Product Trainer II', NULL, 0, 26, 1, NULL),
(50, 'Marketing and Social Media Coordinator', 'Marketing and Social Media Coordinator', NULL, 0, 28, 1, NULL),
(51, 'Paymate Marketing Staff', 'Paymate Marketing Staff', NULL, 0, 15, 1, NULL),
(52, 'Teleconsult Doctor', 'Teleconsult Doctor', NULL, 0, 21, 1, NULL),
(53, 'Admin Staff', 'Admin Staff', NULL, 0, 15, 1, NULL),
(54, 'Asst. Operartion Manager', 'Asst. Operartion Manager', NULL, 0, 20, 1, NULL),
(55, 'Scanning Pending Analyst', 'Scanning Pending Analyst', NULL, 0, 20, 1, NULL),
(56, 'Sr. Collection Specialist', 'Sr. Collection Specialist', NULL, 0, 15, 1, NULL),
(57, 'Sr. Operations  Manager', 'Sr. Operations  Manager', NULL, 0, 20, 1, NULL),
(58, 'IMS Compliance Officer', 'IMS Compliance Officer', NULL, 0, 11, 1, NULL),
(59, 'Onboarding Assistant', 'Onboarding Assistant', NULL, 0, 15, 1, NULL),
(60, 'HR Specialist', 'HR Specialist', NULL, 0, 4, 1, NULL),
(61, 'System Administrator', 'System Administrator', NULL, 0, 5, 1, NULL),
(62, 'Sales Associate', 'Sales Associate', NULL, 0, 28, 1, NULL),
(63, 'Payroll Assistant', 'Payroll Assistant', NULL, 0, 24, 1, NULL),
(64, 'Sr. Compensation and Benefits Specialist', 'Sr. Compensation and Benefits Specialist', NULL, 0, 24, 1, NULL),
(65, 'L1 IT Dialer', 'L1 IT Dialer', NULL, 0, 5, 1, NULL),
(66, 'Appointment Setter', 'Appointment Setter', NULL, 0, 15, 1, NULL),
(67, 'AI & Digital Application Developer', 'AI & Digital Application Developer', NULL, 0, 27, 1, NULL),
(68, 'Telemarketing Agent', 'Telemarketing Agent', NULL, 0, 15, 1, NULL),
(69, 'Sr. Claims Pending and Validation Analyst ', 'Sr. Claims Pending and Validation Analyst ', NULL, 0, 20, 1, NULL),
(70, 'Telesales Agent', 'Telesales Agent', NULL, 0, 15, 1, NULL),
(71, 'QA Supervisor', 'QA Supervisor', NULL, 0, 6, 1, NULL),
(72, 'Cash Management Officer', 'Cash Management Officer', NULL, 0, 24, 1, NULL),
(73, 'IT Supervisor', 'IT Supervisor', NULL, 0, 5, 1, NULL),
(74, 'Accounts Payable Specialist', 'Accounts Payable Specialist', NULL, 0, 24, 1, NULL),
(75, 'Chief Accountant', 'Chief Accountant', NULL, 0, 24, 1, NULL),
(76, 'Admin Assistant (Purchasing)', 'Admin Assistant (Purchasing)', NULL, 0, 12, 1, NULL),
(77, 'Admin Assistant', 'Admin Assistant', NULL, 0, 12, 1, NULL),
(78, 'Claims  Support Specialist', 'Claims  Support Specialist', NULL, 0, 20, 1, NULL),
(79, 'Medical Affairs Manager', 'Medical Affairs Manager', NULL, 0, 21, 1, NULL),
(80, 'Nurse Asisstant', 'Nurse Asisstant', NULL, 0, 12, 1, NULL),
(81, 'Payroll-Accounting Assistant', 'Payroll-Accounting Assistant', NULL, 0, 24, 1, NULL),
(82, 'Call Operator', 'Call Operator', NULL, 0, 15, 1, NULL),
(83, 'Rapid Response Specialist', 'Rapid Response Specialist', NULL, 0, 15, 1, NULL),
(84, 'Claims QA', 'Claims QA', NULL, 0, 20, 1, NULL),
(85, 'HR Assistant', 'HR Assistant', NULL, 0, 4, 1, NULL),
(86, 'Occupational Health Nurse', 'Occupational Health Nurse', NULL, 0, 12, 1, NULL),
(87, 'Sales Manager', 'Sales Manager', NULL, 0, 28, 1, NULL),
(88, 'Sr. Accounting Specialist', 'Sr. Accounting Specialist', NULL, 0, 24, 1, NULL),
(89, 'Jr. Admin Officer', 'Jr. Admin Officer', NULL, 0, 12, 1, NULL),
(90, 'Claims Reconciliation Analyst', 'Claims Reconciliation Analyst', NULL, 0, 20, 1, NULL),
(91, 'Human Resource Manager', 'Human Resource Manager', NULL, 0, 4, 1, NULL),
(92, 'Recruitment Coordinator', 'Recruitment Coordinator', NULL, 0, 10, 1, NULL),
(93, 'Dialer and Network Administrator', 'Dialer and Network Administrator', NULL, 0, 5, 1, NULL),
(94, 'Televerification Specialist (AUB)', 'Televerification Specialist (AUB)', NULL, 0, 15, 1, NULL),
(95, 'Internal Control & Compliance', 'Internal Control & Compliance', NULL, 0, 24, 1, NULL),
(96, 'Admin Specialist', 'Admin Specialist', NULL, 0, 12, 1, NULL),
(97, 'Financial Accountant', 'Financial Accountant', NULL, 0, 24, 1, NULL),
(98, 'Graphic Artist', 'Graphic Artist', NULL, 0, 15, 1, NULL),
(99, 'Recruitment Manager', 'Recruitment Manager', NULL, 0, 10, 1, NULL),
(100, 'Compensation and Benefits Administrator', 'Compensation and Benefits Administrator', NULL, 0, 24, 1, NULL),
(101, 'Information Technology Head and DPO', 'Information Technology Head and DPO', NULL, 0, 5, 1, NULL),
(102, 'Sr. Admin & Operations Manager', 'Sr. Admin & Operations Manager', NULL, 0, 12, 1, NULL);

--
-- Triggers `positions`
--
DELIMITER $$
CREATE TRIGGER `positions_bi_sync_compat` BEFORE INSERT ON `positions` FOR EACH ROW BEGIN
  IF NEW.title IS NULL OR NEW.title = '' THEN
    SET NEW.title = NEW.name$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `positions_bu_sync_compat` BEFORE UPDATE ON `positions` FOR EACH ROW BEGIN
  IF NEW.title IS NULL OR NEW.title = '' THEN
    SET NEW.title = NEW.name$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `position_competencies`
--

CREATE TABLE `position_competencies` (
  `position_id` int NOT NULL,
  `competency_id` int NOT NULL,
  `required_level` int DEFAULT NULL,
  `max_level_increment` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `position_competencies`
--

INSERT INTO `position_competencies` (`position_id`, `competency_id`, `required_level`, `max_level_increment`) VALUES
(2, 103, 3, NULL),
(2, 104, 3, NULL),
(2, 105, 3, NULL),
(2, 106, 3, NULL),
(2, 107, 3, NULL),
(2, 108, 3, NULL),
(2, 229, 3, NULL),
(2, 230, 3, NULL),
(2, 231, 3, NULL),
(2, 232, 3, NULL),
(2, 233, 3, NULL),
(2, 234, 3, NULL),
(2, 235, 3, NULL),
(4, 1, 3, NULL),
(4, 2, 3, NULL),
(4, 3, 3, NULL),
(4, 4, 3, NULL),
(4, 5, 3, NULL),
(4, 17, 3, NULL),
(4, 18, 3, NULL),
(4, 19, 3, NULL),
(4, 20, 3, NULL),
(4, 21, 3, NULL),
(4, 22, 3, NULL),
(4, 57, 2, NULL),
(4, 58, 2, NULL),
(4, 59, 2, NULL),
(4, 60, 2, NULL),
(4, 61, 2, NULL),
(4, 62, 2, NULL),
(5, 302, 3, NULL),
(5, 303, 3, NULL),
(5, 304, 4, NULL),
(5, 305, 3, NULL),
(5, 306, 3, NULL),
(6, 6, 3, NULL),
(6, 7, 3, NULL),
(6, 8, 3, NULL),
(6, 9, 3, NULL),
(6, 10, 3, NULL),
(6, 23, 3, NULL),
(6, 24, 3, NULL),
(6, 25, 3, NULL),
(6, 26, 3, NULL),
(6, 27, 3, NULL),
(6, 28, 3, NULL),
(6, 63, 3, NULL),
(6, 64, 3, NULL),
(6, 65, 3, NULL),
(6, 66, 3, NULL),
(6, 67, 3, NULL),
(6, 68, 3, NULL),
(6, 69, 1, NULL),
(8, 11, 3, NULL),
(8, 12, 3, NULL),
(8, 13, 3, NULL),
(8, 14, 3, NULL),
(8, 15, 3, NULL),
(8, 16, 3, NULL),
(8, 29, 4, NULL),
(8, 30, 4, NULL),
(8, 31, 4, NULL),
(8, 32, 4, NULL),
(8, 33, 4, NULL),
(8, 34, 4, NULL),
(8, 70, 3, NULL),
(8, 71, 4, NULL),
(8, 72, 4, NULL),
(8, 73, 4, NULL),
(8, 74, 4, NULL),
(8, 75, 3, NULL),
(8, 76, 4, NULL),
(8, 140, 3, NULL),
(8, 141, 3, NULL),
(8, 142, 3, NULL),
(8, 143, 3, NULL),
(8, 144, 3, NULL),
(8, 145, 3, NULL),
(8, 146, 4, NULL),
(8, 182, 3, NULL),
(8, 183, 3, NULL),
(8, 184, 3, NULL),
(8, 185, 3, NULL),
(8, 186, 3, NULL),
(8, 187, 3, NULL),
(8, 188, 3, NULL),
(8, 189, 3, NULL),
(8, 190, 3, NULL),
(8, 246, 3, NULL),
(8, 247, 3, NULL),
(8, 248, 3, NULL),
(8, 249, 3, NULL),
(8, 250, 3, NULL),
(8, 251, 3, NULL),
(8, 252, 3, NULL),
(8, 253, 3, NULL),
(8, 254, 3, NULL),
(8, 255, 3, NULL),
(12, 211, 3, NULL),
(12, 212, 3, NULL),
(12, 213, 3, NULL),
(12, 214, 3, NULL),
(12, 215, 3, NULL),
(12, 216, 3, NULL),
(13, 109, 3, NULL),
(13, 110, 3, NULL),
(13, 111, 3, NULL),
(13, 112, 3, NULL),
(13, 113, 3, NULL),
(13, 114, 3, NULL),
(13, 115, 3, NULL),
(13, 116, 3, NULL),
(13, 236, 3, NULL),
(13, 237, 3, NULL),
(13, 238, 3, NULL),
(13, 239, 3, NULL),
(13, 240, 3, NULL),
(13, 241, 3, NULL),
(13, 242, 3, NULL),
(13, 243, 3, NULL),
(13, 244, 3, NULL),
(13, 245, 3, NULL),
(17, 222, 3, NULL),
(17, 223, 3, NULL),
(17, 224, 3, NULL),
(17, 225, 3, NULL),
(17, 226, 3, NULL),
(17, 227, 3, NULL),
(17, 228, 3, NULL),
(20, 35, 4, NULL),
(20, 36, 4, NULL),
(20, 37, 4, NULL),
(20, 38, 4, NULL),
(20, 39, 4, NULL),
(20, 40, 4, NULL),
(20, 77, 5, NULL),
(20, 78, 5, NULL),
(20, 79, 5, NULL),
(20, 80, 5, NULL),
(20, 81, 4, NULL),
(20, 82, 4, NULL),
(20, 83, 5, NULL),
(20, 147, 4, NULL),
(20, 148, 4, NULL),
(20, 149, 4, NULL),
(20, 150, 4, NULL),
(20, 151, 3, NULL),
(20, 152, 3, NULL),
(20, 153, 4, NULL),
(20, 191, 4, NULL),
(20, 192, 4, NULL),
(20, 193, 4, NULL),
(20, 194, 4, NULL),
(20, 195, 4, NULL),
(20, 196, 4, NULL),
(20, 197, 4, NULL),
(20, 198, 4, NULL),
(20, 199, 4, NULL),
(20, 256, 4, NULL),
(20, 257, 4, NULL),
(20, 258, 4, NULL),
(20, 259, 4, NULL),
(20, 260, 4, NULL),
(20, 261, 4, NULL),
(20, 262, 4, NULL),
(20, 263, 3, NULL),
(20, 264, 4, NULL),
(20, 265, 3, NULL),
(32, 293, 1, NULL),
(32, 294, 2, NULL),
(32, 295, 3, NULL),
(32, 296, 3, NULL),
(32, 297, 2, NULL),
(36, 322, 4, NULL),
(36, 323, 3, NULL),
(36, 324, 4, NULL),
(36, 325, 3, NULL),
(36, 326, 4, NULL),
(41, 135, 3, NULL),
(41, 136, 3, NULL),
(41, 137, 3, NULL),
(41, 138, 3, NULL),
(41, 139, 3, NULL),
(41, 161, 4, NULL),
(41, 162, 4, NULL),
(41, 163, 4, NULL),
(41, 164, 4, NULL),
(41, 165, 3, NULL),
(41, 166, 3, NULL),
(41, 167, 4, NULL),
(41, 277, 4, NULL),
(41, 278, 4, NULL),
(41, 279, 4, NULL),
(41, 280, 4, NULL),
(41, 281, 4, NULL),
(41, 282, 4, NULL),
(41, 283, 4, NULL),
(41, 284, 4, NULL),
(41, 285, 3, NULL),
(41, 286, 3, NULL),
(41, 287, 4, NULL),
(41, 288, 4, NULL),
(41, 289, 4, NULL),
(41, 290, 4, NULL),
(41, 291, 4, NULL),
(41, 292, 4, NULL),
(71, 371, 3, NULL),
(71, 372, 3, NULL),
(71, 373, 2, NULL),
(71, 374, 2, NULL),
(71, 375, 2, NULL),
(71, 376, 3, NULL),
(73, 350, 3, NULL),
(73, 351, 3, NULL),
(73, 352, 3, NULL),
(73, 353, 2, NULL),
(73, 354, 3, NULL),
(73, 355, 3, NULL),
(73, 356, 3, NULL),
(73, 357, 4, NULL),
(73, 358, 4, NULL),
(73, 359, 5, NULL),
(93, 338, 4, NULL),
(93, 339, 4, NULL),
(93, 340, 4, NULL),
(93, 341, 4, NULL),
(93, 342, 4, NULL),
(93, 343, 4, NULL),
(93, 344, 4, NULL),
(93, 345, 4, NULL),
(93, 346, 4, NULL),
(93, 347, 4, NULL),
(93, 348, 4, NULL),
(93, 349, 4, NULL),
(99, 313, 3, NULL),
(99, 314, 3, NULL),
(99, 315, 3, NULL),
(99, 316, 3, NULL),
(99, 317, 5, NULL),
(101, 360, 4, NULL),
(101, 361, 4, NULL),
(101, 362, 5, NULL),
(101, 363, 4, NULL),
(101, 364, 4, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `recent_actions`
--

CREATE TABLE `recent_actions` (
  `id` int NOT NULL,
  `actor_id` int NOT NULL,
  `employee_id` int DEFAULT NULL,
  `cl_id` int DEFAULT NULL,
  `module` varchar(100) DEFAULT NULL,
  `action_type` varchar(100) DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `description` varchar(500) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `recent_actions`
--

INSERT INTO `recent_actions` (`id`, `actor_id`, `employee_id`, `cl_id`, `module`, `action_type`, `action`, `title`, `description`, `url`, `created_at`) VALUES
(1, 746, 82, 1, 'CL', 'CL_SUBMITTED', NULL, 'Created form for AJUK, LAIDYLYN', 'CL #1', '/cl/supervisor/review/1', '2026-04-23 11:46:48'),
(2, 746, 82, NULL, 'CL', 'CL_DELETED', NULL, 'Deleted CL for AJUK, LAIDYLYN', 'CL #1 (was in PENDING_AM status)', NULL, '2026-04-23 11:47:58'),
(3, 746, 82, 2, 'CL', 'CL_SUBMITTED', NULL, 'Created form for AJUK, LAIDYLYN', 'CL #2', '/cl/supervisor/review/2', '2026-04-23 11:56:06');

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` int NOT NULL,
  `name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`) VALUES
(1, 'Admin'),
(4, 'AM'),
(3, 'Employee'),
(2, 'HR'),
(6, 'Manager'),
(5, 'Supervisor');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int NOT NULL,
  `employee_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `employee_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `first_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `last_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('Employee','Supervisor','Manager','AM','HR','Admin') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Employee',
  `department_id` int DEFAULT NULL,
  `position_id` int DEFAULT NULL,
  `supervisor_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` datetime DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  `manager_id` int DEFAULT NULL COMMENT 'Assigned manager for this employee',
  `am_id` int DEFAULT NULL COMMENT 'Assigned assistant manager for this employee',
  `review_period_id` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `employee_id`, `name`, `employee_no`, `first_name`, `last_name`, `email`, `password`, `role`, `department_id`, `position_id`, `supervisor_id`, `is_active`, `created_at`, `updated_at`, `manager_id`, `am_id`, `review_period_id`) VALUES
(19, 'EMP-ADMIN-001', 'System Administrator', NULL, '', '', 'admin@futura.local', '$2b$10$JcnXhPgZWd/eqV/cuvfOF.H9WLLqIfgXA8m/VSgZSck5G5ZnX3bmW', 'Admin', 4, 10, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(21, 'EMP-HR-001', 'HR Manager', NULL, '', '', 'hrhm@gmail.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'HR', 6, 2, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(22, ' OP-MANAGER-1', 'Lebron James', NULL, '', '', 'lebronjames@gmail.com', '$2b$10$15cjgec9f0Y56LWoX3MfTO/wAENP5uGRp2RXmJkKKGMqFfXwP5BVS', 'Employee', 6, 2, '94', 1, NULL, '2026-04-21 11:16:13', 279, 23, 1),
(23, 'OP-ASS-MANAGER', 'Dwayne Wade', NULL, '', '', 'dwaynewade@gmail.com', '$2b$10$q9neUeiWc6RFwLJGw1gf6..OB14M9bEFe7IFiGNgWgZHuEuSFNtuy', 'AM', 6, 14, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(24, 'OP-SUP-1', 'Steph Curry', NULL, '', '', 'stephcurry@gmail.com', '$2b$10$HiTI8YkUHvvbMMAsU3fbBeQq78JrnSHhJv7vxm0c7QK43IuNWvQk6', 'Supervisor', 6, 13, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(25, 'OP-SUP-2', 'Kobe Paras', NULL, '', '', 'kobeparas@gmail.com', '$2b$10$UutIqkU9/JOW7iVQRtA93eZvUHaiCRZK7lNcXd8gTlH3fLmfkvAgO', 'Supervisor', 6, 14, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(26, 'OP-MANAGER-2', 'Chris Bosh', NULL, '', '', 'chrisbosh@gmail.com', '$2b$10$BF5iLRtMeIVY55/qKE863uMvwOBa9i238w8/fyzFMhDJxGQV80Xnm', 'Employee', 6, 15, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(29, 'OP-ASS-MANAGER-2', 'Kevin Durant', NULL, '', '', 'kevindurant@gmail.com', '$2b$10$9yPLzZIdCL7yDTfywpe0dOcsII8EbUi71c3y0Z73CFON3JurB1RAG', 'AM', 6, 14, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(43, 'CC-EMP-01', 'Hero Baceles', NULL, '', '', 'appdev@equicomservices.com', '$2b$10$/eeZ6yR5rafY1cUhZ7V43O52Fa4CzzBdVFxQe07A0mh2MvXoaofUm', 'Employee', 6, 15, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(44, 'ITSV1', 'ITSV ', NULL, '', '', 'itsv1@gmail.com', '$2b$10$v6Vwq1rZOjQ.FN2pghX17Okbzr6lC84VE6G8gyKCk7u4Z8jfHg7WS', 'Supervisor', 20, 11, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(45, 'SUP-CC-01', 'SUPERVISOR', NULL, '', '', 'supervisor@gmail.com', '$2b$10$1Zzh55D2PQF8Yx9zniDFUun8UxDwEdK.6MMBMpWi2oSgFndIUv32a', 'Supervisor', 6, 13, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(46, 'ASM-CC-01', 'Test ASSISTANT MANAGER', NULL, '', '', 'assistantmanager@gmail.com', '$2b$10$GriFnAx76gqygi0A5HRkgOsXRFXVSeaIbmSXry1kaYQe0IJ4tR5xq', 'AM', 6, 14, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(47, 'M-CC-011', 'Test Manager', NULL, '', '', 'manager@gmail.com', '$2b$10$SPuKNy.tTDGKynPrMNbUE.a5Gy.8zzge/IajQHgQmrwrJ1eNV./B2', 'Manager', 6, 13, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(48, 'EMP-01', 'TEST EMPLOYEE', NULL, '', '', 'employee@gmail.com', '$2b$10$oz.aYbMrkMfx57REUufMFuve3kyhnonuVxA.t9majmvWWjX2wKypG', 'Employee', 6, 15, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(49, 'HR-02', 'TESTING HR', NULL, '', '', 'hr@gmail.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'HR', 4, 10, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(55, 'ITM', 'IT MANAGER', NULL, '', '', 'itm@gmail.com', '$2b$10$DZfNMeNb3C55txA5qQVBKOSpZHZh9ov2jyImmCWHyquDqO4wqeOBC', 'Manager', 5, 11, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(56, 'EMP1', 'TEST1', NULL, '', '', 'try1@gmail.com', '$2b$10$ho9XWAbnhQfiQOnEhN1Z0upq4ExyTkg.g0EEYQJl5EPpv2iblzPVG', 'Employee', 6, 15, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(57, 'EMP2', 'TEST2', NULL, '', '', 'try2@gmail.com', '$2b$10$svCFvfu7Z5IRvkEfQXok8uurd/faMKcOgUjJPhyuGP23fAZaG.WFG', 'Employee', 6, 15, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(58, 'HR SV', 'hr sv', NULL, '', '', 'hrsv@gmail.com', '$2b$10$cnXn5APjZ2/dra5R9CihfOuMKNbIT3ZAG1z3KhFNqAFjm5enc9AW2', 'Supervisor', 4, 20, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(59, 'hrass', 'hr manager', NULL, '', '', 'hrmanager@gmail.com', '$2b$10$yy6g6TScdybrZPURbhQNKOgVNLrtTA8cMqdBaxHCVGZ82c78hiZ8S', 'Manager', 4, 20, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(60, 'hr ass1', 'hr ass1', NULL, '', '', 'hrass@gmail.com', '$2b$10$3JEy.YckUKKTLZa4CgUQcObPUsTRZn7NEQMjT13tL0/EI.rSYv0Wm', 'Employee', 4, 20, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(81, '125587', 'AGUSTIN, PRECIOUS PEARL', '', 'PRECIOUS PEARL', 'AGUSTIN', 'preciouspearl.agustin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 10, '366', 1, NULL, NULL, 194, 194, 2),
(82, '124270', 'AJUK, LAIDYLYN', '', 'LAIDYLYN', 'AJUK', 'laidylyn.ajuk@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '746', 1, NULL, '2026-04-23 10:56:04', 279, 889, 1),
(83, '122203', 'ALBERTO, ETHAN', '', 'ETHAN', 'ALBERTO', 'ethan.alberto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 11, '562', 1, NULL, NULL, 293, 293, NULL),
(84, '123663', 'ALDAY, IRMA', '', 'IRMA', 'ALDAY', 'irma.alday@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(85, '124271', 'ALFARO, ATHENA', '', 'ATHENA', 'ALFARO', 'athena.alfaro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(86, '125806', 'ALFONSO, JOHN JEFFERSON', '', 'JOHN JEFFERSON', 'ALFONSO', 'johnjefferson.alfonso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(87, '123640', 'ALIH, NIDZMA', '', 'NIDZMA', 'ALIH', 'nidzma.alih@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(88, '124994', 'ALIMOZAMAN, HANIA', '', 'HANIA', 'ALIMOZAMAN', 'hania.alimozaman@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(89, '124211', 'ALMONTE, ROGER KEN WAYNE', '', 'ROGER KEN WAYNE', 'ALMONTE', 'rogerkenwayne.almonte@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(90, '125417', 'ALOS, CATHLYN KAYE', '', 'CATHLYN KAYE', 'ALOS', 'cathlynkaye.alos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(91, '124029', 'ALVARADO, JOSE DERICK', '', 'JOSE DERICK', 'ALVARADO', 'josederick.alvarado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 2),
(92, '125251', 'ALYAWAN II, SERGS', '', 'SERGS', 'ALYAWAN II', 'sergs.alyawanii@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(93, '124810', 'AMARANTO, AIRESH', '', 'AIRESH', 'AMARANTO', 'airesh.amaranto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(94, '124220', 'AMARO, MONALIZA', '', 'MONALIZA', 'AMARO', 'monaliza.amaro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '867', 1, NULL, NULL, 342, 342, 2),
(95, '124980', 'AMBADANG, RECILDA', '', 'RECILDA', 'AMBADANG', 'recilda.ambadang@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '308', 1, NULL, NULL, 656, 656, 1),
(96, '125246', 'AMBROSIO, RACHEL', '', 'RACHEL', 'AMBROSIO', 'rachel.ambrosio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(97, '124275', 'AMORES, ROLIE ANN', '', 'ROLIE ANN', 'AMORES', 'rolieann.amores@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 1),
(98, '123189', 'ANDAL, ANDREA', '', 'ANDREA', 'ANDAL', 'andrea.andal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '869', 1, NULL, NULL, 256, 256, NULL),
(99, '124933', 'ANDAYA, SANDRA MAY', '', 'SANDRA MAY', 'ANDAYA', 'sandramay.andaya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(100, '125495', 'ANDO, GLENDA', '', 'GLENDA', 'ANDO', 'glenda.ando@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 8, '759', 1, NULL, NULL, 508, 508, 1),
(101, '125503', 'ANDRADA, ARIANNE  JULIENA', '', 'ARIANNE  JULIENA', 'ANDRADA', 'ariannejuliena.andrada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(102, '125117', 'ANDRES, ANNRELYN', '', 'ANNRELYN', 'ANDRES', 'annrelyn.andres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 26, 14, '893', 1, NULL, NULL, NULL, NULL, 1),
(103, '121930', 'ANDRES, MARY ROSE', '', 'MARY ROSE', 'ANDRES', 'maryrose.andres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '252', 1, NULL, NULL, 889, 889, NULL),
(104, '122742', 'ANGARA, JAYSON', '', 'JAYSON', 'ANGARA', 'jayson.angara@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, NULL),
(105, '120395', 'ANOLIN, QUEENY', '', 'QUEENY', 'ANOLIN', 'queeny.anolin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 15, '228', 1, NULL, NULL, NULL, NULL, NULL),
(106, '125284', 'ANTIQUIERA, SHERIELYN', '', 'SHERIELYN', 'ANTIQUIERA', 'sherielyn.antiquiera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 2),
(107, '123716', 'AQUINO, MELINDA', '', 'MELINDA', 'AQUINO', 'melinda.aquino@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 16, '518', 1, NULL, NULL, 279, 279, 1),
(108, '125471', 'ARABE, JANELLE', '', 'JANELLE', 'ARABE', 'janelle.arabe@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 1),
(109, '124549', 'ARAH, FATIMA', '', 'FATIMA', 'ARAH', 'fatima.arah@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(110, '125649', 'ARANETA, JOANA MARIE', '', 'JOANA MARIE', 'ARANETA', 'joanamarie.araneta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 17, '653', 1, NULL, NULL, 787, 787, 1),
(111, '125702', 'ARELA, MARIZ', '', 'MARIZ', 'ARELA', 'mariz.arela@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(112, '125711', 'ARGUEDO, ROSEL MARIE', '', 'ROSEL MARIE', 'ARGUEDO', 'roselmarie.arguedo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 1),
(113, '125689', 'ARIZALA, ELLA MAE', '', 'ELLA MAE', 'ARIZALA', 'ellamae.arizala@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 342, 342, 1),
(114, '123982', 'AROJADO, KRISTNA', '', 'KRISTNA', 'AROJADO', 'kristna.arojado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 2),
(115, '124678', 'AROY, JULIA MAE', '', 'JULIA MAE', 'AROY', 'juliamae.aroy@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 1),
(116, '124079', 'ASTARANI, ADZRIANIE', '', 'ADZRIANIE', 'ASTARANI', 'adzrianie.astarani@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 1),
(117, '122991', 'ATTUNAGA, HONEY GIRLIE', '', 'HONEY GIRLIE', 'ATTUNAGA', 'honeygirlie.attunaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, NULL),
(118, '123172', 'AUGUIS, CHARIE', '', 'CHARIE', 'AUGUIS', 'charie.auguis@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 10, 18, '118', 1, NULL, NULL, 893, 893, 2),
(119, '122043', 'AURINO, JUNALYN', '', 'JUNALYN', 'AURINO', 'junalyn.aurino@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(120, '125402', 'AWITEN, KATE', '', 'KATE', 'AWITEN', 'kate.awiten@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(121, '122365', 'AYALA, DONAVIE', '', 'DONAVIE', 'AYALA', 'donavie.ayala@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 20, '663', 1, NULL, NULL, 279, 279, 1),
(122, '124680', 'BABADILLA, MARVIN', '', 'MARVIN', 'BABADILLA', 'marvin.babadilla@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 1),
(123, '125671', 'BABIERA, MARIA CLEOFE', '', 'MARIA CLEOFE', 'BABIERA', 'mariacleofe.babiera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 1),
(124, '122012', 'BACOLOD, KAREN JANE', '', 'KAREN JANE', 'BACOLOD', 'karenjane.bacolod@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 16, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(125, '125225', 'BADANDO, JOHN PAUL', '', 'JOHN PAUL', 'BADANDO', 'johnpaul.badando@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 2),
(126, '124320', 'BAGAC, JESSA', '', 'JESSA', 'BAGAC', 'jessa.bagac@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '787', 1, NULL, NULL, 404, 404, 2),
(127, '125793', 'BAGACINA, JERALD', '', 'JERALD', 'BAGACINA', 'jerald.bagacina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(128, '124490', 'BALAIS, ALIZA MAE', '', 'ALIZA MAE', 'BALAIS', 'alizamae.balais@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 21, '812', 1, NULL, NULL, 388, 388, 2),
(129, '120784', 'BALAQUE, PAUL KEVIN', '', 'PAUL KEVIN', 'BALAQUE', 'paulkevin.balaque@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, NULL),
(130, '124750', 'BALBARINO, JESSICA', '', 'JESSICA', 'BALBARINO', 'jessica.balbarino@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(131, '123713', 'BALDE, JASON', '', 'JASON', 'BALDE', 'jason.balde@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '121', 1, NULL, NULL, 663, 663, 1),
(132, '125637', 'BALDONADO, MARY GRACE', '', 'MARY GRACE', 'BALDONADO', 'marygrace.baldonado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(133, '125023', 'BALDOVINO, PATRICIA JANICE', '', 'PATRICIA JANICE', 'BALDOVINO', 'patriciajanice.baldovino@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(134, '121901', 'BALILI, ANALYN', '', 'ANALYN', 'BALILI', 'analyn.balili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, NULL),
(135, '122558', 'BALLA, JOVIE', '', 'JOVIE', 'BALLA', 'jovie.balla@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 4, 23, '711', 1, NULL, '2026-04-23 10:46:08', NULL, NULL, NULL),
(136, '125754', 'BALLESTEROS, NICOLE ALYSA', '', 'NICOLE ALYSA', 'BALLESTEROS', 'nicolealysa.ballesteros@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 24, '366', 1, NULL, NULL, 194, 194, 2),
(137, '125289', 'BALTAZAR, JOHN MARC', '', 'JOHN MARC', 'BALTAZAR', 'johnmarc.baltazar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 2),
(138, '124824', 'BALUNSO, JHOSA', '', 'JHOSA', 'BALUNSO', 'jhosa.balunso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(139, '125288', 'BANAAG, JONALYN', '', 'JONALYN', 'BANAAG', 'jonalyn.banaag@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(140, '125556', 'BANASTON, WALTHER', '', 'WALTHER', 'BANASTON', 'walther.banaston@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(141, '120555', 'BANCOSTA, RICARDO', '', 'RICARDO', 'BANCOSTA', 'ricardo.bancosta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(142, '125713', 'BANDIVAS, MELANIE SHANE', '', 'MELANIE SHANE', 'BANDIVAS', 'melanieshane.bandivas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 8, '759', 1, NULL, NULL, 508, 508, 1),
(143, '125724', 'BANGIBAN, DARYL', '', 'DARYL', 'BANGIBAN', 'daryl.bangiban@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(144, '125748', 'BANTAL, JUSTINE', '', 'JUSTINE', 'BANTAL', 'justine.bantal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 1, '366', 1, NULL, NULL, 194, 194, 2),
(145, '123963', 'BAQUIRAN, MELIZA', '', 'MELIZA', 'BAQUIRAN', 'meliza.baquiran@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 2),
(146, '124159', 'BARAN, MARIA ERICA', '', 'MARIA ERICA', 'BARAN', 'mariaerica.baran@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 26, 25, '893', 1, NULL, NULL, NULL, NULL, 1),
(147, '124911', 'BARBADILLO, JANDY', '', 'JANDY', 'BARBADILLO', 'jandy.barbadillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(148, '124453', 'BARBERO, KATHY', '', 'KATHY', 'BARBERO', 'kathy.barbero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '220', 1, NULL, NULL, 342, 342, 1),
(149, '124289', 'BARBERO JR., JUDY', '', 'JUDY', 'BARBERO JR.', 'judy.barberojr.@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 1),
(150, '124834', 'BARCELONA, NALYN', '', 'NALYN', 'BARCELONA', 'nalyn.barcelona@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(151, '125140', 'BARROSO, CATHERINE GRACE', '', 'CATHERINE GRACE', 'BARROSO', 'catherinegrace.barroso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(152, '125670', 'BARSAGA, MARK REBB', '', 'MARK REBB', 'BARSAGA', 'markrebb.barsaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 1),
(153, '123330', 'BATIANCILA, PRINCESS', '', 'PRINCESS', 'BATIANCILA', 'princess.batiancila@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(154, '120174', 'BATIANCILA, LORRAINE', '', 'LORRAINE', 'BATIANCILA', 'lorraine.batiancila@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(155, '125071', 'BATINDAAN JR, MARLON', '', 'MARLON', 'BATINDAAN JR', 'marlon.batindaanjr@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 1),
(156, '124291', 'BATO, JANELLA', '', 'JANELLA', 'BATO', 'janella.bato@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 1),
(157, '123317', 'BATUA-AN, FATIMA SALAM', '', 'FATIMA SALAM', 'BATUA-AN', 'fatimasalam.batua-an@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, 1),
(158, '124846', 'BATUIGAS, ADEL', '', 'ADEL', 'BATUIGAS', 'adel.batuigas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(159, '125751', 'BATUYONG, ANGELICA', '', 'ANGELICA', 'BATUYONG', 'angelica.batuyong@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 2),
(160, '122589', 'BAUSIN, MIKE ANTHONY', '', 'MIKE ANTHONY', 'BAUSIN', 'mikeanthony.bausin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, NULL),
(161, '125768', 'BAUTISTA, VIANCA JOYCE', '', 'VIANCA JOYCE', 'BAUTISTA', 'viancajoyce.bautista@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(162, '125442', 'BAUTISTA, ANDRAE', '', 'ANDRAE', 'BAUTISTA', 'andrae.bautista@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(163, '125620', 'BAYLOSIS, JHEAN APRIL', '', 'JHEAN APRIL', 'BAYLOSIS', 'jheanapril.baylosis@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 2),
(164, '124936', 'BAYNA, JONNALYN', '', 'JONNALYN', 'BAYNA', 'jonnalyn.bayna@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(165, '125796', 'BELARDO, JADE', '', 'JADE', 'BELARDO', 'jade.belardo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(166, '122336', 'BELERMA, BERNADETTE', '', 'BERNADETTE', 'BELERMA', 'bernadette.belerma@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(167, '125063', 'BELGA, CATHERINE JOY', '', 'CATHERINE JOY', 'BELGA', 'catherinejoy.belga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(168, '125297', 'BELINA, CHRISTNER JEHANNE CYREN', '', 'CHRISTNER JEHANNE CYREN', 'BELINA', 'christnerjehannecyren.belina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(169, '124162', 'BENEDICTO, GRACE', '', 'GRACE', 'BENEDICTO', 'grace.benedicto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '475', 1, NULL, NULL, 787, 787, 1),
(170, '125004', 'BENITO, ALNASER', '', 'ALNASER', 'BENITO', 'alnaser.benito@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(171, '123941', 'BENSING, MA. RICA', '', 'MA. RICA', 'BENSING', 'ma.rica.bensing@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 2),
(172, '124689', 'BENSURTO, JONEL', '', 'JONEL', 'BENSURTO', 'jonel.bensurto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(173, '125419', 'BERCASIO, ALJHO MAY', '', 'ALJHO MAY', 'BERCASIO', 'aljhomay.bercasio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(174, '124443', 'BERGONIA  III, HERNANDO', '', 'HERNANDO', 'BERGONIA  III', 'hernando.bergoniaiii@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(175, '125217', 'BERJA, ROSABEL', '', 'ROSABEL', 'BERJA', 'rosabel.berja@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(176, '123989', 'BERMUDEZ, JESSAMIN', '', 'JESSAMIN', 'BERMUDEZ', 'jessamin.bermudez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '256', 1, NULL, NULL, 889, 889, 1),
(177, '124547', 'BERNALES, JOY', '', 'JOY', 'BERNALES', 'joy.bernales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 1),
(178, '125375', 'BERONIO, KENDRICK', '', 'KENDRICK', 'BERONIO', 'kendrick.beronio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(179, '125728', 'BERRIBER, MARGERY', '', 'MARGERY', 'BERRIBER', 'margery.berriber@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(180, '124294', 'BERTULFO, MA. CHESKA JOANNE', '', 'MA. CHESKA JOANNE', 'BERTULFO', 'ma.cheskajoanne.bertulfo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 1),
(181, '122817', 'BESA, KHAREN', '', 'KHAREN', 'BESA', 'kharen.besa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '867', 1, NULL, NULL, 342, 342, 1),
(182, '124901', 'BESAS, RETCHEL ANN', '', 'RETCHEL ANN', 'BESAS', 'retchelann.besas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 2),
(183, '124820', 'BICUA, VRIEN CHERIZ', '', 'VRIEN CHERIZ', 'BICUA', 'vriencheriz.bicua@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 10, 5, '118', 1, NULL, NULL, 893, 893, 2),
(184, '125584', 'BIGUERAS, HONEY', '', 'HONEY', 'BIGUERAS', 'honey.bigueras@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 28, '135', 1, NULL, NULL, 711, 711, 2),
(185, '125729', 'BIHAG, LEE ANN', '', 'LEE ANN', 'BIHAG', 'leeann.bihag@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(186, '125198', 'BILAOS, ROWENA', '', 'ROWENA', 'BILAOS', 'rowena.bilaos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(187, '124163', 'BILLANTE, JONNIS', '', 'JONNIS', 'BILLANTE', 'jonnis.billante@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 15, '228', 1, NULL, NULL, NULL, NULL, 1),
(188, '124069', 'BILLONES, FLORENCE', '', 'FLORENCE', 'BILLONES', 'florence.billones@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(189, '125597', 'BILO, MA. REIGNE JHUSTYN', '', 'MA. REIGNE JHUSTYN', 'BILO', 'ma.reignejhustyn.bilo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 2),
(190, '124799', 'BILOLO, WILSON', '', 'WILSON', 'BILOLO', 'wilson.bilolo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 2),
(191, '124863', 'BINUYA, MA. CRISTINA', '', 'MA. CRISTINA', 'BINUYA', 'ma.cristina.binuya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 2),
(192, '124804', 'BISO, KATHLEEN', '', 'KATHLEEN', 'BISO', 'kathleen.biso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 8, '243', 1, NULL, NULL, 663, 663, 2),
(193, '125580', 'BITUN, KATHERINE JOY', '', 'KATHERINE JOY', 'BITUN', 'katherinejoy.bitun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 2),
(194, '120016', 'BITUN, GEORGE JR.', '', 'GEORGE JR.', 'BITUN', 'george.bitun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 15, 29, '294', 1, NULL, NULL, NULL, NULL, NULL),
(195, '124020', 'BOBIS, ELLAMAE', '', 'ELLAMAE', 'BOBIS', 'ellamae.bobis@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 2),
(196, '123968', 'BOLANO, MICHAEL JOE', '', 'MICHAEL JOE', 'BOLANO', 'michaeljoe.bolano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '252', 1, NULL, NULL, 889, 889, 1),
(197, '125374', 'BON, TROY ANTONY', '', 'TROY ANTONY', 'BON', 'troyantony.bon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(198, '125794', 'BONGALA, ARNEL JR.', '', 'ARNEL JR.', 'BONGALA', 'arneljr..bongala@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(199, '124455', 'BONSATO, PRENCIS', '', 'PRENCIS', 'BONSATO', 'prencis.bonsato@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(200, '125805', 'BORBE, RONNIELYN', '', 'RONNIELYN', 'BORBE', 'ronnielyn.borbe@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(201, '123314', 'BORBON, MICHELLE MARIE', '', 'MICHELLE MARIE', 'BORBON', 'michellemarie.borbon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(202, '124829', 'BRIMON, JAYCEL', '', 'JAYCEL', 'BRIMON', 'jaycel.brimon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(203, '123504', 'BRIOSO, JAYSON', '', 'JAYSON', 'BRIOSO', 'jayson.brioso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 2),
(204, '125028', 'BRUN, ARIANE FAITH', '', 'ARIANE FAITH', 'BRUN', 'arianefaith.brun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 1),
(205, '125024', 'BRUTAS, ABIGAEL', '', 'ABIGAEL', 'BRUTAS', 'abigael.brutas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(206, '125189', 'BUCAD, VIVIEN', '', 'VIVIEN', 'BUCAD', 'vivien.bucad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 12, 31, '906', 1, NULL, NULL, NULL, NULL, 2),
(207, '125741', 'BUENAOBRA, MARILOU', '', 'MARILOU', 'BUENAOBRA', 'marilou.buenaobra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(208, '124507', 'BUHAIN, PIERRE ANGELI', '', 'PIERRE ANGELI', 'BUHAIN', 'pierreangeli.buhain@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(209, '124210', 'BULAHAN, FELY', '', 'FELY', 'BULAHAN', 'fely.bulahan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '656', 1, NULL, NULL, 787, 787, 2),
(210, '124843', 'BULILAN, GINALYN', '', 'GINALYN', 'BULILAN', 'ginalyn.bulilan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 2),
(211, '124230', 'BUROG, LARALAINE', '', 'LARALAINE', 'BUROG', 'laralaine.burog@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 1),
(212, '125386', 'BUSQUE, JAMES CHRISTIAN', '', 'JAMES CHRISTIAN', 'BUSQUE', 'jameschristian.busque@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 342, 342, 2),
(213, '125280', 'BUSTAMANTE, MIRAFE', '', 'MIRAFE', 'BUSTAMANTE', 'mirafe.bustamante@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 2),
(214, '124733', 'CABAL, DEBRAH', '', 'DEBRAH', 'CABAL', 'debrah.cabal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(215, '125685', 'CABALLERO, KATHLEEN MAE', '', 'KATHLEEN MAE', 'CABALLERO', 'kathleenmae.caballero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 10, 32, '118', 1, NULL, NULL, 893, 893, 1),
(216, '125790', 'CABRERA, ASHLIE CYRIL', '', 'ASHLIE CYRIL', 'CABRERA', 'ashliecyril.cabrera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(217, '125643', 'CABUSAS, MECHELLE', '', 'MECHELLE', 'CABUSAS', 'mechelle.cabusas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(218, '125238', 'CAJAYON, ANGELBERT', '', 'ANGELBERT', 'CAJAYON', 'angelbert.cajayon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 2),
(219, '124298', 'CALDERON, JESSELYN', '', 'JESSELYN', 'CALDERON', 'jesselyn.calderon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(220, '124299', 'CALDONA, CHEXTER', '', 'CHEXTER', 'CALDONA', 'chexter.caldona@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '867', 1, NULL, NULL, 342, 342, 1),
(221, '125771', 'CALIXTO, ATHENA JANEA', '', 'ATHENA JANEA', 'CALIXTO', 'athenajanea.calixto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(222, '125341', 'CALLAO, JIEJIE', '', 'JIEJIE', 'CALLAO', 'jiejie.callao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(223, '124653', 'CALONGE, ROSALIO JR.', '', 'ROSALIO JR.', 'CALONGE', 'rosaliojr..calonge@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(224, '124902', 'CALVEZ, MA. CELINA', '', 'MA. CELINA', 'CALVEZ', 'ma.celina.calvez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(225, '125687', 'CAMAY, CHELSEA', '', 'CHELSEA', 'CAMAY', 'chelsea.camay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 1),
(226, '124923', 'CAMBA, JEMAIMA', '', 'JEMAIMA', 'CAMBA', 'jemaima.camba@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(227, '125742', 'CAMPOS, JASMIN VERA', '', 'JASMIN VERA', 'CAMPOS', 'jasminvera.campos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 2),
(228, '123747', 'CANDELARIA, JOHN KENNETH', '', 'JOHN KENNETH', 'CANDELARIA', 'johnkenneth.candelaria@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 27, 33, NULL, 1, NULL, NULL, NULL, NULL, 1),
(229, '125149', 'CANDILANZA, ERIKA', '', 'ERIKA', 'CANDILANZA', 'erika.candilanza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(230, '123171', 'CANIEDO, JOHN CARLO', '', 'JOHN CARLO', 'CANIEDO', 'johncarlo.caniedo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 34, '366', 1, NULL, NULL, 194, 194, NULL),
(231, '125714', 'CANONIZADO, LLANA MAE', '', 'LLANA MAE', 'CANONIZADO', 'llanamae.canonizado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 1),
(232, '122983', 'CANTA, JENNIFER', '', 'JENNIFER', 'CANTA', 'jennifer.canta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, NULL),
(233, '124166', 'CAPUNO, JESSA I', '', 'JESSA I', 'CAPUNO', 'jessai.capuno@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 11, 35, NULL, 1, NULL, NULL, NULL, NULL, 1),
(234, '124227', 'CARIAGA, MICHAEL LEO', '', 'MICHAEL LEO', 'CARIAGA', 'michaelleo.cariaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 36, '900', 1, NULL, NULL, 900, 900, 1),
(235, '124887', 'CARILLO, REY MARVIN', '', 'REY MARVIN', 'CARILLO', 'reymarvin.carillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(236, '124232', 'CARILO, JESSICA MAE', '', 'JESSICA MAE', 'CARILO', 'jessicamae.carilo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(237, '123732', 'CARLA, GLENN CHRISTIAN', '', 'GLENN CHRISTIAN', 'CARLA', 'glennchristian.carla@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(238, '124304', 'CARONAN, LUVILYN', '', 'LUVILYN', 'CARONAN', 'luvilyn.caronan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 460, 460, 1),
(239, '124669', 'CARRERA, JEREMIAH', '', 'JEREMIAH', 'CARRERA', 'jeremiah.carrera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '126', 1, NULL, NULL, 787, 787, 1),
(240, '124107', 'CASA?A, JAMAICA', '', 'JAMAICA', 'CASA?A', 'jamaica.casa?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(241, '125179', 'CASTILLO, MARYCRIS', '', 'MARYCRIS', 'CASTILLO', 'marycris.castillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(242, '125007', 'CASTILLO, JEFFREY', '', 'JEFFREY', 'CASTILLO', 'jeffrey.castillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 1),
(243, '123942', 'CASTILLO, WENDYLYNE', '', 'WENDYLYNE', 'CASTILLO', 'wendylyne.castillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '121', 1, NULL, NULL, 663, 663, 2),
(244, '125531', 'CASTRO, MARY ROSE', '', 'MARY ROSE', 'CASTRO', 'maryrose.castro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(245, '125021', 'CASUNCAD, KIM ISRAEL', '', 'KIM ISRAEL', 'CASUNCAD', 'kimisrael.casuncad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '787', 1, NULL, NULL, 404, 404, 1),
(246, '125193', 'CASUYON, RENALYN', '', 'RENALYN', 'CASUYON', 'renalyn.casuyon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(247, '125664', 'CATE, RAYMOND', '', 'RAYMOND', 'CATE', 'raymond.cate@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(248, '125342', 'CATEMPO, MARITESS', '', 'MARITESS', 'CATEMPO', 'maritess.catempo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(249, '125333', 'CATUBAO, CHARLENE', '', 'CHARLENE', 'CATUBAO', 'charlene.catubao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 2),
(250, '124744', 'CATUBIG, ANGELA', '', 'ANGELA', 'CATUBIG', 'angela.catubig@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 2),
(251, '124308', 'CATUSALEM, BERNARDO', '', 'BERNARDO', 'CATUSALEM', 'bernardo.catusalem@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '388', 1, NULL, NULL, 404, 404, 1),
(252, '122357', 'CAUTON, MAUREEN', '', 'MAUREEN', 'CAUTON', 'maureen.cauton@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 20, '889', 1, NULL, NULL, 279, 279, NULL),
(253, '123516', 'CENDANA, NIKKI', '', 'NIKKI', 'CENDA?A', 'nikki.cenda?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 12, 37, '906', 1, NULL, '2026-04-15 09:10:28', NULL, NULL, 2),
(254, '123866', 'CENIZA, JOHN REY', '', 'JOHN REY', 'CENIZA', 'johnrey.ceniza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 2),
(255, '124457', 'CENIZAL, ANTONETTE', '', 'ANTONETTE', 'CENIZAL', 'antonette.cenizal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(256, '120276', 'CERVANTES, MARY GRACE', '', 'MARY GRACE', 'CERVANTES', 'marygrace.cervantes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 20, '889', 1, NULL, NULL, 279, 279, NULL),
(257, '123224', 'CHAN, MARY APRIL', '', 'MARY APRIL', 'CHAN', 'maryapril.chan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, NULL),
(258, '124036', 'CHICA, MARICAR KENNETH', '', 'MARICAR KENNETH', 'CHICA', 'maricarkenneth.chica@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '889', 1, NULL, NULL, 279, 279, 2),
(259, '125737', 'CHIONG, MA. TERESA', '', 'MA. TERESA', 'CHIONG', 'ma.teresa.chiong@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(260, '125351', 'CIOCSON, MARICRIS', '', 'MARICRIS', 'CIOCSON', 'maricris.ciocson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(261, '125611', 'COBAR, JANIE MAE', '', 'JANIE MAE', 'COBAR', 'janiemae.cobar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(262, '125045', 'COMENDADOR, ANDREW', '', 'ANDREW', 'COMENDADOR', 'andrew.comendador@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 38, '135', 1, NULL, '2026-04-23 11:44:43', 711, NULL, 1),
(263, '123769', 'CONCEPCION, LOYDA', '', 'LOYDA', 'CONCEPCION', 'loyda.concepcion@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 1),
(264, '120643', 'CONCEPCION, KIMBERLY TRISHA', '', 'KIMBERLY TRISHA', 'CONCEPCION', 'kimberlytrisha.concepcion@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '194', 1, NULL, NULL, NULL, NULL, NULL),
(265, '125756', 'CONDE, JAYSON', '', 'JAYSON', 'CONDE', 'jayson.conde@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(266, '125555', 'CONDENO, QUEENIE', '', 'QUEENIE', 'CONDENO', 'queenie.condeno@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(267, '124797', 'CONTEJINO, ARIS', '', 'ARIS', 'CONTEJINO', 'aris.contejino@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 2),
(268, '124778', 'COPIAS, JOSELITO JR.', '', 'JOSELITO JR.', 'COPIAS', 'joselitojr..copias@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 2),
(269, '124311', 'CORALDE, MIKAELA', '', 'MIKAELA', 'CORALDE', 'mikaela.coralde@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '867', 1, NULL, NULL, 342, 342, 1),
(270, '125613', 'CORONADO, JESSICA', '', 'JESSICA', 'CORONADO', 'jessica.coronado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(271, '125559', 'CORTAS, REALYN', '', 'REALYN', 'CORTAS', 'realyn.cortas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 2),
(272, '125000', 'CORTEZ, SHERMA', '', 'SHERMA', 'CORTEZ', 'sherma.cortez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(273, '125383', 'COYOCA, MELDILYN JUNE', '', 'MELDILYN JUNE', 'COYOCA', 'meldilynjune.coyoca@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(274, '123429', 'COZ, RACHELL ANNE', '', 'RACHELL ANNE', 'COZ', 'rachellanne.coz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 21, 39, '585', 1, NULL, NULL, 577, 577, 1),
(275, '125392', 'CREBILLO, JONALYN', '', 'JONALYN', 'CREBILLO', 'jonalyn.crebillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(276, '122622', 'CRISTOBAL, MICHELLE', '', 'MICHELLE', 'CRISTOBAL', 'michelle.cristobal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 16, '518', 1, NULL, NULL, 279, 279, NULL),
(277, '125326', 'CRUZ, ALEJANDRO JHON', '', 'ALEJANDRO JHON', 'CRUZ', 'alejandrojhon.cruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 40, '388', 1, NULL, NULL, 404, 404, 2),
(278, '124995', 'CRUZ, CHARMAINE', '', 'CHARMAINE', 'CRUZ', 'charmaine.cruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 1),
(279, '120396', 'CUBELO, ZARI MAE JOY', '', 'ZARI MAE JOY', 'CUBELO', 'neilreyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 6, 41, '294', 1, NULL, '2026-04-23 11:43:13', NULL, NULL, NULL),
(280, '122156', 'CUBELO JR., NAPOLEON', '', 'NAPOLEON', 'CUBELO JR.', 'napoleon.cubelojr.@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 15, '228', 1, NULL, NULL, NULL, NULL, NULL),
(281, '124312', 'CUEVA, RAVEN', '', 'RAVEN', 'CUEVA', 'raven.cueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(282, '124458', 'CUEVAS, SOPHIA', '', 'SOPHIA', 'CUEVAS', 'sophia.cuevas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '864', 1, NULL, NULL, 279, 279, 1),
(283, '124485', 'CURILAN, GABRIELLE ANDRIA', '', 'GABRIELLE ANDRIA', 'CURILAN', 'gabrielleandria.curilan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '181', 1, NULL, NULL, 867, 867, 1),
(284, '123602', 'CUTANDA, RODELYN', '', 'RODELYN', 'CUTANDA', 'rodelyn.cutanda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 2),
(285, '124584', 'DAEP, ANGEL', '', 'ANGEL', 'DAEP', 'angel.daep@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 1),
(286, '124891', 'DAGGUNG, SHEIHA', '', 'SHEIHA', 'DAGGUNG', 'sheiha.daggung@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 2);
INSERT INTO `users` (`id`, `employee_id`, `name`, `employee_no`, `first_name`, `last_name`, `email`, `password`, `role`, `department_id`, `position_id`, `supervisor_id`, `is_active`, `created_at`, `updated_at`, `manager_id`, `am_id`, `review_period_id`) VALUES
(287, '125786', 'DALANON, DANIEL ADRIAN', '', 'DANIEL ADRIAN', 'DALANON', 'danieladrian.dalanon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(288, '125436', 'DAMAGON, CHARLENE', '', 'CHARLENE', 'DAMAGON', 'charlene.damagon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(289, '125773', 'DAMASO, BERTRICK', '', 'BERTRICK', 'DAMASO', 'bertrick.damaso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(290, '125564', 'DAMIAN, ADRIAN VINCE', '', 'ADRIAN VINCE', 'DAMIAN', 'adrianvince.damian@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 1, '366', 1, NULL, NULL, 194, 194, 1),
(291, '122592', 'DAMPIOS, VENANCIA', '', 'VENANCIA', 'DAMPIOS', 'venancia.dampios@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 252, 252, NULL),
(292, '124630', 'DAWAT, LOUIE', '', 'LOUIE', 'DAWAT', 'louie.dawat@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 42, '518', 1, NULL, NULL, 663, 663, 1),
(293, '125494', 'DE GUZMAN, MONIQUE KRISTINE', '', 'MONIQUE KRISTINE', 'DE GUZMAN', 'moniquekristine.deguzman@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 24, 43, NULL, 1, NULL, NULL, NULL, NULL, 1),
(294, '125493', 'DE GUZMAN, MICHAEL', '', 'MICHAEL', 'DE GUZMAN', 'michael.deguzman@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 6, 44, NULL, 1, NULL, NULL, NULL, NULL, 1),
(295, '125062', 'DE GUZMAN, JULIUS', '', 'JULIUS', 'DE GUZMAN', 'julius.deguzman@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 45, '725', 1, NULL, NULL, 194, 194, 1),
(296, '122722', 'DE GUZMAN, ELLEX MAE', '', 'ELLEX MAE', 'DE GUZMAN', 'ellexmae.deguzman@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, NULL),
(297, '125712', 'DE JESUS, MARVIN', '', 'MARVIN', 'DE JESUS', 'marvin.dejesus@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 15, '228', 1, NULL, NULL, NULL, NULL, 1),
(298, '125529', 'DE LARA, JOHN MICHAEL', '', 'JOHN MICHAEL', 'DE LARA', 'johnmichael.delara@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 460, 460, 1),
(299, '124999', 'DE VEAS, MARIZ', '', 'MARIZ', 'DE VEAS', 'mariz.deveas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(300, '124319', 'DEL MUNDO, MARY ANNE', '', 'MARY ANNE', 'DEL MUNDO', 'maryanne.delmundo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1),
(301, '125804', 'DEL ROSARIO, ARIEL', '', 'ARIEL', 'DEL ROSARIO', 'ariel.delrosario@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 15, '228', 1, NULL, NULL, NULL, NULL, 2),
(302, '124483', 'DELA CALZADA, HARRY', '', 'HARRY', 'DELA CALZADA', 'harry.delacalzada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '302', 1, NULL, NULL, 350, 350, 1),
(303, '125757', 'DELA CRUZ, ALIZANDRO MIGUEL', '', 'ALIZANDRO MIGUEL', 'DELA CRUZ', 'alizandromiguel.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 46, '701', 1, NULL, NULL, 342, 342, 2),
(304, '125692', 'DELA CRUZ, EMELY', '', 'EMELY', 'DELA CRUZ', 'emely.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1),
(305, '125474', 'DELA CRUZ, GIO', '', 'GIO', 'DELA CRUZ', 'gio.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 1),
(306, '125387', 'DELA CRUZ, ERICA', '', 'ERICA', 'DELA CRUZ', 'erica.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 342, 342, 2),
(307, '124545', 'DELA CRUZ, JOHN MICHAEL', '', 'JOHN MICHAEL', 'DELA CRUZ', 'johnmichael.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 47, '228', 1, NULL, NULL, NULL, NULL, 1),
(308, '124169', 'DELA CRUZ, PRECIOUS PIA', '', 'PRECIOUS PIA', 'DELA CRUZ', 'preciouspia.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '656', 1, NULL, NULL, 787, 787, 1),
(309, '123501', 'DELA CRUZ, JOHN PAUL', '', 'JOHN PAUL', 'DELA CRUZ', 'johnpaul.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '252', 1, NULL, NULL, 889, 889, 2),
(310, '122245', 'DELA CRUZ, MAJELLE', '', 'MAJELLE', 'DELA CRUZ', 'majelle.delacruz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, NULL),
(311, '125782', 'DELA PASION, HERSY', '', 'HERSY', 'DELA PASION', 'hersy.delapasion@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(312, '124908', 'DELA PENA, JONALYN', '', 'JONALYN', 'DELA PENA', 'jonalyn.delapena@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(313, '124170', 'DELA PENA, SALVACION', '', 'SALVACION', 'DELA PENA', 'salvacion.delapena@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '656', 1, NULL, NULL, 787, 787, 1),
(314, '125487', 'DELA ROSA, JELLY JOY', '', 'JELLY JOY', 'DELA ROSA', 'jellyjoy.delarosa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 48, '388', 1, NULL, NULL, NULL, NULL, 1),
(315, '123060', 'DELA ROSA, JERIH JEAN', '', 'JERIH JEAN', 'DELA ROSA', 'jerihjean.delarosa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, NULL),
(316, '125560', 'DELOS REYES, CHRISTIAN', '', 'CHRISTIAN', 'DELOS REYES', 'christian.delosreyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(317, '122400', 'DELOS SANTOS, NESTOR JR.', '', 'NESTOR JR.', 'DELOS SANTOS', 'nestorjr.delossantos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 42, '252', 1, NULL, NULL, 889, 889, NULL),
(318, '124770', 'DEMIN, ESSAME ALTHEA', '', 'ESSAME ALTHEA', 'DEMIN', 'essamealthea.demin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(319, '124007', 'DEPALOMA, VINJE', '', 'VINJE', 'DEPALOMA', 'vinje.depaloma@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 26, 49, '893', 1, NULL, NULL, NULL, NULL, 2),
(320, '120875', 'DESPI, JEREMIAH JAY', '', 'JEREMIAH JAY', 'DESPI', 'jeremiahjay.despi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 8, '194', 1, NULL, NULL, 294, 294, NULL),
(321, '125491', 'DEUDA, ANDREA MARIE', '', 'ANDREA MARIE', 'DEUDA', 'andreamarie.deuda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 1),
(322, '125001', 'DIANO, RACHEL JOY', '', 'RACHEL JOY', 'DIANO', 'racheljoy.diano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 1),
(323, '122013', 'DIAZ, PRECEL', '', 'PRECEL', 'DIAZ', 'precel.diaz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '256', 1, NULL, NULL, 889, 889, NULL),
(324, '125229', 'DIONISIO, MERRY GRACE', '', 'MERRY GRACE', 'DIONISIO', 'merrygrace.dionisio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(325, '125758', 'DIZON, JOHN ANFERNEE', '', 'JOHN ANFERNEE', 'DIZON', 'johnanfernee.dizon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(326, '125190', 'DIZON, RICH CHARLES DAVE', '', 'RICH CHARLES DAVE', 'DIZON', 'richcharlesdave.dizon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 2),
(327, '124651', 'DIZON, ANGELIE', '', 'ANGELIE', 'DIZON', 'angelie.dizon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(328, '124967', 'DOLOR, DEMY JILL', '', 'DEMY JILL', 'DOLOR', 'demyjill.dolor@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(329, '123688', 'DOM, KIMVER JOHN', '', 'KIMVER JOHN', 'DOM', 'kimverjohn.dom@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(330, '124857', 'DOMASIN, MARISSA', '', 'MARISSA', 'DOMASIN', 'marissa.domasin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 2),
(331, '125744', 'DOMINGO, KAYLA ERICA', '', 'KAYLA ERICA', 'DOMINGO', 'kaylaerica.domingo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 28, 50, '437', 1, NULL, NULL, 639, 639, 2),
(332, '123625', 'DOMINGUEZ, MARIA REGINA', '', 'MARIA REGINA', 'DOMINGUEZ', 'mariaregina.dominguez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '258', 1, NULL, NULL, 889, 889, 1),
(333, '124323', 'DONDONAYOS, MARY GRACE', '', 'MARY GRACE', 'DONDONAYOS', 'marygrace.dondonayos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '126', 1, NULL, NULL, 787, 787, 1),
(334, '123319', 'DORADO, JAN CLAIRE', '', 'JAN CLAIRE', 'DORADO', 'janclaire.dorado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(335, '125646', 'DORONIO, CHRISTIAN', '', 'CHRISTIAN', 'DORONIO', 'christian.doronio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(336, '125750', 'DUBLIN, JOAN', '', 'JOAN', 'DUBLIN', 'joan.dublin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 2),
(337, '124516', 'DULALAS, MARGIE', '', 'MARGIE', 'DULALAS', 'margie.dulalas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(338, '124493', 'DUMAG, ARVIN', '', 'ARVIN', 'DUMAG', 'arvin.dumag@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(339, '125192', 'DUQUE, CARLOS MIGUEL', '', 'CARLOS MIGUEL', 'DUQUE', 'carlosmiguel.duque@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '239', 1, NULL, NULL, 787, 787, 2),
(340, '124504', 'ECARANUM, DAN JOSHUA', '', 'DAN JOSHUA', 'ECARANUM', 'danjoshua.ecaranum@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(341, '123672', 'ELECO, MARK DANIEL', '', 'MARK DANIEL', 'ELECO', 'markdaniel.eleco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(342, '124172', 'ELIZARDO, MA. BETTY', '', 'MA. BETTY', 'ELIZARDO', 'ma.betty.elizardo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 6, 29, '279', 1, NULL, NULL, 294, 294, 1),
(343, '124459', 'ELNAR, ROCILYN', '', 'ROCILYN', 'ELNAR', 'rocilyn.elnar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '866', 1, NULL, NULL, 430, 430, 1),
(344, '124046', 'ELUDO, DONNA MAE', '', 'DONNA MAE', 'ELUDO', 'donnamae.eludo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(345, '124461', 'ENDAYA, RACHEL', '', 'RACHEL', 'ENDAYA', 'rachel.endaya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '510', 1, NULL, NULL, 787, 787, 1),
(346, '125755', 'ENELO, MARC CHRISTIAN', '', 'MARC CHRISTIAN', 'ENELO', 'marcchristian.enelo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 51, '366', 1, NULL, NULL, 194, 194, 2),
(347, '124173', 'ENERIA, CLARIE MAY', '', 'CLARIE MAY', 'ENERIA', 'clariemay.eneria@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '510', 1, NULL, NULL, 787, 787, 1),
(348, '125778', 'ENRILE, RENELYN', '', 'RENELYN', 'ENRILE', 'renelyn.enrile@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(349, '125736', 'ERE?O, JOHN ISAC', '', 'JOHN ISAC', 'ERE?O', 'johnisac.ere?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(350, '123237', 'ERE?O, KRISTAL JANE', '', 'KRISTAL JANE', 'ERE?O', 'kristaljane.ere?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 20, '663', 1, NULL, NULL, 279, 279, 1),
(351, '125739', 'ERONICO, IRISH LEIGH', '', 'IRISH LEIGH', 'ERONICO', 'irishleigh.eronico@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(352, '125511', 'ERRO, MARJORIE', '', 'MARJORIE', 'ERRO', 'marjorie.erro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(353, '124098', 'ESCABARTE, LAARNI', '', 'LAARNI', 'ESCABARTE', 'laarni.escabarte@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 2),
(354, '124216', 'ESPANO JR, RUBEN', '', 'RUBEN', 'ESPANO JR', 'ruben.espanojr@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '390', 1, NULL, NULL, 388, 388, 2),
(355, '124242', 'ESPINOSA, EVELYN', '', 'EVELYN', 'ESPINOSA', 'evelyn.espinosa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 1),
(356, '125759', 'ESPIRITU, JANN REIN MART', '', 'JANN REIN MART', 'ESPIRITU', 'jannreinmart.espiritu@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(357, '124959', 'ESQUIERDO, JESSA', '', 'JESSA', 'ESQUIERDO', 'jessa.esquierdo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(358, '125290', 'ESTEVES, MARY ANN', '', 'MARY ANN', 'ESTEVES', 'maryann.esteves@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(359, '125723', 'ESTOISTA, RACQUEL', '', 'RACQUEL', 'ESTOISTA', 'racquel.estoista@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 22, 8, '475', 1, NULL, NULL, 787, 787, 1),
(360, '120062', 'ESTRADA, EMILY', '', 'EMILY', 'ESTRADA', 'emily.estrada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 13, '320', 1, NULL, NULL, 194, 194, NULL),
(361, '124915', 'ESTROPIA, JIRAH', '', 'JIRAH', 'ESTROPIA', 'jirah.estropia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(362, '123522', 'EUSEBIO, MELLY ROSE', '', 'MELLY ROSE', 'EUSEBIO', 'mellyrose.eusebio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 2),
(363, '125477', 'EUSUYA, JEZRYL', '', 'JEZRYL', 'EUSUYA', 'jezryl.eusuya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(364, '125235', 'EVANGELISTA, JOMAR', '', 'JOMAR', 'EVANGELISTA', 'jomar.evangelista@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 2),
(365, '125534', 'FABELLA, GLENALYN', '', 'GLENALYN', 'FABELLA', 'glenalyn.fabella@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 1),
(366, '121832', 'FABIAN, MELANIE', '', 'MELANIE', 'FABIAN', 'melanie.fabian@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 15, 8, '194', 1, NULL, NULL, 294, 294, NULL),
(367, '125563', 'FACTORAN, RENZ JOSEPH', '', 'RENZ JOSEPH', 'FACTORAN', 'renzjoseph.factoran@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 45, '725', 1, NULL, NULL, 194, 194, 1),
(368, '123969', 'FACUN, BERNIE', '', 'BERNIE', 'FACUN', 'bernie.facun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '252', 1, NULL, NULL, 889, 889, 2),
(369, '124213', 'FAJARDO, HELEN MARIE', '', 'HELEN MARIE', 'FAJARDO', 'helenmarie.fajardo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '390', 1, NULL, NULL, 388, 388, 1),
(370, '124973', 'FEBRIN, CHRISTOPHER', '', 'CHRISTOPHER', 'FEBRIN', 'christopher.febrin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 1, '366', 1, NULL, NULL, 194, 194, 1),
(371, '124691', 'FERNANDEZ, MARY GRACE', '', 'MARY GRACE', 'FERNANDEZ', 'marygrace.fernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 1),
(372, '124462', 'FERNANDEZ, RICHELL', '', 'RICHELL', 'FERNANDEZ', 'richell.fernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(373, '122529', 'FERNANDEZ, JUSTINE', '', 'JUSTINE', 'FERNANDEZ', 'justine.fernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(374, '124175', 'FERRER, JERALDINE', '', 'JERALDINE', 'FERRER', 'jeraldine.ferrer@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(375, '125571', 'FERRER JR., EDUARDO', '', 'EDUARDO', 'FERRER JR.', 'eduardo.ferrerjr.@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 52, '585', 1, NULL, NULL, 577, 577, 2),
(376, '124334', 'FLAUTA, CARMELLA', '', 'CARMELLA', 'FLAUTA', 'carmella.flauta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(377, '124966', 'FLOR, RAYMOND', '', 'RAYMOND', 'FLOR', 'raymond.flor@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(378, '125109', 'FLORES, HONEY RUTH KRISTINE', '', 'HONEY RUTH KRISTINE', 'FLORES', 'honeyruthkristine.flores@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '126', 1, NULL, NULL, 787, 787, 1),
(379, '124660', 'FLORES, CHRISTIAN JAY', '', 'CHRISTIAN JAY', 'FLORES', 'christianjay.flores@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 1),
(380, '124059', 'FLORES, STRAWBERRY LOVE', '', 'STRAWBERRY LOVE', 'FLORES', 'strawberrylove.flores@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(381, '123294', 'FLORES, MC DAVE', '', 'MC DAVE', 'FLORES', 'mcdave.flores@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, 1),
(382, '124008', 'FORNIZA, JHERSSEY', '', 'JHERSSEY', 'FORNIZA', 'jherssey.forniza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '800', 1, NULL, NULL, 390, 390, 2),
(383, '125780', 'FORNOLES, RENA', '', 'RENA', 'FORNOLES', 'rena.fornoles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(384, '125799', 'FORTES, LOUELA', '', 'LOUELA', 'FORTES', 'louela.fortes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(385, '121720', 'FRANCIA, ZHARMAINE', '', 'ZHARMAINE', 'FRANCIA', 'zharmaine.francia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 53, '366', 1, NULL, NULL, 194, 194, NULL),
(386, '124463', 'FRANCISCO, HYACINTH', '', 'HYACINTH', 'FRANCISCO', 'hyacinth.francisco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(387, '124336', 'FRANCISCO, MARA', '', 'MARA', 'FRANCISCO', 'mara.francisco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(388, '124176', 'FRANCISCO, FATIMA', '', 'FATIMA', 'FRANCISCO', 'fatima.francisco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 20, 41, '404', 1, NULL, NULL, 294, 294, 1),
(389, '124774', 'FUERTE, MADDYLAINE', '', 'MADDYLAINE', 'FUERTE', 'maddylaine.fuerte@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 2),
(390, '121728', 'GABALES, MARK BOONE', '', 'MARK BOONE', 'GABALES', 'markboone.gabales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 20, 54, '388', 1, NULL, NULL, 404, 404, 1),
(391, '125163', 'GABUCAN, MARIEL', '', 'MARIEL', 'GABUCAN', 'mariel.gabucan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 1),
(392, '125595', 'GALLENES, RYAN', '', 'RYAN', 'GALLENES', 'ryan.gallenes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 55, '787', 1, NULL, NULL, 404, 404, 2),
(393, '125694', 'GALLEPOSO, MARY ROSE', '', 'MARY ROSE', 'GALLEPOSO', 'maryrose.galleposo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(394, '125760', 'GALON, CATHERINE', '', 'CATHERINE', 'GALON', 'catherine.galon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(395, '125802', 'GALVEZ, MARICAR', '', 'MARICAR', 'GALVEZ', 'maricar.galvez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(396, '120292', 'GAMUZARAN, ARNETTE', '', 'ARNETTE', 'GAMUZARAN', 'arnette.gamuzaran@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 56, '691', 1, NULL, NULL, 194, 194, NULL),
(397, '125779', 'GARCIA, DANICA', '', 'DANICA', 'GARCIA', 'danica.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(398, '125731', 'GARCIA, ADRIAN JOSH', '', 'ADRIAN JOSH', 'GARCIA', 'adrianjosh.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(399, '125721', 'GARCIA, EMMYLOU', '', 'EMMYLOU', 'GARCIA', 'emmylou.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 22, 8, '475', 1, NULL, NULL, 787, 787, 1),
(400, '125397', 'GARCIA, MAYLA', '', 'MAYLA', 'GARCIA', 'mayla.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, 2),
(401, '124621', 'GARCIA, RIZALDY', '', 'RIZALDY', 'GARCIA', 'rizaldy.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 1),
(402, '124613', 'GARCIA, IAN CASPER SMITH', '', 'IAN CASPER SMITH', 'GARCIA', 'iancaspersmith.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(403, '124339', 'GARCIA, CRISLANE', '', 'CRISLANE', 'GARCIA', 'crislane.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(404, '124155', 'GARCIA, PAULA ABEGAIL', '', 'PAULA ABEGAIL', 'GARCIA', 'paulaabegail.garcia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 20, 57, '294', 1, NULL, NULL, NULL, NULL, 1),
(405, '124699', 'GARE, RIZIEL ANN', '', 'RIZIEL ANN', 'GARE', 'rizielann.gare@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '302', 1, NULL, NULL, 350, 350, 1),
(406, '125663', 'GARLAND, JULIE DAN', '', 'JULIE DAN', 'GARLAND', 'juliedan.garland@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 1),
(407, '125603', 'GARLAND, ANGELA', '', 'ANGELA', 'GARLAND', 'angela.garland@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 2),
(408, '125695', 'GARMA, CLYDE', '', 'CLYDE', 'GARMA', 'clyde.garma@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(409, '123572', 'GARSULA, JERALYN', '', 'JERALYN', 'GARSULA', 'jeralyn.garsula@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '390', 1, NULL, NULL, 388, 388, 2),
(410, '124524', 'GASPAR, JAY-AR', '', 'JAY-AR', 'GASPAR', 'jay-ar.gaspar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(411, '125266', 'GAZA, MARILYN', '', 'MARILYN', 'GAZA', 'marilyn.gaza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, 2),
(412, '125788', 'GAZMEN, AIRA MAE', '', 'AIRA MAE', 'GAZMEN', 'airamae.gazmen@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(413, '124676', 'GEBULAN, BERNARD', '', 'BERNARD', 'GEBULAN', 'bernard.gebulan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 1),
(414, '125594', 'GELAGA, NEZA BING', '', 'NEZA BING', 'GELAGA', 'nezabing.gelaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 11, 58, '670', 1, NULL, NULL, 233, 233, 2),
(415, '125761', 'GENEROSO, MARK', '', 'MARK', 'GENEROSO', 'mark.generoso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(416, '124053', 'GENOGUIN, HOLLAND', '', 'HOLLAND', 'GENOGUIN', 'holland.genoguin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 2),
(417, '123592', 'GENOVA, ALYSSA MICHAELA', '', 'ALYSSA MICHAELA', 'GENOVA', 'alyssamichaela.genova@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 2),
(418, '125425', 'GENTILES, JESSEL', '', 'JESSEL', 'GENTILES', 'jessel.gentiles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 2),
(419, '125659', 'GERALDEZ, CYNTHIA', '', 'CYNTHIA', 'GERALDEZ', 'cynthia.geraldez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 60, '135', 1, NULL, NULL, 711, 711, 1),
(420, '124093', 'GIER, NIKKA MAE', '', 'NIKKA MAE', 'GIER', 'nikkamae.gier@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(421, '125537', 'GINES, SARAH MAY', '', 'SARAH MAY', 'GINES', 'sarahmay.gines@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(422, '125124', 'GOMEZ, MICHELLE', '', 'MICHELLE', 'GOMEZ', 'michelle.gomez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 1),
(423, '124344', 'GONAO, KRYSTAL MAE', '', 'KRYSTAL MAE', 'GONAO', 'krystalmae.gonao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, NULL, 1, NULL, NULL, 889, 889, 1),
(424, '124345', 'GONZAGA, RICAH', '', 'RICAH', 'GONZAGA', 'ricah.gonzaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1),
(425, '125403', 'GONZALES, ALEXYZ', '', 'ALEXYZ', 'GONZALES', 'alexyz.gonzales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(426, '124998', 'GONZALES, ANGELA', '', 'ANGELA', 'GONZALES', 'angela.gonzales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(427, '125216', 'GOPIO, MARY GRACE', '', 'MARY GRACE', 'GOPIO', 'marygrace.gopio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(428, '125789', 'GRANDE, GERAMAY CHRIS', '', 'GERAMAY CHRIS', 'GRANDE', 'geramaychris.grande@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 46, '701', 1, NULL, NULL, 342, 342, 2),
(429, '123536', 'GREGORIO, RALPH LAWRENCE', '', 'RALPH LAWRENCE', 'GREGORIO', 'ralphlawrence.gregorio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 61, '536', 1, NULL, NULL, 900, 900, 2),
(430, '124177', 'GRULLA, EDMON', '', 'EDMON', 'GRULLA', 'edmon.grulla@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 20, '787', 1, NULL, NULL, 404, 404, 1),
(431, '124710', 'GUINTO, PAULINE', '', 'PAULINE', 'GUINTO', 'pauline.guinto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 8, '508', 1, NULL, NULL, NULL, NULL, 2),
(432, '123759', 'GULAY, IMELDA', '', 'IMELDA', 'GULAY', 'imelda.gulay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(433, '125459', 'GUMARU, KLINE', '', 'KLINE', 'GUMARU', 'kline.gumaru@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(434, '125164', 'GUZAREM, RENALYN', '', 'RENALYN', 'GUZAREM', 'renalyn.guzarem@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 1),
(435, '125262', 'HADJILI, NABELA', '', 'NABELA', 'HADJILI', 'nabela.hadjili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '308', 1, NULL, NULL, 656, 656, 2),
(436, '125797', 'HALILI, JOSHUA', '', 'JOSHUA', 'HALILI', 'joshua.halili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(437, '124817', 'HANDA, ALDRENE MON', '', 'ALDRENE MON', 'HANDA', 'aldrenemon.handa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 28, 62, '639', 1, NULL, NULL, NULL, NULL, 2),
(438, '125253', 'HARUN, WILMA', '', 'WILMA', 'HARUN', 'wilma.harun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(439, '125593', 'HASIM, FATIMA YOUHNISA', '', 'FATIMA YOUHNISA', 'HASIM', 'fatimayouhnisa.hasim@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(440, '123254', 'HERMOSISIMA, ANA RITA', '', 'ANA RITA', 'HERMOSISIMA', 'anarita.hermosisima@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 1),
(441, '125746', 'HERNANDEZ, REIMALIN', '', 'REIMALIN', 'HERNANDEZ', 'reimalin.hernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 2),
(442, '125509', 'HERNANDEZ, RACHELLE', '', 'RACHELLE', 'HERNANDEZ', 'rachelle.hernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 63, '895', 1, NULL, NULL, NULL, NULL, 1),
(443, '124350', 'HERNANDEZ, ERNAN', '', 'ERNAN', 'HERNANDEZ', 'ernan.hernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '94', 1, NULL, NULL, 867, 867, 1),
(444, '124349', 'HERNANDEZ, ROYCE MARION', '', 'ROYCE MARION', 'HERNANDEZ', 'roycemarion.hernandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 1),
(445, '124662', 'HERONDA, CRISTINE', '', 'CRISTINE', 'HERONDA', 'cristine.heronda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 1),
(446, '125512', 'HONDONERO, CHRISTINE', '', 'CHRISTINE', 'HONDONERO', 'christine.hondonero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(447, '124135', 'HONORIO, PRINCESS ANGELA', '', 'PRINCESS ANGELA', 'HONORIO', 'princessangela.honorio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 1),
(448, '125628', 'HORCA, AISHA MAY', '', 'AISHA MAY', 'HORCA', 'aishamay.horca@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 889, 889, 2),
(449, '125684', 'HORMILLO, MARY ROSE ENRIQUETTA', '', 'MARY ROSE ENRIQUETTA', 'HORMILLO', 'maryroseenriquetta.hormillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(450, '122593', 'HOSMILLO, ANNALYN', '', 'ANNALYN', 'HOSMILLO', 'annalyn.hosmillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '535', 1, NULL, NULL, 889, 889, NULL),
(451, '125655', 'IBALE, MICHELLE', '', 'MICHELLE', 'IBALE', 'michelle.ibale@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(452, '125257', 'IBARRA, EMMANUEL', '', 'EMMANUEL', 'IBARRA', 'emmanuel.ibarra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(453, '124553', 'IBUYAT, NOAH', '', 'NOAH', 'IBUYAT', 'noah.ibuyat@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(454, '125787', 'IGAT, LYKA ROSE', '', 'LYKA ROSE', 'IGAT', 'lykarose.igat@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(455, '125762', 'IGLESIA, RIZ ANN', '', 'RIZ ANN', 'IGLESIA', 'rizann.iglesia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(456, '124351', 'IGNACIO, JHON PHILIP', '', 'JHON PHILIP', 'IGNACIO', 'jhonphilip.ignacio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(457, '125589', 'IMPERIO, ANDREA CATE', '', 'ANDREA CATE', 'IMPERIO', 'andreacate.imperio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 64, '895', 1, NULL, NULL, NULL, NULL, 2),
(458, '124352', 'INDICO, ALVIN', '', 'ALVIN', 'INDICO', 'alvin.indico@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 1),
(459, '124773', 'INSIGNE JR, HENRY', '', 'HENRY', 'INSIGNE JR', 'henry.insignejr@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(460, '124178', 'ISAAC, JOANNA MARIE', '', 'JOANNA MARIE', 'ISAAC', 'joannamarie.isaac@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 6, 29, '279', 1, NULL, NULL, 294, 294, 1),
(461, '125276', 'ITABLE, LOUIE LYN', '', 'LOUIE LYN', 'ITABLE', 'louielyn.itable@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(462, '125554', 'JACINTO, REVELYN', '', 'REVELYN', 'JACINTO', 'revelyn.jacinto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 2),
(463, '122906', 'JALEA, JECELYN', '', 'JECELYN', 'JALEA', 'jecelyn.jalea@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(464, '124939', 'JOSE, JEAN', '', 'JEAN', 'JOSE', 'jean.jose@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 65, '900', 1, NULL, NULL, 900, 900, 2),
(465, '122846', 'JOSE, JOHN JUDE', '', 'JOHN JUDE', 'JOSE', 'johnjude.jose@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 93, '536', 1, NULL, '2026-04-15 09:58:31', 663, 663, 1),
(466, '124179', 'JOSON, ARIANE ROSE', '', 'ARIANE ROSE', 'JOSON', 'arianerose.joson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '475', 1, NULL, NULL, 787, 787, 1),
(467, '125488', 'JOVILLANOS, MARK ANGELO', '', 'MARK ANGELO', 'JOVILLANOS', 'markangelo.jovillanos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 1),
(468, '123225', 'JUAN, ZARA MICAH', '', 'ZARA MICAH', 'JUAN', 'zaramicah.juan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, NULL),
(469, '125316', 'JUANETES, JULIE ANN', '', 'JULIE ANN', 'JUANETES', 'julieann.juanetes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(470, '125525', 'JUHAILI, FERDILYN', '', 'FERDILYN', 'JUHAILI', 'ferdilyn.juhaili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(471, '125627', 'JUMAO-AS, ANALOU', '', 'ANALOU', 'JUMAO-AS', 'analou.jumao-as@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(472, '124964', 'JUVEREZ, JHUDIE SYS', '', 'JHUDIE SYS', 'JUVEREZ', 'jhudiesys.juverez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1),
(473, '125492', 'KATIPUNAN, ALYSSA MARIE', '', 'ALYSSA MARIE', 'KATIPUNAN', 'alyssamarie.katipunan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 66, '194', 1, NULL, NULL, 194, 194, 1),
(474, '124509', 'KLING, SALAM', '', 'SALAM', 'KLING', 'salam.kling@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 27, 67, '228', 1, NULL, NULL, NULL, NULL, 1),
(475, '124180', 'LABO-LABO, LESLIE', '', 'LESLIE', 'LABO-LABO', 'leslie.labo-labo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 20, '787', 1, NULL, NULL, 404, 404, 1),
(476, '124354', 'LACSAMANA, JANE CHRISTINE', '', 'JANE CHRISTINE', 'LACSAMANA', 'janechristine.lacsamana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '347', 1, NULL, NULL, 787, 787, 1),
(477, '123799', 'LADE, CHRISTOPHER', '', 'CHRISTOPHER', 'LADE', 'christopher.lade@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(478, '125247', 'LADERA, ANNABEL', '', 'ANNABEL', 'LADERA', 'annabel.ladera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(479, '123853', 'LAGOC, KRIZZEL AMOR', '', 'KRIZZEL AMOR', 'LAGOC', 'krizzelamor.lagoc@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(480, '125752', 'LAGUERTA, KISHKA JOY', '', 'KISHKA JOY', 'LAGUERTA', 'kishkajoy.laguerta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 2),
(481, '125568', 'Laguindab, Isnairah', '', 'Isnairah', 'Laguindab', 'isnairah.laguindab@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 1),
(482, '125570', 'LAMION, MELIZA', '', 'MELIZA', 'LAMION', 'meliza.lamion@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(483, '124582', 'LANA, MATET', '', 'MATET', 'LANA', 'matet.lana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 1),
(484, '125781', 'LANGCO, ADAWIYA', '', 'ADAWIYA', 'LANGCO', 'adawiya.langco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(485, '125644', 'LAPINID, JOSHUA', '', 'JOSHUA', 'LAPINID', 'joshua.lapinid@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(486, '125785', 'LAPINIG, ALMA MAE', '', 'ALMA MAE', 'LAPINIG', 'almamae.lapinig@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 46, '701', 1, NULL, NULL, 342, 342, 2),
(487, '125800', 'LAROYA, LEODYS', '', 'LEODYS', 'LAROYA', 'leodys.laroya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(488, '125441', 'LAS PI?AS, KAREN KAYE', '', 'KAREN KAYE', 'LAS PI?AS', 'karenkaye.laspi?as@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 1),
(489, '124150', 'LASALA, ELAINE', '', 'ELAINE', 'LASALA', 'elaine.lasala@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 1),
(490, '123268', 'LASCO?A, ANECILLYN', '', 'ANECILLYN', 'LASCO?A', 'anecillyn.lasco?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 21, 39, '585', 1, NULL, NULL, 577, 577, 1),
(491, '125783', 'LASTIMOSA, MIGUEL', '', 'MIGUEL', 'LASTIMOSA', 'miguel.lastimosa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(492, '123644', 'LAUDE-CRUDA, APRIL JOY', '', 'APRIL JOY', 'LAUDE-CRUDA', 'apriljoy.laude-cruda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(493, '120416', 'LAURON, ROCHEL', '', 'ROCHEL', 'LAURON', 'rochel.lauron@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(494, '125336', 'LAVI?A, WENSEL', '', 'WENSEL', 'LAVI?A', 'wensel.lavi?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 2),
(495, '125033', 'LAYSON, RENEGADE', '', 'RENEGADE', 'LAYSON', 'renegade.layson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 68, '725', 1, NULL, NULL, 194, 194, 1),
(496, '124446', 'LAZARO, ROSEMAREY', '', 'ROSEMAREY', 'LAZARO', 'rosemarey.lazaro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 69, '388', 1, NULL, NULL, 404, 404, 1),
(497, '123803', 'LEGASPI, JANA KAY', '', 'JANA KAY', 'LEGASPI', 'janakay.legaspi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(498, '120047', 'LEGNES, IRIS JEAN', '', 'IRIS JEAN', 'LEGNES', 'irisjean.legnes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(499, '123754', 'LEONES, MARY QUEEN', '', 'MARY QUEEN', 'LEONES', 'maryqueen.leones@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 1),
(500, '123810', 'LEPON, PRETTY ROSE', '', 'PRETTY ROSE', 'LEPON', 'prettyrose.lepon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(501, '123654', 'LETRAN, DENNIS', '', 'DENNIS', 'LETRAN', 'dennis.letran@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(502, '124957', 'LIBRE, BEGIE', '', 'BEGIE', 'LIBRE', 'begie.libre@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(503, '125807', 'LIGOT, JOHN WARREN', '', 'JOHN WARREN', 'LIGOT', 'johnwarren.ligot@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 66, '194', 1, NULL, NULL, NULL, NULL, NULL),
(504, '122197', 'LINA, SHEILA', '', 'SHEILA', 'LINA', 'sheila.lina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, NULL),
(505, '124506', 'LISONDRA, ELIZABETH', '', 'ELIZABETH', 'LISONDRA', 'elizabeth.lisondra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '510', 1, NULL, NULL, 787, 787, 1),
(506, '124358', 'LIWANAG, JESSIE LLOYD', '', 'JESSIE LLOYD', 'LIWANAG', 'jessielloyd.liwanag@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 26, 14, '893', 1, NULL, NULL, NULL, NULL, 1),
(507, '125604', 'LLABAN, JOHN PAUL', '', 'JOHN PAUL', 'LLABAN', 'johnpaul.llaban@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 2),
(508, '124181', 'LLABRES, JAN KRISTOFFER', '', 'JAN KRISTOFFER', 'LLABRES', 'jankristoffer.llabres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 25, 29, '294', 1, NULL, NULL, NULL, NULL, 1),
(509, '123761', 'LLAGAS, NOAH', '', 'NOAH', 'LLAGAS', 'noah.llagas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(510, '124182', 'LLAMADO, JAEMARK SULLIMAN', '', 'JAEMARK SULLIMAN', 'LLAMADO', 'jaemarksulliman.llamado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 20, '787', 1, NULL, NULL, 404, 404, 1);
INSERT INTO `users` (`id`, `employee_id`, `name`, `employee_no`, `first_name`, `last_name`, `email`, `password`, `role`, `department_id`, `position_id`, `supervisor_id`, `is_active`, `created_at`, `updated_at`, `manager_id`, `am_id`, `review_period_id`) VALUES
(511, '122524', 'LOLARGA, MA JANICE', '', 'MA JANICE', 'LOLARGA', 'majanice.lolarga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '256', 1, NULL, NULL, 889, 889, NULL),
(512, '125727', 'LOTERO, KLEINT JOY', '', 'KLEINT JOY', 'LOTERO', 'kleintjoy.lotero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(513, '124500', 'LOZADA, KATHERINE', '', 'KATHERINE', 'LOZADA', 'katherine.lozada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(514, '122584', 'LUBAO, JACKIE LYN', '', 'JACKIE LYN', 'LUBAO', 'jackielyn.lubao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, NULL),
(515, '125087', 'LUCERO, RAYMOND', '', 'RAYMOND', 'LUCERO', 'raymond.lucero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(516, '123193', 'LUCIDO, GRACE', '', 'GRACE', 'LUCIDO', 'grace.lucido@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, NULL),
(517, '123653', 'LUMABAS, GREYLENDA', '', 'GREYLENDA', 'LUMABAS', 'greylenda.lumabas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 42, '518', 1, NULL, NULL, 279, 279, 1),
(518, '122139', 'LUMBANG, MARICEL', '', 'MARICEL', 'LUMBANG', 'maricel.lumbang@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 71, '279', 1, NULL, NULL, 294, 294, NULL),
(519, '124226', 'MAALAT, ARNOLD', '', 'ARNOLD', 'MAALAT', 'arnold.maalat@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 1),
(520, '125020', 'MAA?O, CHELSEA ANNE', '', 'CHELSEA ANNE', 'MAA?O', 'chelseaanne.maa?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(521, '125642', 'MABANO, ANN JELLO', '', 'ANN JELLO', 'MABANO', 'annjello.mabano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(522, '124767', 'MABASA, JOSEPH', '', 'JOSEPH', 'MABASA', 'joseph.mabasa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(523, '120836', 'MACABARE, ROSE ANN', '', 'ROSE ANN', 'MACABARE', 'roseann.macabare@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, NULL),
(524, '123786', 'MACALINAO, IRENE', '', 'IRENE', 'MACALINAO', 'irene.macalinao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 1),
(525, '120011', 'MACALINGA, GRACE', '', 'GRACE', 'MACALINGA', 'grace.macalinga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 24, 72, '562', 1, NULL, NULL, 293, 293, NULL),
(526, '124469', 'MACAPANAS, MARY ROSE', '', 'MARY ROSE', 'MACAPANAS', 'maryrose.macapanas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(527, '125651', 'MACAPAZ, KRIZALOR', '', 'KRIZALOR', 'MACAPAZ', 'krizalor.macapaz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(528, '124993', 'MACARAEG, MARLON', '', 'MARLON', 'MACARAEG', 'marlon.macaraeg@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 68, '725', 1, NULL, NULL, 194, 194, 1),
(529, '124183', 'MACARANAS, REYNALDO', '', 'REYNALDO', 'MACARANAS', 'reynaldo.macaranas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 29, 8, '906', 1, NULL, NULL, NULL, NULL, 1),
(530, '124619', 'MADERA, DARA JOY', '', 'DARA JOY', 'MADERA', 'darajoy.madera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(531, '125680', 'MADRIAGO, DUDE ANDREY', '', 'DUDE ANDREY', 'MADRIAGO', 'dudeandrey.madriago@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(532, '125704', 'MADRIDEO, NANETTE', '', 'NANETTE', 'MADRIDEO', 'nanette.madrideo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(533, '125138', 'MADRONA, LALAINE', '', 'LALAINE', 'MADRONA', 'lalaine.madrona@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 1),
(534, '124503', 'MAGALONG, RACQUEL', '', 'RACQUEL', 'MAGALONG', 'racquel.magalong@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '510', 1, NULL, NULL, 787, 787, 1),
(535, '121783', 'MAGALONG, ANGELLI-ANN', '', 'ANGELLI-ANN', 'MAGALONG', 'angelli-ann.magalong@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '256', 1, NULL, NULL, 889, 889, NULL),
(536, '121420', 'MAGAYON, AREL', '', 'AREL', 'MAGAYON', 'arel.magayon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 5, 73, '900', 1, NULL, NULL, 900, 900, NULL),
(537, '125439', 'MAGSIGAY, MARIA LORELIE', '', 'MARIA LORELIE', 'MAGSIGAY', 'marialorelie.magsigay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(538, '125656', 'MAHUSAY, JEANETTE', '', 'JEANETTE', 'MAHUSAY', 'jeanette.mahusay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(539, '124862', 'MAJINDI, HAIFA', '', 'HAIFA', 'MAJINDI', 'haifa.majindi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '510', 1, NULL, NULL, 787, 787, 2),
(540, '125767', 'MALE, MARK JOHN', '', 'MARK JOHN', 'MALE', 'markjohn.male@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(541, '125422', 'MALENAB, FRANCIS JOHN', '', 'FRANCIS JOHN', 'MALENAB', 'francisjohn.malenab@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(542, '125294', 'MALIGO, JENNY', '', 'JENNY', 'MALIGO', 'jenny.maligo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 2),
(543, '125605', 'MALLARI, LLOYD JUSPER', '', 'LLOYD JUSPER', 'MALLARI', 'lloydjusper.mallari@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 2),
(544, '123139', 'MAMOTOS, MAE RENELYN', '', 'MAE RENELYN', 'MAMOTOS', 'maerenelyn.mamotos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '518', 1, NULL, NULL, 279, 279, NULL),
(545, '120053', 'MAMOTOS, REYWIN JOHN', '', 'REYWIN JOHN', 'MAMOTOS', 'reywinjohn.mamotos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '256', 1, NULL, NULL, 889, 889, NULL),
(546, '122820', 'MANABAT, LEAH', '', 'LEAH', 'MANABAT', 'leah.manabat@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 1),
(547, '125668', 'MANALASTAS, NATHANIEL', '', 'NATHANIEL', 'MANALASTAS', 'nathaniel.manalastas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(548, '125241', 'MANALILI, ABIGAIL', '', 'ABIGAIL', 'MANALILI', 'abigail.manalili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 2),
(549, '125075', 'MANALO, JHINIE JEAN', '', 'JHINIE JEAN', 'MANALO', 'jhiniejean.manalo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(550, '124746', 'MANALO, JHINIE IRENE', '', 'JHINIE IRENE', 'MANALO', 'jhinieirene.manalo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '894', 1, NULL, NULL, 787, 787, 2),
(551, '124368', 'MANANGAN, CATHLYN', '', 'CATHLYN', 'MANANGAN', 'cathlyn.manangan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 1),
(552, '124369', 'MANANQUIL, JEROME', '', 'JEROME', 'MANANQUIL', 'jerome.mananquil@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 889, 889, 1),
(553, '124016', 'MANATAD, JOY JOY', '', 'JOY JOY', 'MANATAD', 'joyjoy.manatad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 2),
(554, '125401', 'MANCIO, NI?O', '', 'NI?O', 'MANCIO', 'ni?o.mancio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(555, '125318', 'MANDATE, JOHN PAUL', '', 'JOHN PAUL', 'MANDATE', 'johnpaul.mandate@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(556, '125418', 'MANGAMPO, MAE ANN', '', 'MAE ANN', 'MANGAMPO', 'maeann.mangampo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(557, '125791', 'MANIO, NORINE BEA', '', 'NORINE BEA', 'MANIO', 'norinebea.manio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 74, '525', 1, NULL, NULL, 562, 562, 2),
(558, '125738', 'MANIT, MICHELLE', '', 'MICHELLE', 'MANIT', 'michelle.manit@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(559, '124470', 'MANJARES, ELOISA', '', 'ELOISA', 'MANJARES', 'eloisa.manjares@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(560, '122931', 'MANUEL, CHRISTINE', '', 'CHRISTINE', 'MANUEL', 'christine.manuel@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, NULL),
(561, '125313', 'MANULAGA, ROSE ANN', '', 'ROSE ANN', 'MANULAGA', 'roseann.manulaga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 2),
(562, '125539', 'MAPANDI, SAMIRAH', '', 'SAMIRAH', 'MAPANDI', 'samirah.mapandi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 24, 75, '293', 1, NULL, NULL, NULL, NULL, 1),
(563, '125652', 'MAPULA, SARAHLYN MAE', '', 'SARAHLYN MAE', 'MAPULA', 'sarahlynmae.mapula@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 76, '206', 1, NULL, '2026-04-15 13:23:23', 906, NULL, 1),
(564, '125120', 'MAQUILING JR., JESUS', '', 'JESUS', 'MAQUILING JR.', 'jesus.maquilingjr.@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 1),
(565, '125110', 'MARANGA, MARK KEVIN', '', 'MARK KEVIN', 'MARANGA', 'markkevin.maranga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(566, '125364', 'MARAVELES, ELLAH DIANNE', '', 'ELLAH DIANNE', 'MARAVELES', 'ellahdianne.maraveles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(567, '125278', 'MARIANO, KENNYLOYD', '', 'KENNYLOYD', 'MARIANO', 'kennyloyd.mariano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 2, '251', 1, NULL, NULL, 388, 388, 2),
(568, '125544', 'MARQUI?O, DEARLYN MHAE', '', 'DEARLYN MHAE', 'MARQUI?O', 'dearlynmhae.marquio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 60, '135', 1, NULL, '2026-04-23 11:45:04', 711, NULL, 1),
(569, '125221', 'MAS, MARC ANTHONY', '', 'MARC ANTHONY', 'MAS', 'marcanthony.mas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(570, '124796', 'MASBATE, FATIMA NICOLE', '', 'FATIMA NICOLE', 'MASBATE', 'fatimanicole.masbate@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 2),
(571, '123806', 'MATA, MARY JOY', '', 'MARY JOY', 'MATA', 'maryjoy.mata@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '121', 1, NULL, NULL, 663, 663, 1),
(572, '123556', 'MATEO, MICHELLE', '', 'MICHELLE', 'MATEO', 'michelle.mateo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 2),
(573, '125672', 'MAYA, RAIZA JANE', '', 'RAIZA JANE', 'MAYA', 'raizajane.maya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 77, '206', 1, NULL, NULL, 906, 906, 1),
(574, '124359', 'MEDINA, IVY', '', 'IVY', 'MEDINA', 'ivy.medina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 78, '787', 1, NULL, NULL, 404, 404, 1),
(575, '124476', 'MEJIA, BEVERLYN', '', 'BEVERLYN', 'MEJIA', 'beverlyn.mejia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(576, '125056', 'MELLA, KENJI', '', 'KENJI', 'MELLA', 'kenji.mella@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 1),
(577, '125552', 'MENDEZ, JAMIE LEE', '', 'JAMIE LEE', 'MENDEZ', 'jamielee.mendez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 21, 79, '294', 1, NULL, NULL, NULL, NULL, 1),
(578, '124572', 'MENDINA, MARY GRACE', '', 'MARY GRACE', 'MENDINA', 'marygrace.mendina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(579, '125763', 'MENDOZA, PRINCESS', '', 'PRINCESS', 'MENDOZA', 'princess.mendoza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(580, '125632', 'MENDOZA, ANDRIAN', '', 'ANDRIAN', 'MENDOZA', 'andrian.mendoza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 80, '253', 1, NULL, NULL, 906, 906, 1),
(581, '125506', 'MENDOZA, YUMILEX', '', 'YUMILEX', 'MENDOZA', 'yumilex.mendoza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 81, '895', 1, NULL, NULL, 293, 293, 1),
(582, '124374', 'MENDOZA, ANGELICA', '', 'ANGELICA', 'MENDOZA', 'angelica.mendoza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(583, '125730', 'MENES, JEAN MAE', '', 'JEAN MAE', 'MENES', 'jeanmae.menes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(584, '125775', 'MENESES, JASMINE', '', 'JASMINE', 'MENESES', 'jasmine.meneses@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(585, '122638', 'MERCADER, KARL EMMANUEL', '', 'KARL EMMANUEL', 'MERCADER', 'karlemmanuel.mercader@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 21, 39, NULL, 1, NULL, NULL, 294, 294, NULL),
(586, '124505', 'MERCADO, JOESSA', '', 'JOESSA', 'MERCADO', 'joessa.mercado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(587, '123626', 'MERCADO, KYLLE', '', 'KYLLE', 'MERCADO', 'kylle.mercado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(588, '125357', 'MESANO, CHRISMAR', '', 'CHRISMAR', 'MESANO', 'chrismar.mesano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(589, '124377', 'MIANO, EDEN', '', 'EDEN', 'MIANO', 'eden.miano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(590, '125416', 'MILLARE, MAYLENE', '', 'MAYLENE', 'MILLARE', 'maylene.millare@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(591, '125592', 'MILLAREZ, EZEKIEL JOHN', '', 'EZEKIEL JOHN', 'MILLAREZ', 'ezekieljohn.millarez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 82, '366', 1, NULL, NULL, 194, 194, 2),
(592, '122880', 'MIRANDA, NEREEN', '', 'NEREEN', 'MIRANDA', 'nereen.miranda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '121', 1, NULL, NULL, 663, 663, 1),
(593, '122835', 'MIRANDA, JONATHAN', '', 'JONATHAN', 'MIRANDA', 'jonathan.miranda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 83, '366', 1, NULL, NULL, 194, 194, NULL),
(594, '122981', 'MISA, JOAB ADAM', '', 'JOAB ADAM', 'MISA', 'joabadam.misa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 1),
(595, '122940', 'MISOLA, ROSA', '', 'ROSA', 'MISOLA', 'rosa.misola@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '121', 1, NULL, NULL, 663, 663, 1),
(596, '124658', 'MISTIOLA, PATRICK', '', 'PATRICK', 'MISTIOLA', 'patrick.mistiola@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(597, '125299', 'MOLLE, RAFZEL', '', 'RAFZEL', 'MOLLE', 'rafzel.molle@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(598, '125764', 'MONCADA, ELIZABETH', '', 'ELIZABETH', 'MONCADA', 'elizabeth.moncada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(599, '125457', 'MONJES, FRANKIE', '', 'FRANKIE', 'MONJES', 'frankie.monjes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 1),
(600, '122849', 'MONTAS, RECEL', '', 'RECEL', 'MONTAS', 'recel.montas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(601, '123347', 'MONTERONA, DEBBIE', '', 'DEBBIE', 'MONTERONA', 'debbie.monterona@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(602, '125566', 'MONTOPAR, DARLENE', '', 'DARLENE', 'MONTOPAR', 'darlene.montopar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 1),
(603, '125719', 'MORAL, MAICA JANE', '', 'MAICA JANE', 'MORAL', 'maicajane.moral@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(604, '125765', 'MORELLA, BENJAMIN', '', 'BENJAMIN', 'MORELLA', 'benjamin.morella@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(605, '122016', 'MORELOS, MICHELLE ANN', '', 'MICHELLE ANN', 'MORELOS', 'michelleann.morelos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, NULL),
(606, '124381', 'MORENO, ALEXA MARCHELLE', '', 'ALEXA MARCHELLE', 'MORENO', 'alexamarchelle.moreno@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 84, '388', 1, NULL, NULL, 404, 404, 1),
(607, '125681', 'MOROTA, JOHN JAY', '', 'JOHN JAY', 'MOROTA', 'johnjay.morota@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(608, '124383', 'MOYA, MARICON', '', 'MARICON', 'MOYA', 'maricon.moya@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(609, '125658', 'MOZO, ROMELY ANN', '', 'ROMELY ANN', 'MOZO', 'romelyann.mozo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 85, '135', 1, NULL, '2026-04-23 11:44:58', 711, NULL, 1),
(610, '124749', 'MUHI, MARY ANN', '', 'MARY ANN', 'MUHI', 'maryann.muhi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(611, '122363', 'MUNI, JEFF ALBERT', '', 'JEFF ALBERT', 'MUNI', 'jeffalbert.muni@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 1),
(612, '125601', 'MU?OZ, ANNA CRISED', '', 'ANNA CRISED', 'MU?OZ', 'annacrised.mu?oz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 2),
(613, '125583', 'NAEL, CATHY ANGELA', '', 'CATHY ANGELA', 'NAEL', 'cathyangela.nael@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 17, '308', 1, NULL, NULL, 656, 656, 2),
(614, '125808', 'NAPIRE, RECHELLE', '', 'RECHELLE', 'NAPIRE', 'rechelle.napire@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(615, '125202', 'NARAG, GLYDAL', '', 'GLYDAL', 'NARAG', 'glydal.narag@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(616, '125777', 'NARCISO, JEMARIE LOVE', '', 'JEMARIE LOVE', 'NARCISO', 'jemarielove.narciso@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(617, '125553', 'NATAD, JESSICA MAE VIA', '', 'JESSICA MAE VIA', 'NATAD', 'jessicamaevia.natad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 2),
(618, '125271', 'NAVA, ANNA ANDREA', '', 'ANNA ANDREA', 'NAVA', 'annaandrea.nava@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 60, '135', 1, NULL, '2026-04-23 11:44:32', 711, NULL, 2),
(619, '125044', 'NAVALTA, JOSEPH JR.', '', 'JOSEPH JR.', 'NAVALTA', 'josephjr..navalta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 4, 60, '135', 1, NULL, NULL, 711, 711, 1),
(620, '124737', 'NAYANGA, JOHN CARLO JR', '', 'JOHN CARLO JR', 'NAYANGA', 'johncarlojr.nayanga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(621, '124628', 'NA?O, JINKY', '', 'JINKY', 'NA?O', 'jinky.na?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '121', 1, NULL, NULL, 663, 663, 1),
(622, '125139', 'NEBRES, MA. GELLA ROSE', '', 'MA. GELLA ROSE', 'NEBRES', 'ma.gellarose.nebres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(623, '125769', 'NICOLAS, BRADLEY', '', 'BRADLEY', 'NICOLAS', 'bradley.nicolas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(624, '125599', 'NICOLAS, DREW TRISHIA', '', 'DREW TRISHIA', 'NICOLAS', 'drewtrishia.nicolas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 48, '864', 1, NULL, NULL, 460, 460, 2),
(625, '124872', 'NICOLAS, DORIE ROSE', '', 'DORIE ROSE', 'NICOLAS', 'dorierose.nicolas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 2),
(626, '124386', 'NICOLAS, BLADEMIER', '', 'BLADEMIER', 'NICOLAS', 'blademier.nicolas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 78, '787', 1, NULL, NULL, 404, 404, 1),
(627, '125641', 'NINAL, ROSAIRE CHRISTIAN', '', 'ROSAIRE CHRISTIAN', 'NINAL', 'rosairechristian.ninal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(628, '125146', 'NOCITE, JELLY', '', 'JELLY', 'NOCITE', 'jelly.nocite@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(629, '125234', 'NOVIDA, JOY RUTH', '', 'JOY RUTH', 'NOVIDA', 'joyruth.novida@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 34, '366', 1, NULL, NULL, 194, 194, 2),
(630, '124805', 'NUYLES, GERARDO', '', 'GERARDO', 'NUYLES', 'gerardo.nuyles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(631, '125345', 'OBEROS, LOVELY', '', 'LOVELY', 'OBEROS', 'lovely.oberos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(632, '125473', 'OBNAMIA, ELSON JOHN', '', 'ELSON JOHN', 'OBNAMIA', 'elsonjohn.obnamia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(633, '124813', 'OBRA, ANNABELLE', '', 'ANNABELLE', 'OBRA', 'annabelle.obra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(634, '124823', 'OBSEQUIO, FRANCISCO  III', '', 'FRANCISCO  III', 'OBSEQUIO', 'franciscoiii.obsequio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 2),
(635, '125072', 'OBSTACULO, MONNET', '', 'MONNET', 'OBSTACULO', 'monnet.obstaculo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(636, '124768', 'OCAMPO, VIA RHEA', '', 'VIA RHEA', 'OCAMPO', 'viarhea.ocampo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 8, '529', 1, NULL, NULL, 906, 906, 2),
(637, '123776', 'OCAMPO, WILFREDO  JR.', '', 'WILFREDO  JR.', 'OCAMPO', 'wilfredojr..ocampo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 1),
(638, '123517', 'OCCENA, GLYN', '', 'GLYN', 'OCCE?A', 'glyn.occe?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 86, '253', 1, NULL, '2026-04-15 09:37:11', 906, 906, 2),
(639, '121776', 'OCSENA, PATRICK JAKE', '', 'PATRICK JAKE', 'OCSENA', 'patrickjake.ocsena@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 28, 87, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(640, '124647', 'OFTANA, ADRIAN', '', 'ADRIAN', 'OFTANA', 'adrian.oftana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '350', 1, NULL, NULL, 663, 663, 1),
(641, '125152', 'OLIVAR, CRISTHEL', '', 'CRISTHEL', 'OLIVAR', 'cristhel.olivar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(642, '125213', 'OLIVEROS, MARCELA', '', 'MARCELA', 'OLIVEROS', 'marcela.oliveros@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(643, '124996', 'OLIVEROS, ANDREA LOU', '', 'ANDREA LOU', 'OLIVEROS', 'andrealou.oliveros@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(644, '124972', 'OMNOS, KATHERINE', '', 'KATHERINE', 'OMNOS', 'katherine.omnos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 88, '562', 1, NULL, NULL, 293, 293, 1),
(645, '124204', 'ONAS, MICHELLE', '', 'MICHELLE', 'ONAS', 'michelle.onas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 86, '253', 1, NULL, NULL, 906, 906, 2),
(646, '125716', 'ONATO, MARK KELVIN', '', 'MARK KELVIN', 'ONATO', 'markkelvin.onato@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(647, '123299', 'OPLE, ISABEL ESTRELLA', '', 'ISABEL ESTRELLA', 'OPLE', 'isabelestrella.ople@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, 1),
(648, '124870', 'OQUENDO, MILAFER', '', 'MILAFER', 'OQUENDO', 'milafer.oquendo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 2),
(649, '125735', 'ORACION, ROSE MADEL', '', 'ROSE MADEL', 'ORACION', 'rosemadel.oracion@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(650, '123807', 'ORBILLO, JEZALYN JANE', '', 'JEZALYN JANE', 'ORBILLO', 'jezalynjane.orbillo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(651, '124968', 'OREL, MARY JANE', '', 'MARY JANE', 'OREL', 'maryjane.orel@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(652, '125579', 'ORELLANO, JOLITA', '', 'JOLITA', 'ORELLANO', 'jolita.orellano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 21, '812', 1, NULL, NULL, 388, 388, 2),
(653, '122621', 'ORGE, JANICE', '', 'JANICE', 'ORGE', 'janice.orge@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '787', 1, NULL, NULL, 404, 404, 1),
(654, '121894', 'ORIAL, MARIE TONE', '', 'MARIE TONE', 'ORIAL', 'marietone.orial@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 34, '366', 1, NULL, NULL, 194, 194, NULL),
(655, '124858', 'ORIDO, NELY ROSE', '', 'NELY ROSE', 'ORIDO', 'nelyrose.orido@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '510', 1, NULL, NULL, 787, 787, 2),
(656, '124187', 'ORIGENES, ZSA-ZSA', '', 'ZSA-ZSA', 'ORIGENES', 'zsa-zsa.origenes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 20, '787', 1, NULL, NULL, 404, 404, 1),
(657, '125042', 'ORIONDO, CARLO OLIVER', '', 'CARLO OLIVER', 'ORIONDO', 'carlooliver.oriondo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 1),
(658, '124515', 'OROGAN, MELKHAIR', '', 'MELKHAIR', 'OROGAN', 'melkhair.orogan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(659, '121139', 'OTICO, RIA', '', 'RIA', 'OTICO', 'ria.otico@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 89, '906', 1, NULL, NULL, NULL, NULL, 1),
(660, '123497', 'OYALES, MARICAR', '', 'MARICAR', 'OYALES', 'maricar.oyales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 2),
(661, '125654', 'PABLO, ALDON FAUSTIN', '', 'ALDON FAUSTIN', 'PABLO', 'aldonfaustin.pablo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, 1),
(662, '124236', 'PACON, KENNETH', '', 'KENNETH', 'PACON', 'kenneth.pacon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 90, '388', 1, NULL, NULL, 404, 404, 1),
(663, '122088', 'PACRES, MARY GRACE', '', 'MARY GRACE', 'PACRES', 'marygrace.pacres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 6, 29, '279', 1, NULL, NULL, 294, 294, 1),
(664, '123604', 'PADOLINA, GABRIELLE MAE', '', 'GABRIELLE MAE', 'PADOLINA', 'gabriellemae.padolina@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 2),
(665, '124698', 'PADULLON, EMMANUEL', '', 'EMMANUEL', 'PADULLON', 'emmanuel.padullon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 26, 49, '893', 1, NULL, NULL, NULL, NULL, 1),
(666, '124391', 'PAGASPAS, CARREN JOY', '', 'CARREN JOY', 'PAGASPAS', 'carrenjoy.pagaspas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 1),
(667, '120621', 'PAILE, MICHELLE ANN', '', 'MICHELLE ANN', 'PAILE', 'michelleann.paile@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '691', 1, NULL, NULL, 194, 194, NULL),
(668, '125412', 'PAIT, ABEGAEL', '', 'ABEGAEL', 'PAIT', 'abegael.pait@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(669, '125479', 'PALACAY, MARK VENCENT', '', 'MARK VENCENT', 'PALACAY', 'markvencent.palacay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 1),
(670, '124165', 'PALMA, KATHERINE', '', 'KATHERINE', 'PALMA', 'katherine.palma@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 11, 58, '233', 1, NULL, NULL, NULL, NULL, 1),
(671, '122980', 'PANCHO, CLEO GRACE', '', 'CLEO GRACE', 'PANCHO', 'cleograce.pancho@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 90, '388', 1, NULL, NULL, 404, 404, 1),
(672, '124394', 'PANGILINAN, CHERALYN', '', 'CHERALYN', 'PANGILINAN', 'cheralyn.pangilinan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(673, '121860', 'PANGILINAN, ERICKA', '', 'ERICKA', 'PANGILINAN', 'ericka.pangilinan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '846', 1, NULL, NULL, 787, 787, 1),
(674, '123743', 'PANO, CAMILLE ANGELICA', '', 'CAMILLE ANGELICA', 'PANO', 'camilleangelica.pano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 1),
(675, '125619', 'PAPOLONIAS, IVAN MAE', '', 'IVAN MAE', 'PAPOLONIAS', 'ivanmae.papolonias@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 2),
(676, '125094', 'PARAGES, ARLENE', '', 'ARLENE', 'PARAGES', 'arlene.parages@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(677, '124693', 'PARRA, IRIS LOUIE', '', 'IRIS LOUIE', 'PARRA', 'irislouie.parra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(678, '125667', 'PASTRANA, JOHN KENNETH', '', 'JOHN KENNETH', 'PASTRANA', 'johnkenneth.pastrana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 1),
(679, '124473', 'PATRIARCA, CLARISSA', '', 'CLARISSA', 'PATRIARCA', 'clarissa.patriarca@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(680, '124395', 'PATRICIO, ALMIE', '', 'ALMIE', 'PATRICIO', 'almie.patricio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(681, '125172', 'PAUIG, SAMUEL', '', 'SAMUEL', 'PAUIG', 'samuel.pauig@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 1),
(682, '125562', 'PAULAR, ANGELO JOHN', '', 'ANGELO JOHN', 'PAULAR', 'angelojohn.paular@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 30, '366', 1, NULL, NULL, 194, 194, 1),
(683, '124928', 'PEDRACIO, CHRISTIAN', '', 'CHRISTIAN', 'PEDRACIO', 'christian.pedracio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(684, '124735', 'PEJANA, JHONEL', '', 'JHONEL', 'PEJANA', 'jhonel.pejana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(685, '123669', 'PELAEZ, RENZ JIMWEL', '', 'RENZ JIMWEL', 'PELAEZ', 'renzjimwel.pelaez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 1),
(686, '125774', 'PEPITO, LIZLEE', '', 'LIZLEE', 'PEPITO', 'lizlee.pepito@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(687, '124149', 'PEPITO, NCINE', '', 'NCINE', 'PEPITO', 'ncine.pepito@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(688, '125776', 'PEPUGAL, RICKY', '', 'RICKY', 'PEPUGAL', 'ricky.pepugal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(689, '124112', 'PERALTA, HERNANI', '', 'HERNANI', 'PERALTA', 'hernani.peralta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 2),
(690, '124474', 'PERAZ, RODEL', '', 'RODEL', 'PERAZ', 'rodel.peraz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(691, '120046', 'PEREYRA, PILIPINA', '', 'PILIPINA', 'PEREYRA', 'pilipina.pereyra@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 15, 8, '194', 1, NULL, NULL, 294, 294, 1),
(692, '122351', 'PEREZ, MARK DARRYLLE', '', 'MARK DARRYLLE', 'PEREZ', 'markdarrylle.perez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, NULL),
(693, '125376', 'PEREZ, MADELINE', '', 'MADELINE', 'PEREZ', 'madeline.perez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 2),
(694, '125699', 'PERPUSE, JERALYN', '', 'JERALYN', 'PERPUSE', 'jeralyn.perpuse@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(695, '125567', 'PERUCHO, RHUZZLE', '', 'RHUZZLE', 'PERUCHO', 'rhuzzle.perucho@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 8, '759', 1, NULL, NULL, 508, 508, NULL),
(696, '125286', 'PE?AFLOR, MARK LEO', '', 'MARK LEO', 'PE?AFLOR', 'markleo.pe?aflor@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(697, '123885', 'PE?AFLOR, JAY LORD', '', 'JAY LORD', 'PE?AFLOR', 'jaylord.pe?aflor@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(698, '125798', 'PICORRO, ROSALYN', '', 'ROSALYN', 'PICORRO', 'rosalyn.picorro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(699, '124254', 'PILAPIL, RAY HARVEY', '', 'RAY HARVEY', 'PILAPIL', 'rayharvey.pilapil@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(700, '124755', 'PILAR, VICTONETTE', '', 'VICTONETTE', 'PILAR', 'victonette.pilar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(701, '123095', 'PIMENTEL, WENDY', '', 'WENDY', 'PIMENTEL', 'wendy.pimentel@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '867', 1, NULL, NULL, 342, 342, NULL),
(702, '125346', 'PINCA, CRISTINE JOY', '', 'CRISTINE JOY', 'PINCA', 'cristinejoy.pinca@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(703, '125666', 'PINEDA, EDCEL', '', 'EDCEL', 'PINEDA', 'edcel.pineda@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(704, '125148', 'PINILI, CYRILL', '', 'CYRILL', 'PINILI', 'cyrill.pinili@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, 1),
(705, '125578', 'PI?ON, CHRISTIAN', '', 'CHRISTIAN', 'PI?ON', 'christian.pi?on@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 2),
(706, '125732', 'PLANDEZ, APRIL JOY', '', 'APRIL JOY', 'PLANDEZ', 'apriljoy.plandez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(707, '124801', 'POCHE, KIMBERLY', '', 'KIMBERLY', 'POCHE', 'kimberly.poche@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 2),
(708, '124401', 'POLINTAN, CATHERINE', '', 'CATHERINE', 'POLINTAN', 'catherine.polintan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(709, '125010', 'POLVOROSA, ANGELICA', '', 'ANGELICA', 'POLVOROSA', 'angelica.polvorosa@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 22, '725', 1, NULL, NULL, 194, 194, 1),
(710, '125049', 'PRUDENCIADO, JOHN', '', 'JOHN', 'PRUDENCIADO', 'john.prudenciado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 1),
(711, '120989', 'PUSING, MARICEL', '', 'MARICEL', 'PUSING', 'maricel.pusing@equicomservices.com', '$2b$10$4ekBLmuMLsdT65fBxf7FM.zwRSt2ozxle9hb1BcO75bauccK6pDYq', 'Supervisor', 4, 91, NULL, 1, NULL, '2026-04-23 11:45:12', NULL, NULL, NULL),
(712, '123208', 'QUEZADA, CHERRIELYN', '', 'CHERRIELYN', 'QUEZADA', 'cherrielyn.quezada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 21, 39, '585', 1, NULL, NULL, 577, 577, NULL),
(713, '125770', 'QUILO?A, ADRIANA', '', 'ADRIANA', 'QUILO?A', 'adriana.quilo?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(714, '125103', 'QUILO?A, JURHILIE', '', 'JURHILIE', 'QUILO?A', 'jurhilie.quilo?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(715, '123152', 'QUINONES, MARIA CECILIA', '', 'MARIA CECILIA', 'QUINONES', 'mariacecilia.quinones@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 34, '366', 1, NULL, NULL, 194, 194, NULL),
(716, '125041', 'QUINTO, JIL SANDER', '', 'JIL SANDER', 'QUINTO', 'jilsander.quinto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(717, '125002', 'QUIOZON, KAREEN', '', 'KAREEN', 'QUIOZON', 'kareen.quiozon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '345', 1, NULL, NULL, 787, 787, 1),
(718, '124406', 'QUITON, FRANDO', '', 'FRANDO', 'QUITON', 'frando.quiton@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(719, '125017', 'QUI?O, JENNIFER', '', 'JENNIFER', 'QUI?O', 'jennifer.qui?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(720, '124407', 'QUI?ONES, JONALD', '', 'JONALD', 'QUI?ONES', 'jonald.qui?ones@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(721, '125614', 'RABANERA, ANGELITO', '', 'ANGELITO', 'RABANERA', 'angelito.rabanera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 48, '269', 1, NULL, NULL, 342, 342, 1),
(722, '125292', 'RADAM, REX-JANSSEN', '', 'REX-JANSSEN', 'RADAM', 'rex-janssen.radam@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '308', 1, NULL, NULL, 656, 656, 2),
(723, '124408', 'RAFOLS, JHAYMEE', '', 'JHAYMEE', 'RAFOLS', 'jhaymee.rafols@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 1),
(724, '124798', 'RAFUSON, EUNICE', '', 'EUNICE', 'RAFUSON', 'eunice.rafuson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 2),
(725, '120071', 'RAGA, KATHREN', '', 'KATHREN', 'RAGA', 'kathren.raga@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 15, 8, '194', 1, NULL, NULL, 294, 294, NULL),
(726, '124835', 'RAMIREZ, ROMY VENTURA', '', 'ROMY VENTURA', 'RAMIREZ', 'romyventura.ramirez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 2),
(727, '124078', 'RAMIREZ, MARK KIAN', '', 'MARK KIAN', 'RAMIREZ', 'markkian.ramirez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 1),
(728, '124906', 'RAMONOLOS, JOHN PATRICK', '', 'JOHN PATRICK', 'RAMONOLOS', 'johnpatrick.ramonolos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, 1),
(729, '125209', 'RAMOS, JHON NERY', '', 'JHON NERY', 'RAMOS', 'jhonnery.ramos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(730, '124590', 'RAMOS, JEFF EDUARD', '', 'JEFF EDUARD', 'RAMOS', 'jeffeduard.ramos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 10, 92, '118', 1, NULL, NULL, 893, 893, 1),
(731, '124410', 'RAMOS, RHOZETTE', '', 'RHOZETTE', 'RAMOS', 'rhozette.ramos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '510', 1, NULL, NULL, 787, 787, 1),
(732, '124192', 'RAMOS, CRISTINA CARLA', '', 'CRISTINA CARLA', 'RAMOS', 'cristinacarla.ramos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '390', 1, NULL, NULL, 388, 388, 1),
(733, '124411', 'RAPAL, EDLYN', '', 'EDLYN', 'RAPAL', 'edlyn.rapal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(734, '125527', 'RAYMUNDO, JHONALAINE', '', 'JHONALAINE', 'RAYMUNDO', 'jhonalaine.raymundo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1);
INSERT INTO `users` (`id`, `employee_id`, `name`, `employee_no`, `first_name`, `last_name`, `email`, `password`, `role`, `department_id`, `position_id`, `supervisor_id`, `is_active`, `created_at`, `updated_at`, `manager_id`, `am_id`, `review_period_id`) VALUES
(735, '125468', 'RAYOS, GRACE', '', 'GRACE', 'RAYOS', 'grace.rayos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 1),
(736, '125199', 'REALES, RIZALY', '', 'RIZALY', 'REALES', 'rizaly.reales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(737, '124525', 'REBA?O, ANDREI', '', 'ANDREI', 'REBA?O', 'andrei.reba?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '812', 1, NULL, NULL, 388, 388, 1),
(738, '124412', 'REGALADO, LOIRENE ANNE', '', 'LOIRENE ANNE', 'REGALADO', 'loireneanne.regalado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 42, '388', 1, NULL, NULL, 404, 404, 1),
(739, '125132', 'REGALARIO, SIENDY', '', 'SIENDY', 'REGALARIO', 'siendy.regalario@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 1),
(740, '120874', 'RELOS, SHARA JEANNE', '', 'SHARA JEANNE', 'RELOS', 'sharajeanne.relos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(741, '125608', 'RESADA, MAOROEH', '', 'MAOROEH', 'RESADA', 'maoroeh.resada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 2),
(742, '125753', 'RETUERTAS, JASMINE', '', 'JASMINE', 'RETUERTAS', 'jasmine.retuertas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 2),
(743, '125710', 'RETUTAS, MARIENEL', '', 'MARIENEL', 'RETUTAS', 'marienel.retutas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 1),
(744, '125431', 'REVENKE, RAYMOND', '', 'RAYMOND', 'REVENKE', 'raymond.revenke@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 1),
(745, '125505', 'REYES, CHRISTINE FLOR', '', 'CHRISTINE FLOR', 'REYES', 'christineflor.reyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 59, '366', 1, NULL, NULL, 194, 194, 1),
(746, '124609', 'REYES, NEIL', '', 'NEIL', 'REYES', 'neil.reyes@equicomservices.com', '$2b$10$aAsXkcCYdXfpEbTKFlsxS.OPwwANwtstGtTfwEPFNi.CPfNv8siXK', 'HR', 6, 2, '25', 1, NULL, '2026-04-23 10:55:42', 47, 29, 1),
(747, '124415', 'REYES, KATE ANN', '', 'KATE ANN', 'REYES', 'kateann.reyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(748, '123599', 'REYES, DARWIN JON', '', 'DARWIN JON', 'REYES', 'darwinjon.reyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 2),
(749, '123385', 'REYES, MARIA CIELO', '', 'MARIA CIELO', 'REYES', 'mariacielo.reyes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, 1),
(750, '125291', 'REYNADO, SHANIE', '', 'SHANIE', 'REYNADO', 'shanie.reynado@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(751, '124560', 'RICAFORT, NI?O', '', 'NI?O', 'RICAFORT', 'ni?o.ricafort@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 26, 14, '893', 1, NULL, NULL, NULL, NULL, 1),
(752, '125293', 'RIVERO, JEFFERSON', '', 'JEFFERSON', 'RIVERO', 'jefferson.rivero@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(753, '122924', 'ROBLES, KENNETH JOSHUA', '', 'KENNETH JOSHUA', 'ROBLES', 'kennethjoshua.robles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, NULL),
(754, '125535', 'RODELAS, KRISNA LYKA', '', 'KRISNA LYKA', 'RODELAS', 'krisnalyka.rodelas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 1),
(755, '125490', 'RODELAS, JOVELYN', '', 'JOVELYN', 'RODELAS', 'jovelyn.rodelas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 48, '787', 1, NULL, NULL, 404, 404, 1),
(756, '125283', 'RODRIGO, GIA', '', 'GIA', 'RODRIGO', 'gia.rodrigo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(757, '124240', 'RODRIGO, MA. CHRIZEL', '', 'MA. CHRIZEL', 'RODRIGO', 'ma.chrizel.rodrigo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(758, '125784', 'RODRIGUEZ, SUFIA KAYLA', '', 'SUFIA KAYLA', 'RODRIGUEZ', 'sufiakayla.rodriguez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 46, '701', 1, NULL, NULL, 342, 342, 2),
(759, '124212', 'ROJAS, ROSEANNE', '', 'ROSEANNE', 'ROJAS', 'roseanne.rojas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 25, 20, '870', 1, NULL, NULL, 508, 508, 1),
(760, '125676', 'RONTALO, ROEL', '', 'ROEL', 'RONTALO', 'roel.rontalo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 17, '308', 1, NULL, NULL, 656, 656, 1),
(761, '125530', 'ROSARIO, NIKKY HERMIE JOY', '', 'NIKKY HERMIE JOY', 'ROSARIO', 'nikkyhermiejoy.rosario@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 1),
(762, '122935', 'RO?O, JOSEPH', '', 'JOSEPH', 'RO?O', 'joseph.ro?o@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '869', 1, NULL, NULL, 460, 460, NULL),
(763, '124508', 'RUBIO, RENALDO', '', 'RENALDO', 'RUBIO', 'renaldo.rubio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(764, '125438', 'RUIZ, TRIXIA ANN', '', 'TRIXIA ANN', 'RUIZ', 'trixiaann.ruiz@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(765, '124848', 'RUPINTA, MARIANNE', '', 'MARIANNE', 'RUPINTA', 'marianne.rupinta@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(766, '125361', 'RUSIANA, ALMERA', '', 'ALMERA', 'RUSIANA', 'almera.rusiana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 342, 342, 2),
(767, '125700', 'SABER, JULIAN MANUEL', '', 'JULIAN MANUEL', 'SABER', 'julianmanuel.saber@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(768, '124961', 'SABERON, GODFREY', '', 'GODFREY', 'SABERON', 'godfrey.saberon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(769, '124986', 'SABLADA, GRACE MAE', '', 'GRACE MAE', 'SABLADA', 'gracemae.sablada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(770, '125413', 'SAGUID, MARIE ANN', '', 'MARIE ANN', 'SAGUID', 'marieann.saguid@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 2),
(771, '125766', 'SAGUN, ROLAND GEE', '', 'ROLAND GEE', 'SAGUN', 'rolandgee.sagun@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 2),
(772, '125515', 'SALAZAR, ANNE BEATRIZ', '', 'ANNE BEATRIZ', 'SALAZAR', 'annebeatriz.salazar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '853', 1, NULL, NULL, 390, 390, 1),
(773, '125393', 'SALAZAR, CRISLYN', '', 'CRISLYN', 'SALAZAR', 'crislyn.salazar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 342, 342, 2),
(774, '125194', 'SALAZAR, MICA AIRA', '', 'MICA AIRA', 'SALAZAR', 'micaaira.salazar@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(775, '125533', 'SALES, JEANLLE', '', 'JEANLLE', 'SALES', 'jeanlle.sales@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 1),
(776, '124938', 'SALEZ, GERALDINE', '', 'GERALDINE', 'SALEZ', 'geraldine.salez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '847', 1, NULL, NULL, 663, 663, 1),
(777, '125080', 'SALIGAN, RECHEL', '', 'RECHEL', 'SALIGAN', 'rechel.saligan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 460, 460, 1),
(778, '124000', 'SALIGO, JESELLE', '', 'JESELLE', 'SALIGO', 'jeselle.saligo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(779, '125701', 'SALINAS, KAORIE', '', 'KAORIE', 'SALINAS', 'kaorie.salinas@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '269', 1, NULL, NULL, 342, 342, 1),
(780, '122186', 'SALIO, GISSELE', '', 'GISSELE', 'SALIO', 'gissele.salio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, NULL),
(781, '124028', 'SALMINGO, EIDRIEL', '', 'EIDRIEL', 'SALMINGO', 'eidriel.salmingo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 2),
(782, '125226', 'SALOMON, NOERYN MARIE', '', 'NOERYN MARIE', 'SALOMON', 'noerynmarie.salomon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '243', 1, NULL, NULL, 663, 663, 2),
(783, '125569', 'SALVADOR, CRISTOBAL JR.', '', 'CRISTOBAL JR.', 'SALVADOR', 'cristobaljr..salvador@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(784, '125510', 'SANDOY, LOREN KATE', '', 'LOREN KATE', 'SANDOY', 'lorenkate.sandoy@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 1),
(785, '124748', 'SANTIAGO, REEN JOEY', '', 'REEN JOEY', 'SANTIAGO', 'reenjoey.santiago@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 2),
(786, '124855', 'SANTOS, KATHERINE ANNALYN', '', 'KATHERINE ANNALYN', 'SANTOS', 'katherineannalyn.santos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 15, 30, '366', 1, NULL, NULL, 194, 194, 2),
(787, '124195', 'SANTOS, MARVIN', '', 'MARVIN', 'SANTOS', 'marvin.santos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 20, 29, '404', 1, NULL, NULL, 294, 294, 1),
(788, '123723', 'SANTOS, CHRISTIAN', '', 'CHRISTIAN', 'SANTOS', 'christian.santos@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 48, '390', 1, NULL, NULL, 388, 388, 1),
(789, '125469', 'SAPPANI, REHAN', '', 'REHAN', 'SAPPANI', 'rehan.sappani@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 1),
(790, '123812', 'SAQUILABON, MARIBEL', '', 'MARIBEL', 'SAQUILABON', 'maribel.saquilabon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(791, '125749', 'SARMIENTO, CHARLL DAVID', '', 'CHARLL DAVID', 'SARMIENTO', 'charlldavid.sarmiento@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 10, '366', 1, NULL, NULL, 194, 194, 2),
(792, '125747', 'SARMIENTO, ROSEMARIE', '', 'ROSEMARIE', 'SARMIENTO', 'rosemarie.sarmiento@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 2, '359', 1, NULL, NULL, 787, 787, 2),
(793, '122307', 'SARMIENTO, ROMARIC', '', 'ROMARIC', 'SARMIENTO', 'romaric.sarmiento@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 93, '900', 1, NULL, NULL, 900, 900, NULL),
(794, '125456', 'SARON, DORIS', '', 'DORIS', 'SARON', 'doris.saron@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '258', 1, NULL, NULL, 889, 889, 1),
(795, '124421', 'SECO, MARK ADRIANE', '', 'MARK ADRIANE', 'SECO', 'markadriane.seco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(796, '125726', 'SEDOL, YNNAH', '', 'YNNAH', 'SEDOL', 'ynnah.sedol@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(797, '125399', 'SEMBLANTE, RODIE', '', 'RODIE', 'SEMBLANTE', 'rodie.semblante@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(798, '124422', 'SEMBRANO, EJOONE', '', 'EJOONE', 'SEMBRANO', 'ejoone.sembrano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '430', 1, NULL, NULL, 787, 787, 1),
(799, '125014', 'SI, FERDINAND JR.', '', 'FERDINAND JR.', 'SI', 'ferdinandjr..si@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 1),
(800, '122737', 'SIASON, LEA MELLE', '', 'LEA MELLE', 'SIASON', 'leamelle.siason@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '846', 1, NULL, NULL, 787, 787, 1),
(801, '124856', 'SILAGAN, JASPER', '', 'JASPER', 'SILAGAN', 'jasper.silagan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '866', 1, NULL, NULL, 787, 787, 2),
(802, '124217', 'SILAPAN, PRINCESS', '', 'PRINCESS', 'SILAPAN', 'princess.silapan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '308', 1, NULL, NULL, 656, 656, 1),
(803, '123143', 'SILVA, JOHN PAUL', '', 'JOHN PAUL', 'SILVA', 'johnpaul.silva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '131', 1, NULL, NULL, 663, 663, 2),
(804, '125720', 'SIMBUL, JULIA KASANDRA', '', 'JULIA KASANDRA', 'SIMBUL', 'juliakasandra.simbul@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '399', 1, NULL, NULL, 787, 787, 1),
(805, '124875', 'SINADJAN, MARJORIE', '', 'MARJORIE', 'SINADJAN', 'marjorie.sinadjan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(806, '124106', 'SINGSING, PRECY', '', 'PRECY', 'SINGSING', 'precy.singsing@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '820', 1, NULL, NULL, 663, 663, 2),
(807, '125745', 'SINGSON, MARION DANIEL', '', 'MARION DANIEL', 'SINGSON', 'mariondaniel.singson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 28, 50, '437', 1, NULL, NULL, 639, 639, 2),
(808, '125607', 'SIOSON, PRINCE', '', 'PRINCE', 'SIOSON', 'prince.sioson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '378', 1, NULL, NULL, 787, 787, 2),
(809, '124424', 'SITCHON, JYRUS ALFRED', '', 'JYRUS ALFRED', 'SITCHON', 'jyrusalfred.sitchon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 9, '251', 1, NULL, NULL, 388, 388, 1),
(810, '125174', 'SODE, MIKE LESTER', '', 'MIKE LESTER', 'SODE', 'mikelester.sode@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 5, 27, '536', 1, NULL, NULL, 900, 900, 1),
(811, '123881', 'SOLERA, KATHERINE', '', 'KATHERINE', 'SOLERA', 'katherine.solera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '176', 1, NULL, NULL, 889, 889, 2),
(812, '124197', 'SONGCO, ABEGAIL', '', 'ABEGAIL', 'SONGCO', 'abegail.songco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '388', 1, NULL, NULL, 404, 404, 1),
(813, '124203', 'SORIANO, DIANA EMIL', '', 'DIANA EMIL', 'SORIANO', 'dianaemil.soriano@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 26, 25, '893', 1, NULL, NULL, NULL, NULL, 2),
(814, '125406', 'STA ANA, JOHN JOSHUA', '', 'JOHN JOSHUA', 'STA ANA', 'johnjoshua.staana@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 2),
(815, '124426', 'STA. MARIA, KIN MIKEE', '', 'KIN MIKEE', 'STA. MARIA', 'kinmikee.sta.maria@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '220', 1, NULL, NULL, 460, 460, 1),
(816, '125677', 'SUELLO, RIZZA RAZEL', '', 'RIZZA RAZEL', 'SUELLO', 'rizzarazel.suello@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 94, '725', 1, NULL, NULL, 194, 194, 1),
(817, '124728', 'SUELTO, RHEA ANN', '', 'RHEA ANN', 'SUELTO', 'rheaann.suelto@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 2),
(818, '125538', 'SUERTE-FELIPE, JOANA MARIE', '', 'JOANA MARIE', 'SUERTE-FELIPE', 'joanamarie.suerte-felipe@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 24, 95, '293', 1, NULL, NULL, NULL, NULL, 1),
(819, '122738', 'SUMAGAYSAY, FAY ROSE', '', 'FAY ROSE', 'SUMAGAYSAY', 'fayrose.sumagaysay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 90, '388', 1, NULL, NULL, 404, 404, 1),
(820, '123816', 'SUMALINOG, AIMA', '', 'AIMA', 'SUMALINOG', 'aima.sumalinog@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '350', 1, NULL, NULL, 663, 663, 1),
(821, '123600', 'SUMAYAO, PATRICK', '', 'PATRICK', 'SUMAYAO', 'patrick.sumayao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 2),
(822, '125332', 'TABADA, MARIENETTE', '', 'MARIENETTE', 'TABADA', 'marienette.tabada@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(823, '124428', 'TABERNA, MARIGOLD KASHMIR', '', 'MARIGOLD KASHMIR', 'TABERNA', 'marigoldkashmir.taberna@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(824, '122067', 'TALAVERA, PRINCESS JULIEN', '', 'PRINCESS JULIEN', 'TALAVERA', 'princessjulien.talavera@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, NULL),
(825, '120504', 'TAMARES, MICHELLE', '', 'MICHELLE', 'TAMARES', 'michelle.tamares@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 21, 8, '585', 1, NULL, NULL, 577, 577, NULL),
(826, '125575', 'TAMAYO, GERARD LEONARDO', '', 'GERARD LEONARDO', 'TAMAYO', 'gerardleonardo.tamayo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 52, '585', 1, NULL, NULL, 577, 577, 2),
(827, '124238', 'TAN, ROWENA', '', 'ROWENA', 'TAN', 'rowena.tan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '673', 1, NULL, NULL, 787, 787, 1),
(828, '123372', 'TAN, CRISOL', '', 'CRISOL', 'TAN', 'crisol.tan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '490', 1, NULL, NULL, 577, 577, 1),
(829, '124492', 'TANDOC, JEASSA MAE', '', 'JEASSA MAE', 'TANDOC', 'jeassamae.tandoc@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(830, '122049', 'TATOY, VENUS', '', 'VENUS', 'TATOY', 'venus.tatoy@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '252', 1, NULL, NULL, 889, 889, NULL),
(831, '124663', 'TAYABA, CHRISTIAN ERIC', '', 'CHRISTIAN ERIC', 'TAYABA', 'christianeric.tayaba@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 90, '388', 1, NULL, NULL, 404, 404, 1),
(832, '123043', 'TA?A, DONNA MAE', '', 'DONNA MAE', 'TA?A', 'donnamae.ta?a@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '181', 1, NULL, NULL, 663, 663, 1),
(833, '125514', 'TECSON, JOHN DAVE', '', 'JOHN DAVE', 'TECSON', 'johndave.tecson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 1),
(834, '125252', 'TECSON, CATHELINE EARITH', '', 'CATHELINE EARITH', 'TECSON', 'cathelineearith.tecson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 2),
(835, '124625', 'TENA, RIZZA', '', 'RIZZA', 'TENA', 'rizza.tena@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '103', 1, NULL, NULL, 889, 889, 1),
(836, '125640', 'TENCHAVEZ, GILCHRIST MARI', '', 'GILCHRIST MARI', 'TENCHAVEZ', 'gilchristmari.tenchavez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '800', 1, NULL, NULL, 390, 390, 2),
(837, '123794', 'TENGCO, JOEL', '', 'JOEL', 'TENGCO', 'joel.tengco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '909', 1, NULL, NULL, 889, 889, 1),
(838, '125378', 'TEODORO, TED', '', 'TED', 'TEODORO', 'ted.teodoro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '308', 1, NULL, NULL, 656, 656, 2),
(839, '124618', 'TEODORO, REMEDIOS', '', 'REMEDIOS', 'TEODORO', 'remedios.teodoro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 342, 342, 1),
(840, '124480', 'TEODORO, MARK JOSEPH', '', 'MARK JOSEPH', 'TEODORO', 'markjoseph.teodoro@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 6, '345', 1, NULL, NULL, 787, 787, 1),
(841, '125801', 'TIAMZON, MELVIN JOHN', '', 'MELVIN JOHN', 'TIAMZON', 'melvinjohn.tiamzon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(842, '125371', 'TIANGCO, JAMAICA', '', 'JAMAICA', 'TIANGCO', 'jamaica.tiangco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(843, '125718', 'TILAN, REALYN', '', 'REALYN', 'TILAN', 'realyn.tilan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 22, 3, '359', 1, NULL, NULL, 787, 787, 1),
(844, '121426', 'TIOTANGCO, MARLON', '', 'MARLON', 'TIOTANGCO', 'marlon.tiotangco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 12, 96, '206', 1, NULL, NULL, 906, 906, 1),
(845, '122864', 'TIOZON, JONACRIS', '', 'JONACRIS', 'TIOZON', 'jonacris.tiozon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 19, '691', 1, NULL, NULL, 194, 194, NULL),
(846, '123446', 'TIROL, CHARLOTTE', '', 'CHARLOTTE', 'TIROL', 'charlotte.tirol@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 20, '390', 1, NULL, NULL, 787, 787, 2),
(847, '122107', 'TOCA, JOHN GLENVIR', '', 'JOHN GLENVIR', 'TOCA', 'johnglenvir.toca@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '121', 1, NULL, NULL, 663, 663, 1),
(848, '125725', 'TOGKIAS, JOMAR', '', 'JOMAR', 'TOGKIAS', 'jomar.togkias@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 17, '308', 1, NULL, NULL, 656, 656, 1),
(849, '125686', 'TOLEDO, IZZII STEPHEN', '', 'IZZII STEPHEN', 'TOLEDO', 'izziistephen.toledo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '354', 1, NULL, NULL, 390, 390, 1),
(850, '124731', 'TOLENTIN, CHRISTINE', '', 'CHRISTINE', 'TOLENTIN', 'christine.tolentin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 40, '388', 1, NULL, NULL, 404, 404, 2),
(851, '125212', 'TOLES, DEMMARK', '', 'DEMMARK', 'TOLES', 'demmark.toles@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 2),
(852, '125645', 'TORIO, JAKE RANIEL', '', 'JAKE RANIEL', 'TORIO', 'jakeraniel.torio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(853, '122389', 'TORRES, JANICE', '', 'JANICE', 'TORRES', 'janice.torres@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '390', 1, NULL, NULL, 388, 388, 1),
(854, '125795', 'TRINIDAD, XYLLE JAN', '', 'XYLLE JAN', 'TRINIDAD', 'xyllejan.trinidad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(855, '125743', 'TRINIDAD, DENISE', '', 'DENISE', 'TRINIDAD', 'denise.trinidad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 11, 58, '670', 1, NULL, NULL, 233, 233, 2),
(856, '124199', 'TRINIDAD, JOHN CARLO', '', 'JOHN CARLO', 'TRINIDAD', 'johncarlo.trinidad@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '252', 1, NULL, NULL, 889, 889, 1),
(857, '122179', 'TRUILEN, CHERRYLYN', '', 'CHERRYLYN', 'TRUILEN', 'cherrylyn.truilen@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 1),
(858, '125661', 'TUCAY, RHEA JANE', '', 'RHEA JANE', 'TUCAY', 'rheajane.tucay@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '798', 1, NULL, NULL, 430, 430, 1),
(859, '125715', 'TULALIAN, EUNICE JOY', '', 'EUNICE JOY', 'TULALIAN', 'eunicejoy.tulalian@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '347', 1, NULL, NULL, 787, 787, 1),
(860, '124434', 'TUNGOL, JEHU', '', 'JEHU', 'TUNGOL', 'jehu.tungol@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '390', 1, NULL, NULL, 388, 388, 1),
(861, '125508', 'UMIPIG, KENJI MARI', '', 'KENJI MARI', 'UMIPIG', 'kenjimari.umipig@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 70, '725', 1, NULL, NULL, 194, 194, 1),
(862, '124775', 'UNTOD, RUHANA', '', 'RUHANA', 'UNTOD', 'ruhana.untod@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '701', 1, NULL, NULL, 342, 342, 2),
(863, '125634', 'USI, JINKY', '', 'JINKY', 'USI', 'jinky.usi@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 24, 97, '293', 1, NULL, NULL, NULL, NULL, 1),
(864, '124208', 'USISON, MARIA FERNANDA', '', 'MARIA FERNANDA', 'USISON', 'mariafernanda.usison@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '864', 1, NULL, NULL, 460, 460, 2),
(865, '124206', 'VALDEMOR, MAE ANGELINE', '', 'MAE ANGELINE', 'VALDEMOR', 'maeangeline.valdemor@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 42, '518', 1, NULL, NULL, 279, 279, 2),
(866, '124435', 'VALENCIA, JESTER MIG', '', 'JESTER MIG', 'VALENCIA', 'jestermig.valencia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '430', 1, NULL, NULL, 787, 787, 1),
(867, '124209', 'VALENCIA, MARY JOY', '', 'MARY JOY', 'VALENCIA', 'maryjoy.valencia@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, NULL, 1, NULL, NULL, 279, 279, 2),
(868, '124726', 'VALENZUELA, AJ CRIS JR', '', 'AJ CRIS JR', 'VALENZUELA', 'ajcrisjr.valenzuela@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '545', 1, NULL, NULL, 256, 256, 2),
(869, '122406', 'VALOROZO, ALYSSA MAE', '', 'ALYSSA MAE', 'VALOROZO', 'alyssamae.valorozo@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '256', 1, NULL, NULL, 889, 889, NULL),
(870, '124200', 'VARIAS, VINCENT', '', 'VINCENT', 'VARIAS', 'vincent.varias@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 25, 29, '508', 1, NULL, NULL, NULL, NULL, 1),
(871, '125237', 'VASQUEZ, CRIS', '', 'CRIS', 'VASQUEZ', 'cris.vasquez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '864', 1, NULL, NULL, 460, 460, 2),
(872, '125792', 'VELASCO, PAUL ADRIAN', '', 'PAUL ADRIAN', 'VELASCO', 'pauladrian.velasco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '535', 1, NULL, NULL, 889, 889, 2),
(873, '124009', 'VELASQUEZ, ANGELICA YUKI', '', 'ANGELICA YUKI', 'VELASQUEZ', 'angelicayuki.velasquez@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '869', 1, NULL, NULL, 256, 256, 1),
(874, '125195', 'VENTURA, SHEILA', '', 'SHEILA', 'VENTURA', 'sheila.ventura@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 2),
(875, '123122', 'VERGEL, VALDWIN', '', 'VALDWIN', 'VERGEL', 'valdwin.vergel@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 1, '366', 1, NULL, NULL, 194, 194, NULL),
(876, '124449', 'VICTORIO, ERIZA JANE', '', 'ERIZA JANE', 'VICTORIO', 'erizajane.victorio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '430', 1, NULL, NULL, 787, 787, 1),
(877, '123369', 'VIDA, PRINCESS LANISA', '', 'PRINCESS LANISA', 'VIDA', 'princesslanisa.vida@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 1),
(878, '123470', 'VIDANES, KRISTINE NICOLE', '', 'KRISTINE NICOLE', 'VIDANES', 'kristinenicole.vidanes@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '274', 1, NULL, NULL, 577, 577, 2),
(879, '125574', 'Villafuerte, Jayrold Christian', '', 'Jayrold Christian', 'Villafuerte', 'jayroldchristian.villafuerte@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 98, '725', 1, NULL, NULL, 194, 194, 2),
(880, '125682', 'VILLANUEVA, STEVEN', '', 'STEVEN', 'VILLANUEVA', 'steven.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '894', 1, NULL, NULL, 787, 787, 1),
(881, '125669', 'VILLANUEVA, MARK ONEL', '', 'MARK ONEL', 'VILLANUEVA', 'markonel.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(882, '125536', 'VILLANUEVA, MIKKI', '', 'MIKKI', 'VILLANUEVA', 'mikki.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 1),
(883, '124761', 'VILLANUEVA, JOSHUA', '', 'JOSHUA', 'VILLANUEVA', 'joshua.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 2),
(884, '124482', 'VILLANUEVA, GRACIEL', '', 'GRACIEL', 'VILLANUEVA', 'graciel.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '269', 1, NULL, NULL, 867, 867, 1),
(885, '124437', 'VILLANUEVA, MYRA', '', 'MYRA', 'VILLANUEVA', 'myra.villanueva@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 40, '388', 1, NULL, NULL, 404, 404, 1),
(886, '124436', 'VILLANUEVA JR., CONSTANCIO', '', 'CONSTANCIO', 'VILLANUEVA JR.', 'constancio.villanuevajr.@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '94', 1, NULL, NULL, 342, 342, 1),
(887, '125398', 'VILLAREAL, MARY JANE', '', 'MARY JANE', 'VILLAREAL', 'maryjane.villareal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 15, 2, '320', 1, NULL, NULL, 194, 194, 2),
(888, '124438', 'VILLAREAL, NICOLE', '', 'NICOLE', 'VILLAREAL', 'nicole.villareal@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '369', 1, NULL, NULL, 390, 390, 1),
(889, '124201', 'VILLEGAS, MARILOU', '', 'MARILOU', 'VILLEGAS', 'neil@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 6, 41, '279', 1, NULL, '2026-04-23 11:43:46', 294, 294, 1),
(890, '125463', 'VILLEZA, RENZ JOHNDEL', '', 'RENZ JOHNDEL', 'VILLEZA', 'renzjohndel.villeza@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(891, '125557', 'VILLORIA, JOLINA', '', 'JOLINA', 'VILLORIA', 'jolina.villoria@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '876', 1, NULL, NULL, 430, 430, 1),
(892, '124202', 'VILORIA, JOVIT', '', 'JOVIT', 'VILORIA', 'jovit.viloria@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '475', 1, NULL, NULL, 787, 787, 1),
(893, '124153', 'VIRAY, MICHELLE MARIE', '', 'MICHELLE MARIE', 'VIRAY', 'michellemarie.viray@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 10, 99, NULL, 1, NULL, NULL, NULL, NULL, 1),
(894, '124442', 'VIRTUCIO, MAYCOLE LOVE', '', 'MAYCOLE LOVE', 'VIRTUCIO', 'maycolelove.virtucio@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 20, 8, '510', 1, NULL, NULL, 787, 787, 1),
(895, '124818', 'VIRTUS, ELEINETH ROSE', '', 'ELEINETH ROSE', 'VIRTUS', 'eleinethrose.virtus@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 24, 100, '293', 1, NULL, NULL, NULL, NULL, 2),
(896, '123520', 'VITUG-PERANTE, MARY JO', '', 'MARY JO', 'VITUG-PERANTE', 'maryjo.vitug-perante@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 21, 26, '712', 1, NULL, NULL, 577, 577, 2),
(897, '124624', 'WALSAN, ALDON', '', 'ALDON', 'WALSAN', 'aldon.walsan@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '856', 1, NULL, NULL, 889, 889, 1),
(898, '124976', 'WAMBANGCO, RAMIL', '', 'RAMIL', 'WAMBANGCO', 'ramil.wambangco@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '308', 1, NULL, NULL, 656, 656, 1),
(899, '125617', 'WENCESLAO, JAMAICA', '', 'JAMAICA', 'WENCESLAO', 'jamaica.wenceslao@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 12, '653', 1, NULL, NULL, 787, 787, 2),
(900, '121954', 'YABYABIN, RAMIL', '', 'RAMIL', 'YABYABIN', 'ramil.yabyabin@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'AM', 5, 101, NULL, 1, NULL, NULL, NULL, NULL, NULL),
(901, '125647', 'YAMZON, GLENIE ROSE', '', 'GLENIE ROSE', 'YAMZON', 'glenierose.yamzon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '333', 1, NULL, NULL, 787, 787, 1),
(902, '122507', 'YAP, IRENE GAEL', '', 'IRENE GAEL', 'YAP', 'irenegael.yap@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 42, '518', 1, NULL, NULL, 279, 279, 1),
(903, '124487', 'YAPOT, ABIGAIL', '', 'ABIGAIL', 'YAPOT', 'abigail.yapot@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 13, '701', 1, NULL, NULL, 867, 867, 1),
(904, '125059', 'YASOL, JOHN FELIX ALEXIS', '', 'JOHN FELIX ALEXIS', 'YASOL', 'johnfelixalexis.yasol@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '317', 1, NULL, NULL, 889, 889, 1),
(905, '125070', 'YPON, EILEEN', '', 'EILEEN', 'YPON', 'eileen.ypon@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 6, 2, '640', 1, NULL, NULL, 663, 663, 1),
(906, '124156', 'YUSON, HOPE', '', 'HOPE', 'YUSON', 'hope.yuson@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Manager', 12, 102, NULL, 1, NULL, NULL, NULL, NULL, 1),
(907, '125440', 'ZALDUA, CRISHEY ANNE', '', 'CRISHEY ANNE', 'ZALDUA', 'crisheyanne.zaldua@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Employee', 20, 4, '239', 1, NULL, NULL, 787, 787, 1),
(908, '123898', 'ZAMORA, DANICA', '', 'DANICA', 'ZAMORA', 'danica.zamora@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 26, 49, '893', 1, NULL, NULL, NULL, NULL, 2),
(909, '123524', 'ZARASPE, YSOBELLE BEATRIX', '', 'YSOBELLE BEATRIX', 'ZARASPE', 'ysobellebeatrix.zaraspe@equicomservices.com', '$2a$10$YzZwGgDXxpy8TS3G6LkNMOMkP25mbw0j5imj.zdS9AYYDbTCT5FcW', 'Supervisor', 6, 8, '252', 1, NULL, NULL, 889, 889, 2);

--
-- Triggers `users`
--
DELIMITER $$
CREATE TRIGGER `users_bi_sync_compat` BEFORE INSERT ON `users` FOR EACH ROW BEGIN

  IF NEW.employee_id IS NULL OR NEW.employee_id = '' THEN
    SET NEW.employee_id = NEW.employee_no$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `users_bu_sync_compat` BEFORE UPDATE ON `users` FOR EACH ROW BEGIN
  IF NOT (NEW.employee_no <=> OLD.employee_no) THEN
    IF NEW.employee_id IS NULL OR NEW.employee_id = '' OR NEW.employee_id = OLD.employee_no THEN
      SET NEW.employee_id = NEW.employee_no$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `user_roles`
--

CREATE TABLE `user_roles` (
  `id` int NOT NULL,
  `user_id` int DEFAULT NULL,
  `role_id` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `user_roles`
--

INSERT INTO `user_roles` (`id`, `user_id`, `role_id`) VALUES
(1, 19, 1),
(2, 21, 2),
(1024, 21, 5),
(3, 22, 3),
(4, 23, 4),
(5, 24, 5),
(6, 25, 5),
(7, 26, 3),
(8, 29, 4),
(9, 43, 3),
(10, 44, 5),
(11, 45, 5),
(12, 46, 4),
(13, 47, 6),
(14, 48, 3),
(15, 49, 2),
(16, 55, 6),
(17, 56, 3),
(18, 57, 3),
(19, 58, 5),
(20, 59, 6),
(21, 60, 3),
(22, 81, 3),
(1055, 82, 3),
(24, 83, 3),
(25, 84, 3),
(26, 85, 3),
(27, 86, 3),
(28, 87, 3),
(29, 88, 3),
(30, 89, 3),
(31, 90, 3),
(32, 91, 3),
(33, 92, 3),
(34, 93, 3),
(35, 94, 5),
(36, 95, 3),
(37, 96, 3),
(38, 97, 3),
(39, 98, 3),
(40, 99, 3),
(41, 100, 5),
(42, 101, 3),
(43, 102, 3),
(44, 103, 5),
(45, 104, 3),
(46, 105, 3),
(47, 106, 3),
(48, 107, 3),
(49, 108, 3),
(50, 109, 3),
(51, 110, 3),
(52, 111, 3),
(53, 112, 3),
(54, 113, 3),
(55, 114, 3),
(56, 115, 3),
(57, 116, 3),
(58, 117, 3),
(59, 118, 5),
(60, 119, 3),
(61, 120, 3),
(62, 121, 5),
(63, 122, 3),
(64, 123, 3),
(65, 124, 3),
(66, 125, 3),
(67, 126, 5),
(68, 127, 3),
(69, 128, 3),
(70, 129, 3),
(71, 130, 3),
(72, 131, 5),
(73, 132, 3),
(74, 133, 3),
(75, 134, 3),
(1047, 135, 5),
(77, 136, 3),
(78, 137, 3),
(79, 138, 3),
(80, 139, 3),
(81, 140, 3),
(82, 141, 3),
(83, 142, 5),
(84, 143, 3),
(85, 144, 3),
(86, 145, 3),
(87, 146, 5),
(88, 147, 3),
(89, 148, 3),
(90, 149, 3),
(91, 150, 3),
(92, 151, 3),
(93, 152, 3),
(94, 153, 3),
(95, 154, 3),
(96, 155, 3),
(97, 156, 3),
(98, 157, 3),
(99, 158, 3),
(100, 159, 3),
(101, 160, 3),
(102, 161, 3),
(103, 162, 3),
(104, 163, 3),
(105, 164, 3),
(106, 165, 3),
(107, 166, 3),
(108, 167, 3),
(109, 168, 3),
(110, 169, 5),
(111, 170, 3),
(112, 171, 3),
(113, 172, 3),
(114, 173, 3),
(115, 174, 3),
(116, 175, 3),
(117, 176, 5),
(118, 177, 3),
(119, 178, 3),
(120, 179, 3),
(121, 180, 3),
(122, 181, 5),
(123, 182, 3),
(124, 183, 3),
(125, 184, 3),
(126, 185, 3),
(127, 186, 3),
(128, 187, 3),
(129, 188, 3),
(130, 189, 3),
(131, 190, 3),
(132, 191, 3),
(133, 192, 3),
(134, 193, 3),
(135, 194, 5),
(136, 195, 3),
(137, 196, 3),
(138, 197, 3),
(139, 198, 3),
(140, 199, 3),
(141, 200, 3),
(142, 201, 3),
(143, 202, 3),
(144, 203, 3),
(145, 204, 3),
(146, 205, 3),
(147, 206, 5),
(148, 207, 3),
(149, 208, 3),
(150, 209, 5),
(151, 210, 3),
(152, 211, 3),
(153, 212, 3),
(154, 213, 3),
(155, 214, 3),
(156, 215, 3),
(157, 216, 3),
(158, 217, 3),
(159, 218, 3),
(160, 219, 3),
(161, 220, 5),
(162, 221, 3),
(163, 222, 3),
(164, 223, 3),
(165, 224, 3),
(166, 225, 3),
(167, 226, 3),
(168, 227, 3),
(169, 228, 6),
(170, 229, 3),
(171, 230, 3),
(172, 231, 3),
(173, 232, 3),
(174, 233, 6),
(175, 234, 3),
(176, 235, 3),
(177, 236, 3),
(178, 237, 3),
(179, 238, 3),
(180, 239, 5),
(181, 240, 3),
(182, 241, 3),
(183, 242, 3),
(184, 243, 5),
(185, 244, 3),
(186, 245, 3),
(187, 246, 3),
(188, 247, 3),
(189, 248, 3),
(190, 249, 3),
(191, 250, 3),
(192, 251, 5),
(193, 252, 5),
(194, 253, 5),
(195, 254, 3),
(196, 255, 3),
(197, 256, 5),
(198, 257, 3),
(199, 258, 5),
(200, 259, 3),
(201, 260, 3),
(202, 261, 3),
(1059, 262, 3),
(204, 263, 3),
(205, 264, 3),
(206, 265, 3),
(207, 266, 3),
(208, 267, 3),
(209, 268, 3),
(210, 269, 5),
(211, 270, 3),
(212, 271, 3),
(213, 272, 3),
(214, 273, 3),
(215, 274, 5),
(216, 275, 3),
(217, 276, 3),
(218, 277, 3),
(219, 278, 3),
(1056, 279, 6),
(221, 280, 3),
(222, 281, 3),
(223, 282, 3),
(224, 283, 3),
(225, 284, 3),
(226, 285, 3),
(227, 286, 3),
(228, 287, 3),
(229, 288, 3),
(230, 289, 3),
(231, 290, 3),
(232, 291, 3),
(233, 292, 3),
(234, 293, 6),
(235, 294, 6),
(236, 295, 3),
(237, 296, 3),
(238, 297, 3),
(239, 298, 3),
(240, 299, 3),
(241, 300, 3),
(242, 301, 3),
(243, 302, 3),
(244, 303, 3),
(245, 304, 3),
(246, 305, 3),
(247, 306, 3),
(248, 307, 3),
(249, 308, 5),
(250, 309, 3),
(251, 310, 3),
(252, 311, 3),
(253, 312, 3),
(254, 313, 5),
(255, 314, 3),
(256, 315, 3),
(257, 316, 3),
(258, 317, 5),
(259, 318, 3),
(260, 319, 5),
(261, 320, 3),
(262, 321, 3),
(263, 322, 3),
(264, 323, 3),
(265, 324, 3),
(266, 325, 3),
(267, 326, 3),
(268, 327, 3),
(269, 328, 3),
(270, 329, 3),
(271, 330, 3),
(272, 331, 3),
(273, 332, 3),
(274, 333, 5),
(275, 334, 3),
(276, 335, 3),
(277, 336, 3),
(278, 337, 3),
(279, 338, 3),
(280, 339, 3),
(281, 340, 3),
(282, 341, 3),
(283, 342, 4),
(284, 343, 3),
(285, 344, 3),
(286, 345, 5),
(287, 346, 3),
(288, 347, 5),
(289, 348, 3),
(290, 349, 3),
(291, 350, 5),
(292, 351, 3),
(293, 352, 3),
(294, 353, 3),
(295, 354, 5),
(296, 355, 3),
(297, 356, 3),
(298, 357, 3),
(299, 358, 3),
(300, 359, 5),
(301, 360, 3),
(302, 361, 3),
(303, 362, 3),
(304, 363, 3),
(305, 364, 3),
(306, 365, 3),
(307, 366, 5),
(308, 367, 3),
(309, 368, 3),
(310, 369, 5),
(311, 370, 3),
(312, 371, 3),
(313, 372, 3),
(314, 373, 3),
(315, 374, 3),
(316, 375, 3),
(317, 376, 3),
(318, 377, 3),
(319, 378, 3),
(320, 379, 3),
(321, 380, 3),
(322, 381, 3),
(323, 382, 3),
(324, 383, 3),
(325, 384, 3),
(326, 385, 3),
(327, 386, 3),
(328, 387, 4),
(329, 388, 6),
(330, 389, 3),
(331, 390, 4),
(332, 391, 3),
(333, 392, 3),
(334, 393, 3),
(335, 394, 3),
(336, 395, 3),
(337, 396, 3),
(338, 397, 3),
(339, 398, 3),
(340, 399, 5),
(341, 400, 3),
(342, 401, 3),
(343, 402, 3),
(344, 403, 3),
(345, 404, 6),
(346, 405, 3),
(347, 406, 3),
(348, 407, 3),
(349, 408, 3),
(350, 409, 3),
(351, 410, 3),
(352, 411, 3),
(353, 412, 3),
(354, 413, 3),
(355, 414, 3),
(356, 415, 3),
(357, 416, 3),
(358, 417, 3),
(359, 418, 3),
(360, 419, 3),
(361, 420, 3),
(362, 421, 3),
(363, 422, 3),
(364, 423, 3),
(365, 424, 3),
(366, 425, 3),
(367, 426, 3),
(368, 427, 3),
(369, 428, 3),
(370, 429, 3),
(371, 430, 5),
(372, 431, 5),
(373, 432, 3),
(374, 433, 3),
(375, 434, 3),
(376, 435, 3),
(377, 436, 3),
(378, 437, 3),
(379, 438, 3),
(380, 439, 3),
(381, 440, 3),
(382, 441, 3),
(383, 442, 3),
(384, 443, 3),
(385, 444, 3),
(386, 445, 3),
(387, 446, 3),
(388, 447, 3),
(389, 448, 3),
(390, 449, 3),
(391, 450, 3),
(392, 451, 3),
(393, 452, 3),
(394, 453, 3),
(395, 454, 3),
(396, 455, 3),
(397, 456, 3),
(398, 457, 3),
(399, 458, 3),
(400, 459, 3),
(401, 460, 4),
(402, 461, 3),
(403, 462, 3),
(404, 463, 3),
(405, 464, 3),
(406, 465, 3),
(407, 466, 3),
(408, 467, 3),
(409, 468, 3),
(410, 469, 3),
(411, 470, 3),
(412, 471, 3),
(413, 472, 3),
(414, 473, 3),
(415, 474, 3),
(416, 475, 5),
(417, 476, 3),
(418, 477, 3),
(419, 478, 3),
(420, 479, 3),
(421, 480, 3),
(422, 481, 3),
(423, 482, 3),
(424, 483, 3),
(425, 484, 3),
(426, 485, 3),
(427, 486, 3),
(428, 487, 3),
(429, 488, 3),
(430, 489, 3),
(431, 490, 5),
(432, 491, 3),
(433, 492, 3),
(434, 493, 3),
(435, 494, 3),
(436, 495, 3),
(437, 496, 3),
(438, 497, 3),
(439, 498, 3),
(440, 499, 3),
(441, 500, 3),
(442, 501, 3),
(443, 502, 3),
(444, 503, 3),
(445, 504, 3),
(446, 505, 3),
(447, 506, 3),
(448, 507, 3),
(449, 508, 4),
(450, 509, 3),
(451, 510, 5),
(452, 511, 3),
(453, 512, 3),
(454, 513, 3),
(455, 514, 3),
(456, 515, 3),
(457, 516, 3),
(458, 517, 3),
(459, 518, 5),
(460, 519, 3),
(461, 520, 3),
(462, 521, 3),
(463, 522, 3),
(464, 523, 3),
(465, 524, 3),
(466, 525, 5),
(467, 526, 3),
(468, 527, 3),
(469, 528, 3),
(470, 529, 5),
(471, 530, 3),
(472, 531, 3),
(473, 532, 3),
(474, 533, 3),
(475, 534, 3),
(476, 535, 5),
(477, 536, 5),
(478, 537, 3),
(479, 538, 3),
(480, 539, 3),
(481, 540, 3),
(482, 541, 3),
(483, 542, 3),
(484, 543, 3),
(485, 544, 3),
(486, 545, 5),
(487, 546, 3),
(488, 547, 3),
(489, 548, 3),
(490, 549, 3),
(491, 550, 3),
(492, 551, 3),
(493, 552, 3),
(494, 553, 3),
(495, 554, 3),
(496, 555, 3),
(497, 556, 3),
(498, 557, 3),
(499, 558, 3),
(500, 559, 3),
(501, 560, 3),
(502, 561, 3),
(503, 562, 4),
(504, 563, 3),
(505, 564, 3),
(506, 565, 3),
(507, 566, 3),
(508, 567, 3),
(1063, 568, 3),
(510, 569, 3),
(511, 570, 3),
(512, 571, 3),
(513, 572, 3),
(514, 573, 3),
(515, 574, 3),
(516, 575, 3),
(517, 576, 3),
(518, 577, 6),
(519, 578, 3),
(520, 579, 3),
(521, 580, 3),
(522, 581, 3),
(523, 582, 3),
(524, 583, 3),
(525, 584, 3),
(526, 585, 5),
(527, 586, 3),
(528, 587, 3),
(529, 588, 3),
(530, 589, 3),
(531, 590, 3),
(532, 591, 3),
(533, 592, 3),
(534, 593, 3),
(535, 594, 3),
(536, 595, 3),
(537, 596, 3),
(538, 597, 3),
(539, 598, 3),
(540, 599, 3),
(541, 600, 3),
(542, 601, 3),
(543, 602, 3),
(544, 603, 3),
(545, 604, 3),
(546, 605, 3),
(547, 606, 3),
(548, 607, 3),
(549, 608, 3),
(1062, 609, 3),
(551, 610, 3),
(552, 611, 3),
(553, 612, 3),
(554, 613, 3),
(555, 614, 3),
(556, 615, 3),
(557, 616, 3),
(558, 617, 3),
(1058, 618, 3),
(560, 619, 3),
(561, 620, 3),
(562, 621, 3),
(563, 622, 3),
(564, 623, 3),
(565, 624, 3),
(566, 625, 3),
(567, 626, 3),
(568, 627, 3),
(569, 628, 3),
(570, 629, 3),
(571, 630, 3),
(572, 631, 3),
(573, 632, 3),
(574, 633, 3),
(575, 634, 3),
(576, 635, 3),
(577, 636, 5),
(578, 637, 3),
(579, 638, 3),
(580, 639, 6),
(581, 640, 5),
(582, 641, 3),
(583, 642, 3),
(584, 643, 3),
(585, 644, 3),
(586, 645, 3),
(587, 646, 3),
(588, 647, 3),
(589, 648, 3),
(590, 649, 3),
(591, 650, 3),
(592, 651, 3),
(593, 652, 3),
(594, 653, 5),
(595, 654, 3),
(596, 655, 3),
(597, 656, 5),
(598, 657, 3),
(599, 658, 3),
(600, 659, 3),
(601, 660, 3),
(602, 661, 3),
(603, 662, 3),
(604, 663, 4),
(605, 664, 3),
(606, 665, 5),
(607, 666, 3),
(608, 667, 3),
(609, 668, 3),
(610, 669, 3),
(611, 670, 5),
(612, 671, 3),
(613, 672, 3),
(614, 673, 5),
(615, 674, 3),
(616, 675, 3),
(617, 676, 3),
(618, 677, 3),
(619, 678, 3),
(620, 679, 3),
(621, 680, 3),
(622, 681, 3),
(623, 682, 3),
(624, 683, 3),
(625, 684, 3),
(626, 685, 3),
(627, 686, 3),
(628, 687, 3),
(629, 688, 3),
(630, 689, 3),
(631, 690, 3),
(632, 691, 5),
(633, 692, 3),
(634, 693, 3),
(635, 694, 3),
(636, 695, 5),
(637, 696, 3),
(638, 697, 3),
(639, 698, 3),
(640, 699, 3),
(641, 700, 3),
(642, 701, 5),
(643, 702, 3),
(644, 703, 3),
(645, 704, 3),
(646, 705, 3),
(647, 706, 3),
(648, 707, 3),
(649, 708, 3),
(650, 709, 3),
(651, 710, 3),
(1065, 711, 5),
(1064, 711, 6),
(653, 712, 5),
(654, 713, 3),
(655, 714, 3),
(656, 715, 3),
(657, 716, 3),
(658, 717, 3),
(659, 718, 3),
(660, 719, 3),
(661, 720, 3),
(662, 721, 3),
(663, 722, 3),
(664, 723, 3),
(665, 724, 3),
(666, 725, 5),
(667, 726, 3),
(668, 727, 3),
(669, 728, 3),
(670, 729, 3),
(671, 730, 3),
(672, 731, 3),
(673, 732, 5),
(674, 733, 3),
(675, 734, 3),
(676, 735, 3),
(677, 736, 3),
(678, 737, 3),
(679, 738, 3),
(680, 739, 3),
(681, 740, 3),
(682, 741, 3),
(683, 742, 3),
(684, 743, 3),
(685, 744, 3),
(686, 745, 3),
(1051, 746, 2),
(1050, 746, 3),
(1049, 746, 4),
(1053, 746, 5),
(1052, 746, 6),
(688, 747, 3),
(689, 748, 3),
(690, 749, 3),
(691, 750, 3),
(692, 751, 3),
(693, 752, 3),
(694, 753, 3),
(695, 754, 3),
(696, 755, 3),
(697, 756, 3),
(698, 757, 3),
(699, 758, 3),
(700, 759, 5),
(701, 760, 3),
(702, 761, 3),
(703, 762, 3),
(704, 763, 3),
(705, 764, 3),
(706, 765, 3),
(707, 766, 3),
(708, 767, 3),
(709, 768, 3),
(710, 769, 3),
(711, 770, 3),
(712, 771, 3),
(713, 772, 3),
(714, 773, 3),
(715, 774, 3),
(716, 775, 3),
(717, 776, 3),
(718, 777, 3),
(719, 778, 3),
(720, 779, 3),
(721, 780, 3),
(722, 781, 3),
(723, 782, 3),
(724, 783, 3),
(725, 784, 3),
(726, 785, 3),
(727, 786, 4),
(728, 787, 4),
(729, 788, 3),
(730, 789, 3),
(731, 790, 3),
(732, 791, 3),
(733, 792, 3),
(734, 793, 3),
(735, 794, 3),
(736, 795, 3),
(737, 796, 3),
(738, 797, 3),
(739, 798, 5),
(740, 799, 3),
(741, 800, 5),
(742, 801, 3),
(743, 802, 3),
(744, 803, 3),
(745, 804, 3),
(746, 805, 3),
(747, 806, 3),
(748, 807, 3),
(749, 808, 3),
(750, 809, 3),
(751, 810, 3),
(752, 811, 3),
(753, 812, 5),
(754, 813, 5),
(755, 814, 3),
(756, 815, 3),
(757, 816, 3),
(758, 817, 3),
(759, 818, 3),
(760, 819, 3),
(761, 820, 5),
(762, 821, 3),
(763, 822, 3),
(764, 823, 3),
(765, 824, 3),
(766, 825, 5),
(767, 826, 3),
(768, 827, 3),
(769, 828, 3),
(770, 829, 3),
(771, 830, 3),
(772, 831, 3),
(773, 832, 3),
(774, 833, 3),
(775, 834, 3),
(776, 835, 3),
(777, 836, 3),
(778, 837, 3),
(779, 838, 3),
(780, 839, 3),
(781, 840, 3),
(782, 841, 3),
(783, 842, 3),
(784, 843, 3),
(785, 844, 3),
(786, 845, 3),
(787, 846, 5),
(788, 847, 5),
(789, 848, 3),
(790, 849, 3),
(791, 850, 3),
(792, 851, 3),
(793, 852, 3),
(794, 853, 5),
(795, 854, 3),
(796, 855, 3),
(797, 856, 5),
(798, 857, 3),
(799, 858, 3),
(800, 859, 3),
(801, 860, 3),
(802, 861, 3),
(803, 862, 3),
(804, 863, 4),
(805, 864, 5),
(806, 865, 3),
(807, 866, 5),
(808, 867, 5),
(809, 868, 3),
(810, 869, 5),
(811, 870, 4),
(812, 871, 3),
(813, 872, 3),
(814, 873, 3),
(815, 874, 3),
(816, 875, 3),
(817, 876, 5),
(818, 877, 3),
(819, 878, 3),
(820, 879, 3),
(821, 880, 3),
(822, 881, 3),
(823, 882, 3),
(824, 883, 3),
(825, 884, 3),
(826, 885, 3),
(827, 886, 3),
(828, 887, 3),
(829, 888, 3),
(1057, 889, 4),
(831, 890, 3),
(832, 891, 3),
(833, 892, 5),
(834, 893, 6),
(835, 894, 5),
(836, 895, 5),
(837, 896, 3),
(838, 897, 3),
(839, 898, 3),
(840, 899, 3),
(841, 900, 4),
(842, 901, 3),
(843, 902, 3),
(844, 903, 3),
(845, 904, 3),
(846, 905, 3),
(847, 906, 6),
(848, 907, 3),
(849, 908, 5),
(850, 909, 5);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_audit_logs_user` (`user_id`);

--
-- Indexes for table `cl_approvals`
--
ALTER TABLE `cl_approvals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_approvals_cl` (`cl_id`),
  ADD KEY `idx_cl_approvals_approver` (`approver_id`),
  ADD KEY `idx_cl_approvals_cl_header_id` (`cl_header_id`);

--
-- Indexes for table `cl_employee_logs`
--
ALTER TABLE `cl_employee_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_employee_logs_cl` (`cl_id`),
  ADD KEY `idx_cl_employee_logs_employee` (`employee_id`);

--
-- Indexes for table `cl_headers`
--
ALTER TABLE `cl_headers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_headers_cycle` (`cycle_id`),
  ADD KEY `idx_cl_headers_employee` (`employee_id`),
  ADD KEY `idx_cl_headers_manager` (`manager_id`),
  ADD KEY `idx_cl_headers_hr` (`hr_id`),
  ADD KEY `idx_cl_headers_supervisor` (`supervisor_id`),
  ADD KEY `idx_cl_headers_department` (`department_id`);

--
-- Indexes for table `cl_hr_logs`
--
ALTER TABLE `cl_hr_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_hr_logs_cl` (`cl_id`),
  ADD KEY `idx_cl_hr_logs_hr` (`hr_id`);

--
-- Indexes for table `cl_items`
--
ALTER TABLE `cl_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_items_cl` (`cl_id`),
  ADD KEY `idx_cl_items_competency` (`competency_id`),
  ADD KEY `idx_cl_items_cl_header_id` (`cl_header_id`);

--
-- Indexes for table `cl_manager_logs`
--
ALTER TABLE `cl_manager_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_manager_logs_cl` (`cl_id`),
  ADD KEY `idx_cl_manager_logs_manager` (`manager_id`);

--
-- Indexes for table `cl_submissions`
--
ALTER TABLE `cl_submissions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_submissions_cl` (`cl_id`),
  ADD KEY `idx_cl_submissions_user` (`submitted_by`);

--
-- Indexes for table `cl_supervisor_logs`
--
ALTER TABLE `cl_supervisor_logs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cl_supervisor_logs_cl_id` (`cl_id`),
  ADD KEY `fk_cl_supervisor_logs_user` (`supervisor_id`);

--
-- Indexes for table `competencies`
--
ALTER TABLE `competencies`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `competency_approvals`
--
ALTER TABLE `competency_approvals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_competency_approvals_leveling` (`leveling_id`),
  ADD KEY `idx_competency_approvals_user` (`approver_id`);

--
-- Indexes for table `competency_leveling`
--
ALTER TABLE `competency_leveling`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_comp_leveling_cycle` (`cycle_id`),
  ADD KEY `idx_comp_leveling_employee` (`employee_id`),
  ADD KEY `idx_comp_leveling_manager` (`manager_id`),
  ADD KEY `idx_comp_leveling_hr` (`hr_id`);

--
-- Indexes for table `competency_leveling_attachments`
--
ALTER TABLE `competency_leveling_attachments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cla_leveling` (`leveling_id`),
  ADD KEY `idx_cla_uploaded_by` (`uploaded_by`);

--
-- Indexes for table `competency_workflow_steps`
--
ALTER TABLE `competency_workflow_steps`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_cws_template` (`template_id`);

--
-- Indexes for table `competency_workflow_templates`
--
ALTER TABLE `competency_workflow_templates`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_cwt_name` (`name`);

--
-- Indexes for table `cycles`
--
ALTER TABLE `cycles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_cycles_name` (`name`);

--
-- Indexes for table `departments`
--
ALTER TABLE `departments`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_departments_name` (`name`);

--
-- Indexes for table `department_competencies`
--
ALTER TABLE `department_competencies`
  ADD PRIMARY KEY (`department_id`,`competency_id`),
  ADD KEY `idx_dc_competency` (`competency_id`);

--
-- Indexes for table `equimetrics_integration`
--
ALTER TABLE `equimetrics_integration`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_equimetrics_user` (`user_id`);

--
-- Indexes for table `idp`
--
ALTER TABLE `idp`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_cycle` (`cycle_id`),
  ADD KEY `idx_idp_employee` (`employee_id`),
  ADD KEY `idx_idp_manager` (`manager_id`),
  ADD KEY `idx_idp_hr` (`hr_id`);

--
-- Indexes for table `idp_approvals`
--
ALTER TABLE `idp_approvals`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_approvals_idp` (`idp_id`),
  ADD KEY `idx_idp_approvals_user` (`approver_id`);

--
-- Indexes for table `idp_areas_of_exposure`
--
ALTER TABLE `idp_areas_of_exposure`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_area_extra` (`extra_table_id`);

--
-- Indexes for table `idp_development_activities`
--
ALTER TABLE `idp_development_activities`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_dev_item` (`idp_item_id`);

--
-- Indexes for table `idp_extra_tables`
--
ALTER TABLE `idp_extra_tables`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_extra_item` (`idp_item_id`);

--
-- Indexes for table `idp_headers`
--
ALTER TABLE `idp_headers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_headers_idp` (`idp_id`),
  ADD KEY `idx_idp_headers_employee` (`employee_id`),
  ADD KEY `idx_idp_headers_supervisor` (`supervisor_id`),
  ADD KEY `idx_idp_headers_cl_header` (`cl_header_id`),
  ADD KEY `idx_idp_headers_status_manager` (`status`,`manager_id`),
  ADD KEY `fk_idp_headers_manager` (`manager_id`),
  ADD KEY `idx_idp_headers_status` (`status`);

--
-- Indexes for table `idp_items`
--
ALTER TABLE `idp_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_idp_items_header` (`header_id`),
  ADD KEY `idx_idp_items_idp_header_id` (`idp_header_id`),
  ADD KEY `idx_idp_items_competency` (`competency_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_notifications_user` (`user_id`),
  ADD KEY `idx_notifications_recipient` (`recipient_id`);

--
-- Indexes for table `positions`
--
ALTER TABLE `positions`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_positions_name` (`name`),
  ADD KEY `idx_positions_department` (`department_id`);

--
-- Indexes for table `position_competencies`
--
ALTER TABLE `position_competencies`
  ADD PRIMARY KEY (`position_id`,`competency_id`),
  ADD KEY `idx_pc_competency` (`competency_id`);

--
-- Indexes for table `recent_actions`
--
ALTER TABLE `recent_actions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_actor_created` (`actor_id`,`created_at`),
  ADD KEY `idx_employee_created` (`employee_id`,`created_at`),
  ADD KEY `idx_cl_created` (`cl_id`,`created_at`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `employee_id` (`employee_id`),
  ADD KEY `idx_users_department` (`department_id`),
  ADD KEY `idx_users_position` (`position_id`),
  ADD KEY `idx_users_supervisor` (`supervisor_id`),
  ADD KEY `idx_users_manager` (`manager_id`),
  ADD KEY `idx_users_am` (`am_id`),
  ADD KEY `idx_users_review_period` (`review_period_id`);

--
-- Indexes for table `user_roles`
--
ALTER TABLE `user_roles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_user_role` (`user_id`,`role_id`),
  ADD KEY `role_id` (`role_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `audit_logs`
--
ALTER TABLE `audit_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cl_approvals`
--
ALTER TABLE `cl_approvals`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cl_employee_logs`
--
ALTER TABLE `cl_employee_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `cl_headers`
--
ALTER TABLE `cl_headers`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `cl_hr_logs`
--
ALTER TABLE `cl_hr_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `cl_items`
--
ALTER TABLE `cl_items`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=265;

--
-- AUTO_INCREMENT for table `cl_manager_logs`
--
ALTER TABLE `cl_manager_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `cl_submissions`
--
ALTER TABLE `cl_submissions`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cl_supervisor_logs`
--
ALTER TABLE `cl_supervisor_logs`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `competencies`
--
ALTER TABLE `competencies`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=377;

--
-- AUTO_INCREMENT for table `competency_approvals`
--
ALTER TABLE `competency_approvals`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `competency_leveling`
--
ALTER TABLE `competency_leveling`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `competency_leveling_attachments`
--
ALTER TABLE `competency_leveling_attachments`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `competency_workflow_steps`
--
ALTER TABLE `competency_workflow_steps`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `competency_workflow_templates`
--
ALTER TABLE `competency_workflow_templates`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cycles`
--
ALTER TABLE `cycles`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `departments`
--
ALTER TABLE `departments`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `equimetrics_integration`
--
ALTER TABLE `equimetrics_integration`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idp`
--
ALTER TABLE `idp`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idp_approvals`
--
ALTER TABLE `idp_approvals`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idp_areas_of_exposure`
--
ALTER TABLE `idp_areas_of_exposure`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=267;

--
-- AUTO_INCREMENT for table `idp_development_activities`
--
ALTER TABLE `idp_development_activities`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idp_extra_tables`
--
ALTER TABLE `idp_extra_tables`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=107;

--
-- AUTO_INCREMENT for table `idp_headers`
--
ALTER TABLE `idp_headers`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `idp_items`
--
ALTER TABLE `idp_items`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=108;

--
-- AUTO_INCREMENT for table `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `positions`
--
ALTER TABLE `positions`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=103;

--
-- AUTO_INCREMENT for table `recent_actions`
--
ALTER TABLE `recent_actions`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=910;

--
-- AUTO_INCREMENT for table `user_roles`
--
ALTER TABLE `user_roles`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=1066;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `audit_logs`
--
ALTER TABLE `audit_logs`
  ADD CONSTRAINT `fk_audit_logs_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_approvals`
--
ALTER TABLE `cl_approvals`
  ADD CONSTRAINT `fk_cl_approvals_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_approvals_user` FOREIGN KEY (`approver_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_employee_logs`
--
ALTER TABLE `cl_employee_logs`
  ADD CONSTRAINT `fk_cl_employee_logs_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_employee_logs_user` FOREIGN KEY (`employee_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_headers`
--
ALTER TABLE `cl_headers`
  ADD CONSTRAINT `fk_cl_headers_cycle` FOREIGN KEY (`cycle_id`) REFERENCES `cycles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_headers_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_headers_employee` FOREIGN KEY (`employee_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_headers_hr` FOREIGN KEY (`hr_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_headers_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_headers_supervisor` FOREIGN KEY (`supervisor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `cl_hr_logs`
--
ALTER TABLE `cl_hr_logs`
  ADD CONSTRAINT `fk_cl_hr_logs_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_hr_logs_user` FOREIGN KEY (`hr_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_items`
--
ALTER TABLE `cl_items`
  ADD CONSTRAINT `fk_cl_items_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_items_cl_header_id` FOREIGN KEY (`cl_header_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_items_competency` FOREIGN KEY (`competency_id`) REFERENCES `competencies` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_manager_logs`
--
ALTER TABLE `cl_manager_logs`
  ADD CONSTRAINT `fk_cl_manager_logs_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_manager_logs_user` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_submissions`
--
ALTER TABLE `cl_submissions`
  ADD CONSTRAINT `fk_cl_submissions_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cl_submissions_user` FOREIGN KEY (`submitted_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `cl_supervisor_logs`
--
ALTER TABLE `cl_supervisor_logs`
  ADD CONSTRAINT `fk_cl_supervisor_logs_cl` FOREIGN KEY (`cl_id`) REFERENCES `cl_headers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_cl_supervisor_logs_user` FOREIGN KEY (`supervisor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `competency_approvals`
--
ALTER TABLE `competency_approvals`
  ADD CONSTRAINT `fk_competency_approvals_leveling` FOREIGN KEY (`leveling_id`) REFERENCES `competency_leveling` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_competency_approvals_user` FOREIGN KEY (`approver_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `competency_leveling`
--
ALTER TABLE `competency_leveling`
  ADD CONSTRAINT `fk_comp_leveling_cycle` FOREIGN KEY (`cycle_id`) REFERENCES `cycles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_comp_leveling_employee` FOREIGN KEY (`employee_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_comp_leveling_hr` FOREIGN KEY (`hr_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_comp_leveling_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `competency_leveling_attachments`
--
ALTER TABLE `competency_leveling_attachments`
  ADD CONSTRAINT `fk_cla_leveling` FOREIGN KEY (`leveling_id`) REFERENCES `competency_leveling` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_cla_user` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `competency_workflow_steps`
--
ALTER TABLE `competency_workflow_steps`
  ADD CONSTRAINT `fk_cws_template` FOREIGN KEY (`template_id`) REFERENCES `competency_workflow_templates` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `department_competencies`
--
ALTER TABLE `department_competencies`
  ADD CONSTRAINT `fk_dc_competency` FOREIGN KEY (`competency_id`) REFERENCES `competencies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_dc_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `equimetrics_integration`
--
ALTER TABLE `equimetrics_integration`
  ADD CONSTRAINT `fk_equimetrics_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `idp`
--
ALTER TABLE `idp`
  ADD CONSTRAINT `fk_idp_cycle` FOREIGN KEY (`cycle_id`) REFERENCES `cycles` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_employee` FOREIGN KEY (`employee_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_hr` FOREIGN KEY (`hr_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `idp_approvals`
--
ALTER TABLE `idp_approvals`
  ADD CONSTRAINT `fk_idp_approvals_idp` FOREIGN KEY (`idp_id`) REFERENCES `idp` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_approvals_user` FOREIGN KEY (`approver_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

--
-- Constraints for table `idp_areas_of_exposure`
--
ALTER TABLE `idp_areas_of_exposure`
  ADD CONSTRAINT `fk_idp_area_extra` FOREIGN KEY (`extra_table_id`) REFERENCES `idp_extra_tables` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `idp_development_activities`
--
ALTER TABLE `idp_development_activities`
  ADD CONSTRAINT `fk_idp_dev_item` FOREIGN KEY (`idp_item_id`) REFERENCES `idp_items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `idp_extra_tables`
--
ALTER TABLE `idp_extra_tables`
  ADD CONSTRAINT `fk_idp_extra_item` FOREIGN KEY (`idp_item_id`) REFERENCES `idp_items` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `idp_headers`
--
ALTER TABLE `idp_headers`
  ADD CONSTRAINT `fk_idp_headers_cl_header` FOREIGN KEY (`cl_header_id`) REFERENCES `cl_headers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_headers_employee` FOREIGN KEY (`employee_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_headers_idp` FOREIGN KEY (`idp_id`) REFERENCES `idp` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_headers_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_headers_supervisor` FOREIGN KEY (`supervisor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `idp_items`
--
ALTER TABLE `idp_items`
  ADD CONSTRAINT `fk_idp_items_competency` FOREIGN KEY (`competency_id`) REFERENCES `competencies` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_items_header` FOREIGN KEY (`header_id`) REFERENCES `idp_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_idp_items_idp_header` FOREIGN KEY (`idp_header_id`) REFERENCES `idp_headers` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `fk_notifications_recipient` FOREIGN KEY (`recipient_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `positions`
--
ALTER TABLE `positions`
  ADD CONSTRAINT `fk_positions_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `position_competencies`
--
ALTER TABLE `position_competencies`
  ADD CONSTRAINT `fk_pc_competency` FOREIGN KEY (`competency_id`) REFERENCES `competencies` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pc_position` FOREIGN KEY (`position_id`) REFERENCES `positions` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_am` FOREIGN KEY (`am_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_cycle` FOREIGN KEY (`review_period_id`) REFERENCES `cycles` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_manager` FOREIGN KEY (`manager_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_users_position` FOREIGN KEY (`position_id`) REFERENCES `positions` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `user_roles`
--
ALTER TABLE `user_roles`
  ADD CONSTRAINT `user_roles_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `user_roles_ibfk_2` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

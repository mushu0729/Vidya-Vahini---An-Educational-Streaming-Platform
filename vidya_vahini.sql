-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3307
-- Generation Time: Feb 03, 2026 at 03:31 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `vidya vahini`
--

-- --------------------------------------------------------

--
-- Table structure for table `comments`
--

CREATE TABLE `comments` (
  `id` int(11) NOT NULL,
  `lecture_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `content` text NOT NULL,
  `status` enum('published','held','spam') NOT NULL DEFAULT 'published',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `followers`
--

CREATE TABLE `followers` (
  `id` int(11) NOT NULL,
  `follower_id` int(11) NOT NULL,
  `followed_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `followers`
--

INSERT INTO `followers` (`id`, `follower_id`, `followed_id`, `created_at`) VALUES
(12, 1, 2, '2025-08-25 11:44:14'),
(13, 2, 1, '2025-09-07 09:38:26'),
(14, 1, 4, '2025-10-15 05:07:17'),
(16, 4, 1, '2025-10-15 05:47:58'),
(17, 3, 2, '2026-01-28 15:49:10'),
(18, 3, 5, '2026-01-28 15:49:14');

-- --------------------------------------------------------

--
-- Table structure for table `lectures`
--

CREATE TABLE `lectures` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `video_path` varchar(255) NOT NULL,
  `duration` varchar(10) DEFAULT NULL,
  `thumbnail` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `visibility` enum('public','unlisted','private') NOT NULL DEFAULT 'public',
  `status` enum('draft','processing','published') NOT NULL DEFAULT 'published',
  `scheduled_at` datetime DEFAULT NULL,
  `thumbnail_path` varchar(255) DEFAULT NULL,
  `duration_seconds` int(11) DEFAULT NULL,
  `language` varchar(16) DEFAULT NULL,
  `audience_kids` tinyint(1) NOT NULL DEFAULT 0,
  `category` varchar(64) DEFAULT NULL,
  `video_480p` varchar(255) DEFAULT NULL,
  `video_720p` varchar(255) DEFAULT NULL,
  `video_1080p` varchar(255) DEFAULT NULL,
  `caption_file` varchar(255) DEFAULT NULL,
  `hls_master` varchar(255) DEFAULT NULL,
  `summary` text DEFAULT NULL,
  `video_360p` varchar(255) DEFAULT NULL,
  `video_380p` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `lectures`
--

INSERT INTO `lectures` (`id`, `user_id`, `title`, `description`, `video_path`, `duration`, `thumbnail`, `created_at`, `visibility`, `status`, `scheduled_at`, `thumbnail_path`, `duration_seconds`, `language`, `audience_kids`, `category`, `video_480p`, `video_720p`, `video_1080p`, `caption_file`, `hls_master`, `summary`, `video_360p`, `video_380p`) VALUES
(1, 1, 'test', 'test', 'day_1.mp4', '0:31', 'uploads/videos/day_1_thumb.jpg', '2025-08-25 10:48:30', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
(10, 2, 'test 2', 'sdfsdg', 'user_2_day_2.mp4', '0:18', 'uploads/videos/user_2_day_2_thumb.jpg', '2025-08-27 08:48:27', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, 'user_2_day_2_480p.mp4', 'user_2_day_2_720p.mp4', 'user_2_day_2_1080p.mp4', NULL, 'uploads/videos/hls_user_2_video_10/master.m3u8', NULL, NULL, NULL),
(14, 1, 'test 333333', 'wetwrtSADGFsgrfewrgheg', 'user_1_Recording_2025-03-15_205329.mp4', '0:17', 'uploads/videos/thumb_1_e7ff2a7b29ef43ab.png', '2025-08-27 18:43:13', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, 'user_1_Recording_2025-03-15_205329_480p.mp4', 'user_1_Recording_2025-03-15_205329_720p.mp4', 'user_1_Recording_2025-03-15_205329_1080p.mp4', NULL, 'uploads/videos/hls_user_1_video_14/master.m3u8', NULL, NULL, NULL),
(15, 2, 'test 4', 'argetyh', 'user_2_11.mp4', '0:05', 'uploads/videos/thumb_2_1756321065_wallpaper-mania.com_High_resolution_wallpaper_background_ID_77701456574.jpg', '2025-08-27 18:57:45', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, 'user_2_11_480p.mp4', 'user_2_11_720p.mp4', 'user_2_11_1080p.mp4', NULL, 'uploads/videos/hls_user_2_video_15/master.m3u8', NULL, NULL, NULL),
(16, 4, 'My first java project', 'Clinic management using node js and react', 'user_4_video_demo_1_3.mp4', '1:14', 'uploads/videos/thumb_4_1760505153_Screenshot_2025-09-13_124816.png', '2025-10-15 05:12:33', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, 'user_4_video_demo_1_3_480p.mp4', 'user_4_video_demo_1_3_720p.mp4', 'user_4_video_demo_1_3_1080p.mp4', NULL, 'uploads/videos/hls_user_4_video_16/master.m3u8', NULL, NULL, NULL),
(18, 3, 'test quiz', 'agr', 'user_3_day_1.mp4', '0:31', 'uploads/videos/thumb_18.jpg', '2025-11-04 16:10:38', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_3_video_18/master.m3u8', NULL, 'user_3_day_1_360p.mp4', 'user_3_day_1_380p.mp4'),
(24, 1, 'test', 'sfg', 'user_1_day_2.mp4', '0:18', 'uploads/videos/thumb_24.jpg', '2025-11-06 12:49:43', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_1_video_24/master.m3u8', NULL, 'user_1_day_2_360p.mp4', 'user_1_day_2_380p.mp4'),
(25, 1, 'test quiz 4', 'fdg', 'user_1_day_2.mp4', '0:18', 'uploads/videos/thumb_25.jpg', '2025-11-06 13:11:06', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_1_video_25/master.m3u8', NULL, 'user_1_day_2_360p.mp4', 'user_1_day_2_380p.mp4'),
(26, 3, 'test day 2', 'quiz', 'user_3_day_2.mp4', '0:18', 'uploads/videos/thumb_26.jpg', '2025-11-07 15:38:30', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_3_video_26/master.m3u8', NULL, 'user_3_day_2_360p.mp4', 'user_3_day_2_380p.mp4'),
(27, 3, 'test 2 day 2 ', 'quiz', 'user_3_day_2.mp4', '0:18', 'uploads/videos/thumb_27.jpg', '2025-11-07 15:42:11', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_3_video_27/master.m3u8', NULL, 'user_3_day_2_360p.mp4', 'user_3_day_2_380p.mp4'),
(28, 3, 'test 3 day 2', 'quiz', 'user_3_day_2.mp4', '0:18', 'uploads/videos/thumb_28.jpg', '2025-11-07 15:47:26', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_3_video_28/master.m3u8', NULL, 'user_3_day_2_360p.mp4', 'user_3_day_2_380p.mp4'),
(29, 3, 'test 4 day 2', 'quiz', 'user_3_day_2.mp4', '0:18', 'uploads/videos/thumb_29.jpg', '2025-11-07 16:02:28', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_3_video_29/master.m3u8', NULL, 'user_3_day_2_360p.mp4', 'user_3_day_2_380p.mp4'),
(30, 8, 'Final quiz test', '30 seconds', 'user_8_day_1.mp4', '0:31', 'uploads/videos/thumb_30.jpg', '2025-11-07 16:55:15', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_8_video_30/master.m3u8', NULL, 'user_8_day_1_360p.mp4', 'user_8_day_1_380p.mp4'),
(31, 8, 'test quiz', 'asd', 'user_8_day_2.mp4', '0:18', 'uploads/videos/thumb_31.jpg', '2025-11-07 17:07:03', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_8_video_31/master.m3u8', NULL, 'user_8_day_2_360p.mp4', 'user_8_day_2_380p.mp4'),
(32, 8, 'final after debug false', 'test quiz', 'user_8_day_1.mp4', '0:31', 'uploads/videos/thumb_32.jpg', '2025-11-07 17:09:07', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_8_video_32/master.m3u8', NULL, 'user_8_day_1_360p.mp4', 'user_8_day_1_380p.mp4'),
(33, 10, 'C fundamentals', 'Cprogramming', 'user_10_videoplayback.mp4', '8:04', 'uploads/videos/thumb_33.jpg', '2025-11-09 07:42:50', 'public', 'published', NULL, NULL, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, 'uploads/videos/hls_user_10_video_33/master.m3u8', NULL, 'user_10_videoplayback_360p.mp4', 'user_10_videoplayback_380p.mp4');

-- --------------------------------------------------------

--
-- Table structure for table `lecture_tags`
--

CREATE TABLE `lecture_tags` (
  `lecture_id` int(11) NOT NULL,
  `tag_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `live_comments`
--

CREATE TABLE `live_comments` (
  `id` int(11) NOT NULL,
  `stream_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `comment` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `live_comments`
--

INSERT INTO `live_comments` (`id`, `stream_id`, `user_id`, `comment`, `created_at`) VALUES
(1, 18, 1, 'dfh', '2025-09-19 13:18:18'),
(2, 21, 1, 'testing successful\r\n', '2025-09-28 11:13:26'),
(3, 24, 1, 'hello ', '2025-10-15 05:22:06');

-- --------------------------------------------------------

--
-- Table structure for table `live_likes`
--

CREATE TABLE `live_likes` (
  `id` int(11) NOT NULL,
  `stream_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `reaction` enum('like','dislike') DEFAULT 'like',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `live_likes`
--

INSERT INTO `live_likes` (`id`, `stream_id`, `user_id`, `reaction`, `created_at`) VALUES
(1, 18, 1, 'dislike', '2025-09-19 13:17:56'),
(7, 18, 2, 'like', '2025-09-19 13:25:55'),
(10, 19, 2, 'like', '2025-09-28 07:17:48'),
(11, 19, 3, 'like', '2025-09-28 08:16:01'),
(12, 21, 1, 'like', '2025-09-28 11:10:56'),
(14, 24, 1, 'like', '2025-10-15 05:21:54'),
(15, 25, 4, 'like', '2025-10-15 05:29:21'),
(16, 28, 1, 'like', '2025-11-03 15:45:21'),
(17, 35, 3, 'like', '2026-01-07 07:00:49'),
(18, 36, 1, 'like', '2026-01-08 04:25:20');

-- --------------------------------------------------------

--
-- Table structure for table `live_streams`
--

CREATE TABLE `live_streams` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `thumbnail` varchar(255) DEFAULT NULL,
  `rtmp_url` varchar(255) DEFAULT NULL,
  `stream_key` varchar(64) DEFAULT NULL,
  `status` enum('scheduled','live','ended') DEFAULT 'scheduled',
  `scheduled_time` datetime DEFAULT NULL,
  `started_at` timestamp NULL DEFAULT NULL,
  `ended_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `live_streams`
--

INSERT INTO `live_streams` (`id`, `user_id`, `title`, `description`, `thumbnail`, `rtmp_url`, `stream_key`, `status`, `scheduled_time`, `started_at`, `ended_at`, `created_at`) VALUES
(11, 1, 'test 1', 'argty', 'uploads/live/thumbnail/live_1_1756489876.jpg', 'rtmp://localhost/live', 'W2uDEg', 'ended', NULL, NULL, NULL, '2025-08-29 17:51:16'),
(12, 1, 'test 2', 'asgfrdah', 'uploads/live/thumbnail/live_1_1756552956.jpg', 'rtmp://localhost/live', 'jpxUAg', 'ended', NULL, NULL, NULL, '2025-08-30 11:22:36'),
(13, 1, 'test 555', 'etyywy', 'uploads/live/thumbnail/live_1_1756707845.jpg', 'rtmp://localhost/live', 'xhPrBV', 'ended', NULL, NULL, NULL, '2025-09-01 06:24:05'),
(14, 1, 'sgrtg', 'fshdgj', 'uploads/live/thumbnail/live_1_1757237967.jpg', 'rtmp://localhost/live', 'e9m1sh', 'ended', NULL, NULL, NULL, '2025-09-07 09:39:27'),
(15, 1, 'jkjv', 'hkb', 'uploads/live/thumbnail/live_1_1757238136.jpg', 'rtmp://localhost/live', 'kqsKMp', 'ended', NULL, NULL, NULL, '2025-09-07 09:42:16'),
(16, 1, 'test', 'wegt', 'uploads/live/thumbnail/live_1_1757483981.jpg', 'rtmp://localhost/live', 'Ch1tiO', 'ended', NULL, NULL, NULL, '2025-09-10 05:59:41'),
(17, 1, 'sgfgrwtsgsg', '', 'uploads/live/thumbnail/live_1_1758119621.jpg', 'rtmp://localhost/live', 'Web7WM', 'ended', NULL, NULL, NULL, '2025-09-17 14:33:41'),
(18, 1, 'sv', 'sg', 'uploads/live/thumbnail/live_1_1758182853.jpg', 'rtmp://localhost/live', 'SVIRqe', 'ended', NULL, NULL, NULL, '2025-09-18 08:07:33'),
(19, 3, 'sdtryh', 'adsrtyg', 'uploads/live/thumbnail/live_3_1759043834.jpg', 'rtmp://localhost/live', 'eXBtF3', 'ended', NULL, NULL, NULL, '2025-09-28 07:17:14'),
(20, 3, 'sertuhy', 'srtu', 'uploads/live/thumbnail/live_3_1759047593.jpg', 'rtmp://localhost/live', 'DNq9em', 'ended', NULL, NULL, NULL, '2025-09-28 08:19:53'),
(21, 1, 'Testing', 'Testing Live stream', 'uploads/live/thumbnail/live_1_1759057748.jpg', 'rtmp://localhost/live', 'RVPQIp', 'ended', NULL, NULL, NULL, '2025-09-28 11:09:08'),
(22, 1, 'testing', 'testing 123', 'uploads/live/thumbnail/live_1_1759120990.jpg', 'rtmp://localhost/live', 'f03Ez1', 'ended', NULL, NULL, NULL, '2025-09-29 04:43:10'),
(23, 2, 'test', 'stsr', 'uploads/live/thumbnail/live_2_1759122222.jpg', 'rtmp://localhost/live', 'oLVkrS', 'ended', NULL, NULL, NULL, '2025-09-29 05:03:42'),
(24, 4, 'My fiest live', 'iytyrki5riujtryh', 'uploads/live/thumbnail/live_4_1760505396.jpg', 'rtmp://localhost/live', 'fWDM7w', 'ended', NULL, NULL, NULL, '2025-10-15 05:16:36'),
(25, 1, 'test ', 'dfg\r\n', 'uploads/live/thumbnail/live_1_1760505795.jpg', 'rtmp://localhost/live', 'jw612Y', 'ended', NULL, NULL, NULL, '2025-10-15 05:23:15'),
(26, 1, 'test', 'afafd', 'uploads/live/thumbnail/live_1_1760506261.jpg', 'rtmp://localhost/live', '2JqcLq', 'ended', NULL, NULL, NULL, '2025-10-15 05:31:01'),
(27, 4, 'hiuh', 'fdbd', 'uploads/live/thumbnail/live_4_1760506894.jpg', 'rtmp://localhost/live', 'L49vtJ', 'ended', NULL, NULL, NULL, '2025-10-15 05:41:34'),
(28, 1, 'wetr', 'QWER', 'uploads/live/thumbnail/live_1_1762184586.jpg', 'rtmp://localhost/live', 'hptXMm', 'ended', NULL, NULL, NULL, '2025-11-03 15:43:06'),
(29, 1, 'WEF', 'aewst', 'uploads/live/thumbnail/live_1_1762186717.jpg', 'rtmp://localhost/live', 'WsOnoH', 'ended', NULL, NULL, NULL, '2025-11-03 16:18:37'),
(30, 10, 'Live Stream demo', 'live demo', 'uploads/live/thumbnail/live_10_1762674556.jpg', 'rtmp://localhost/live', 'kBbnxm', 'live', NULL, NULL, NULL, '2025-11-09 07:49:16'),
(31, 3, 'test', 'dgg', 'uploads/live/thumbnail/live_3_1762750354.jpg', 'rtmp://localhost/live', '9gPCeE', 'ended', NULL, NULL, NULL, '2025-11-10 04:52:34'),
(32, 2, 'wqewtreg', 'wdwefterg', 'uploads/live/thumbnail/live_2_1762752307.jpg', 'rtmp://localhost/live', 'la70vZ', 'ended', NULL, NULL, NULL, '2025-11-10 05:25:07'),
(33, 2, 'ewret', 'r3q4t45t', 'uploads/live/thumbnail/live_2_1762753262.jpg', 'rtmp://localhost/live', 'q83Mhx', 'live', NULL, NULL, NULL, '2025-11-10 05:41:02'),
(34, 1, 'test', 'wet', NULL, 'rtmp://localhost/live', 'Axh4LM', 'ended', NULL, NULL, NULL, '2025-11-12 15:13:11'),
(35, 3, 'sdf', 'sdg', NULL, 'rtmp://localhost/live', 'mRtKJP', 'ended', NULL, NULL, NULL, '2026-01-07 06:54:46'),
(36, 1, 'Final Exam Test', 'showing demonstaration to external examinar', 'uploads/live/thumbnail/live_1_1767845725.jpg', 'rtmp://localhost/live', 'ASskmA', 'live', NULL, NULL, NULL, '2026-01-08 04:15:25');

-- --------------------------------------------------------

--
-- Table structure for table `live_viewers`
--

CREATE TABLE `live_viewers` (
  `id` int(11) NOT NULL,
  `stream_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `last_seen` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `live_viewers`
--

INSERT INTO `live_viewers` (`id`, `stream_id`, `user_id`, `last_seen`) VALUES
(1, 18, 2, '2025-09-19 14:07:42'),
(5, 18, 1, '2025-09-19 14:07:48'),
(6, 19, 2, '2025-09-28 08:14:03'),
(8, 19, 3, '2025-09-28 08:18:22'),
(23, 20, 3, '2025-09-28 08:21:30'),
(24, 20, 2, '2025-09-28 08:21:14'),
(27, 21, 1, '2025-09-29 04:40:27'),
(40, 22, 1, '2025-09-29 05:07:37'),
(41, 23, 2, '2025-09-29 05:05:41'),
(43, 24, 1, '2025-10-15 05:35:54'),
(48, 25, 4, '2025-10-15 05:29:13'),
(50, 25, 1, '2025-10-15 05:27:23'),
(56, 26, 4, '2025-10-15 05:31:51'),
(57, 26, 1, '2025-10-15 05:31:52'),
(59, 24, 4, '2025-10-15 05:34:51'),
(63, 27, 1, '2025-10-15 05:43:17'),
(64, 27, 4, '2025-10-15 05:43:30'),
(65, 28, 1, '2025-11-03 15:45:03'),
(68, 29, 1, '2025-11-03 16:32:21'),
(71, 30, 10, '2025-11-10 06:06:03'),
(74, 31, 3, '2025-11-10 05:34:25'),
(78, 31, 2, '2025-11-10 05:40:25'),
(83, 32, 2, '2025-11-10 05:31:07'),
(86, 30, 2, '2025-11-10 05:54:58'),
(96, 33, 10, '2025-11-10 06:05:42'),
(99, 33, 3, '2025-11-10 06:45:53'),
(100, 34, 1, '2025-11-13 04:20:40'),
(103, 34, 2, '2025-11-13 04:32:04'),
(104, 34, 3, '2026-01-07 06:56:54'),
(105, 35, 3, '2026-01-07 07:23:09'),
(108, 36, 1, '2026-01-08 04:17:52');

-- --------------------------------------------------------

--
-- Table structure for table `live_waiting`
--

CREATE TABLE `live_waiting` (
  `id` int(11) NOT NULL,
  `stream_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `joined_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notes`
--

CREATE TABLE `notes` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `filename` varchar(255) NOT NULL,
  `filepath` varchar(255) NOT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `price` decimal(10,2) DEFAULT 0.00
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `notes`
--

INSERT INTO `notes` (`id`, `user_id`, `title`, `description`, `filename`, `filepath`, `uploaded_at`, `price`) VALUES
(3, 1, 'Electronic safe vault', 'project', 'Electronic-Safe-Vault.pptx', 'uploads/notes/Electronic-Safe-Vault.pptx', '2025-11-03 14:18:13', 0.00),
(4, 1, 'Sujnana Nidhi ', 'Application form ', 'Sujnananidhi_2024-25_Format_12.pdf', 'uploads/notes/Sujnananidhi_2024-25_Format_12.pdf', '2025-11-03 14:18:49', 0.00),
(5, 1, 'Tap academy', 'sdg', 'Team_TAP_ACADEMY.docx', 'uploads/notes/Team_TAP_ACADEMY.docx', '2025-11-03 14:23:22', 0.00),
(7, 10, 'Student Workbook', 'workbook', 'Student_Workbook.pdf', 'uploads/notes/Student_Workbook.pdf', '2025-11-09 07:48:07', 0.00),
(8, 3, 'Vidya Vahini Report', 'Final Report', 'main_report.pdf', 'uploads/notes/main_report.pdf', '2025-11-09 17:37:35', 30.00),
(9, 11, 'dd5d6', 'hugvyv', 'AICTE_B4_PD_Completion-616.pdf', 'uploads/notes/AICTE_B4_PD_Completion-616.pdf', '2025-11-12 15:23:05', 22.00);

-- --------------------------------------------------------

--
-- Table structure for table `purchases`
--

CREATE TABLE `purchases` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `note_id` int(11) NOT NULL,
  `purchased_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `purchases`
--

INSERT INTO `purchases` (`id`, `user_id`, `note_id`, `purchased_at`) VALUES
(1, 3, 8, '2025-11-09 23:20:02'),
(2, 1, 9, '2025-11-12 20:53:55'),
(3, 11, 8, '2025-11-12 20:56:56'),
(4, 3, 9, '2026-01-07 12:40:12');

-- --------------------------------------------------------

--
-- Table structure for table `quiz_attempts`
--

CREATE TABLE `quiz_attempts` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `video_id` int(11) NOT NULL,
  `score` decimal(5,2) NOT NULL,
  `accuracy` decimal(5,2) NOT NULL,
  `attempted_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quiz_attempts`
--

INSERT INTO `quiz_attempts` (`id`, `user_id`, `video_id`, `score`, `accuracy`, `attempted_at`) VALUES
(1, 3, 29, 2.00, 100.00, '2025-11-09 23:31:12'),
(2, 3, 29, 2.00, 100.00, '2025-11-10 12:19:33'),
(3, 11, 29, 2.00, 100.00, '2025-11-12 20:56:23');

-- --------------------------------------------------------

--
-- Table structure for table `quiz_questions`
--

CREATE TABLE `quiz_questions` (
  `id` int(11) NOT NULL,
  `video_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `question` text DEFAULT NULL,
  `opt_a` text DEFAULT NULL,
  `opt_b` text DEFAULT NULL,
  `opt_c` text DEFAULT NULL,
  `opt_d` text DEFAULT NULL,
  `correct` char(1) DEFAULT NULL,
  `answer_text` text DEFAULT NULL,
  `difficulty` enum('Easy','Medium','Hard') DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quiz_questions`
--

INSERT INTO `quiz_questions` (`id`, `video_id`, `user_id`, `question`, `opt_a`, `opt_b`, `opt_c`, `opt_d`, `correct`, `answer_text`, `difficulty`, `created_at`) VALUES
(1, 29, NULL, 'What did Vidya Vahini successfully do?', 'a authentication in', 'and on .', 'implemented google', 'in now google', 'C', 'implemented google', 'Easy', '2025-11-07 21:33:16'),
(2, 29, NULL, 'What databases are working on storing user data in?', 'in . user', 'xamp, pMySQL and adding', 'Vidya now a', 'on google Vahini,', 'B', 'xamp, pMySQL and adding', 'Easy', '2025-11-07 21:33:16'),
(3, 32, NULL, 'On what was Vidya Vahini\'s platform built?', 'foundation of', 'video the one', 'the navigation video', 'day built streaming', 'A', 'foundation of', 'Easy', '2025-11-07 22:40:03'),
(4, 32, NULL, 'What navigation bar was built on day one?', 'built Vahini was', 'built of one,', '. on streaming', 'navbar, header, footer, and', 'D', 'navbar, header, footer, and', 'Easy', '2025-11-07 22:40:03'),
(5, 33, NULL, 'What is the name of Pavna from Programmys?', 'welcome we\'ll is', 'me, . .', '. . here', 'to this series', 'D', 'to this series', 'Easy', '2025-11-09 13:25:21'),
(6, 33, NULL, 'What did we use to create the enum named size?', '. Pavna from', 'learn series now', 'the keyword to create', 'on and have', 'C', 'the keyword to create', 'Easy', '2025-11-09 13:25:21'),
(7, 33, NULL, 'What\'s the first step?', 'now let\'s get started', 'started. learn this', '. also is', 'create this C', 'A', 'now let\'s get started', 'Easy', '2025-11-09 13:25:21'),
(8, 33, NULL, 'What will we do in addition to learning to create variables?', 'learn to create variables', 'series keyword on', '. is series', 'to enum the', 'A', 'learn to create variables', 'Easy', '2025-11-09 13:25:21');

-- --------------------------------------------------------

--
-- Table structure for table `quiz_results`
--

CREATE TABLE `quiz_results` (
  `id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `video_id` int(11) DEFAULT NULL,
  `score` int(11) DEFAULT NULL,
  `accuracy` float DEFAULT NULL,
  `time_taken` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quiz_results`
--

INSERT INTO `quiz_results` (`id`, `user_id`, `video_id`, `score`, `accuracy`, `time_taken`, `created_at`) VALUES
(1, 3, 29, 0, 0, 0, '2025-11-07 21:49:56'),
(2, 2, 29, 0, 0, 0, '2025-11-07 21:50:59'),
(3, 1, 29, 2, 100, 0, '2025-11-07 21:52:31'),
(4, 5, 29, 0, 0, 40, '2025-11-07 22:00:36'),
(5, 6, 29, 0, 0, 40, '2025-11-07 22:06:26'),
(6, 7, 29, 2, 100, 100, '2025-11-07 22:13:11'),
(7, 8, 29, 2, 100, 100, '2025-11-07 22:24:34'),
(8, 8, 32, 1, 50, 100, '2025-11-07 22:42:41'),
(9, 10, 29, 2, 100, 100, '2025-11-09 13:26:12'),
(10, 10, 33, 4, 100, 200, '2025-11-09 13:30:01'),
(11, 3, 29, 2, 100, 100, '2025-11-09 23:31:12'),
(12, 3, 29, 2, 100, 100, '2025-11-10 12:19:33'),
(13, 11, 29, 2, 100, 100, '2025-11-12 20:56:23');

-- --------------------------------------------------------

--
-- Table structure for table `tags`
--

CREATE TABLE `tags` (
  `id` int(11) NOT NULL,
  `name` varchar(64) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `type` varchar(50) DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL,
  `time` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `user_id`, `type`, `amount`, `time`) VALUES
(1, 3, 'Top-up (Card)', 30.00, '2025-11-09 16:57:19'),
(2, 3, 'Top-up (Card)', 20.00, '2025-11-09 17:13:59'),
(3, 3, 'Top-up (Card)', 50.00, '2025-11-09 17:23:26'),
(4, 3, 'Purchased: main_report.pdf', -30.00, '2025-11-09 17:50:02'),
(5, 3, 'Sold: main_report.pdf', 18.00, '2025-11-09 17:50:02'),
(6, 3, 'Quiz Reward - Video 29', 30.00, '2025-11-09 18:01:12'),
(7, 3, 'Quiz Reattempt - Video 29', -20.00, '2025-11-10 06:49:33'),
(8, 3, 'Quiz Reward - Video 29', 30.00, '2025-11-10 06:49:33'),
(9, 3, 'Top-up (Card)', 20.00, '2025-11-10 06:50:20'),
(10, 1, 'Top-up (Card)', 2060.00, '2025-11-12 15:23:48'),
(11, 1, 'Purchased: AICTE_B4_PD_Completion-616.pdf', -22.00, '2025-11-12 15:23:55'),
(12, 11, 'Sold: AICTE_B4_PD_Completion-616.pdf', 13.20, '2025-11-12 15:23:55'),
(13, 11, 'Quiz Reward - Video 29', 30.00, '2025-11-12 15:26:23'),
(14, 11, 'Purchased: main_report.pdf', -30.00, '2025-11-12 15:26:56'),
(15, 3, 'Sold: main_report.pdf', 18.00, '2025-11-12 15:26:56'),
(16, 3, 'Purchased: AICTE_B4_PD_Completion-616.pdf', -22.00, '2026-01-07 07:10:12'),
(17, 11, 'Sold: AICTE_B4_PD_Completion-616.pdf', 13.20, '2026-01-07 07:10:12');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) DEFAULT NULL,
  `profile_pic` varchar(255) DEFAULT NULL,
  `qualification` varchar(255) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `live_sessions` int(11) DEFAULT 0,
  `followers` int(11) DEFAULT 0,
  `lectures_attended` int(11) DEFAULT 0,
  `oauth_provider` varchar(50) DEFAULT NULL,
  `oauth_id` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `profile_pic`, `qualification`, `verified`, `live_sessions`, `followers`, `lectures_attended`, `oauth_provider`, `oauth_id`, `created_at`) VALUES
(1, 'Mohammad Mushahedulla', 'iyi.mushu.yt.0729@gmail.com', 'pbkdf2:sha256:600000$KH2QkWVJPlEW46Oj$e4d6b0ec52890f20b782102b9965a71dfc33b8499fae964a4b134a174fc0cba8', '/static/uploads/user_1_Screenshot 2024-11-05 162131.png', 'Engineering', 0, 0, 0, 0, NULL, NULL, '2025-08-23 17:11:39'),
(2, 'test', 'test@gmail.com', 'pbkdf2:sha256:600000$8NQUzj3kmV8yaBec$296f5582d9784e92fe2abcec1bd2e9bda0c19c5cda45d97ecca67013bcc69066', '/static/uploads/user_2_Screenshot_2025-04-11_210237.png', 'god', 0, 0, 0, 0, NULL, NULL, '2025-08-24 16:09:49'),
(3, 'Mohamad Mohiuddin Mushahedulla', 'mushahedulla786@gmail.com', NULL, 'https://lh3.googleusercontent.com/a/ACg8ocIDsTP-2N0OP5p1gPj_Bn2hGEJkRN-HMHVvB_18ks8btPD_qAo=s96-c', 'B.E (Computer Science & Engineereing)', 1, 0, 0, 0, 'google', '114387159427973241341', '2025-09-07 09:37:55'),
(4, 'Deepa C M', 'deepamallesh6307@gmail.com', 'pbkdf2:sha256:600000$o9Smg06NCGaBJesM$e8c0d9e58c1cc37237881fdd272ebfcfd49048059a3e7c5551d1e4112ab5dad1', '/static/uploads/profile/user_4_deepa_photo.jpg', 'BE', 0, 0, 0, 0, NULL, NULL, '2025-10-15 05:06:19'),
(5, 'test2', 'test2@gmail.com', 'pbkdf2:sha256:600000$qR9Lmd1ZgeFYMzvy$81fefefe9103c1be90740bffca9e5c371cbe860f86a7494fbbc0f1553b7c5e4f', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-07 16:29:40'),
(6, 'test 3', 'test3@gmail.com', 'pbkdf2:sha256:600000$bh3y3790rDg1pMcI$aae3fa63e5c402bfa28430904108dc251ea06ff5c43a12f41907cdcbf87f326c', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-07 16:35:28'),
(7, 'test4', 'test4@gmail.com', 'pbkdf2:sha256:600000$65vda5qrcFWSbiLK$df0fa24d10107744f4e98e91ea97a6ecbd77eba1b20addec700518d3cfcc9022', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-07 16:40:08'),
(8, 'test5', 'test5@gmail.com', 'pbkdf2:sha256:600000$xBuYxxyXqefH83sl$95de354fba888c3a87dc9ab17e0825b2e0f8ce2d2837de78e1301198a521c13c', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-07 16:52:30'),
(9, 'ankita', 'ankita@gmail.com', 'pbkdf2:sha256:600000$M2o94DHTLoexN0Iz$92626535ec820789507c7781ea8ea132d957bf5556f407229f421e96ea40d209', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-09 07:39:03'),
(10, 'Mushu', 'mushu@gmail.com', 'pbkdf2:sha256:600000$cSSAQJBcMuSRYwGl$1370c0732cb6890cc796b34871109efde390bfa8ff7bdb1b1358174c603441e8', '/static/uploads/profile/user_10_Blue_Neon_Musical_Talk_Show_Twitch_Logo.png', 'BE (Computer Science and Engineering)', 0, 0, 0, 0, NULL, NULL, '2025-11-09 07:39:49'),
(11, 'MOHAMMED ROSHAN S H', 'roshanshasr@gmail.com', 'pbkdf2:sha256:600000$93cwMPSeOGpswA56$ee49bbec0eb8d01254f772cfa6375cd4167bfd5e6b8e69a4c4b4861270a80591', NULL, NULL, 0, 0, 0, 0, NULL, NULL, '2025-11-12 15:20:00');

-- --------------------------------------------------------

--
-- Table structure for table `user_stream_keys`
--

CREATE TABLE `user_stream_keys` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `stream_key` varchar(64) NOT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `video_comments`
--

CREATE TABLE `video_comments` (
  `id` int(11) NOT NULL,
  `video_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `comment` text NOT NULL,
  `commented_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `video_comments`
--

INSERT INTO `video_comments` (`id`, `video_id`, `user_id`, `comment`, `commented_at`, `created_at`) VALUES
(1, 1, 2, 'fi', '2025-08-25 14:23:35', '2025-08-25 14:23:35'),
(2, 15, 1, 'test comment', '2025-08-30 10:47:11', '2025-08-30 10:47:11'),
(3, 10, 1, 'hgfyc', '2025-09-17 16:49:00', '2025-09-17 16:49:00'),
(4, 14, 1, 'ewty', '2025-09-28 10:49:04', '2025-09-28 10:49:04'),
(5, 14, 4, 'sfgb', '2025-10-15 05:48:24', '2025-10-15 05:48:24');

-- --------------------------------------------------------

--
-- Table structure for table `video_events`
--

CREATE TABLE `video_events` (
  `id` bigint(20) NOT NULL,
  `lecture_id` int(11) NOT NULL,
  `event_type` enum('impression','play','watch_time') NOT NULL,
  `watch_time_seconds` int(11) DEFAULT NULL,
  `ip_hash` char(64) DEFAULT NULL,
  `user_agent` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `video_likes`
--

CREATE TABLE `video_likes` (
  `id` int(11) NOT NULL,
  `video_id` int(11) NOT NULL,
  `reaction` enum('like','dislike') DEFAULT 'like',
  `user_id` int(11) NOT NULL,
  `liked_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `video_likes`
--

INSERT INTO `video_likes` (`id`, `video_id`, `reaction`, `user_id`, `liked_at`, `created_at`) VALUES
(1, 1, 'like', 2, '2025-08-25 14:23:05', '2025-08-25 14:23:05'),
(7, 10, 'like', 2, '2025-08-27 09:13:20', '2025-08-27 09:13:20'),
(9, 14, 'like', 1, '2025-08-28 14:45:26', '2025-08-28 14:45:26'),
(32, 10, 'like', 1, '2025-09-17 17:14:16', '2025-09-17 17:14:16'),
(33, 1, 'like', 1, '2025-09-17 17:24:39', '2025-09-17 17:24:39'),
(41, 15, 'like', 2, '2025-09-19 13:34:07', '2025-09-19 13:34:07'),
(42, 15, 'like', 1, '2025-09-19 13:34:30', '2025-09-19 13:34:30'),
(43, 14, 'like', 2, '2025-09-19 13:46:12', '2025-09-19 13:46:12');

-- --------------------------------------------------------

--
-- Table structure for table `video_views`
--

CREATE TABLE `video_views` (
  `id` int(11) NOT NULL,
  `video_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `viewed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `video_views`
--

INSERT INTO `video_views` (`id`, `video_id`, `user_id`, `ip_address`, `viewed_at`, `created_at`) VALUES
(1, 1, NULL, '127.0.0.1', '2025-08-25 14:07:15', '2025-08-25 14:07:15'),
(2, 1, NULL, '127.0.0.1', '2025-08-25 15:31:54', '2025-08-25 15:31:54'),
(3, 1, NULL, '127.0.0.1', '2025-08-25 16:20:09', '2025-08-25 16:20:09'),
(4, 1, NULL, '127.0.0.1', '2025-08-25 16:54:11', '2025-08-25 16:54:11'),
(5, 1, NULL, '127.0.0.1', '2025-08-25 17:33:25', '2025-08-25 17:33:25'),
(8, 1, NULL, '127.0.0.1', '2025-08-25 18:22:46', '2025-08-25 18:22:46'),
(11, 1, NULL, '127.0.0.1', '2025-08-27 06:00:28', '2025-08-27 06:00:28'),
(16, 1, NULL, '127.0.0.1', '2025-08-27 07:34:48', '2025-08-27 07:34:48'),
(19, 10, NULL, '127.0.0.1', '2025-08-27 08:49:02', '2025-08-27 08:49:02'),
(20, 10, NULL, '127.0.0.1', '2025-08-27 09:19:36', '2025-08-27 09:19:36'),
(21, 1, NULL, '127.0.0.1', '2025-08-27 09:20:33', '2025-08-27 09:20:33'),
(22, 1, NULL, '127.0.0.1', '2025-08-27 16:40:27', '2025-08-27 16:40:27'),
(23, 10, NULL, '127.0.0.1', '2025-08-27 16:47:19', '2025-08-27 16:47:19'),
(26, 10, NULL, '127.0.0.1', '2025-08-27 17:56:26', '2025-08-27 17:56:26'),
(27, 1, NULL, '127.0.0.1', '2025-08-27 18:03:58', '2025-08-27 18:03:58'),
(29, 1, NULL, '127.0.0.1', '2025-08-27 18:44:01', '2025-08-27 18:44:01'),
(30, 15, NULL, '127.0.0.1', '2025-08-28 08:01:14', '2025-08-28 08:01:14'),
(31, 10, NULL, '127.0.0.1', '2025-08-28 12:01:29', '2025-08-28 12:01:29'),
(32, 14, NULL, '127.0.0.1', '2025-08-28 14:45:21', '2025-08-28 14:45:21'),
(33, 14, NULL, '127.0.0.1', '2025-08-29 05:15:07', '2025-08-29 05:15:07'),
(34, 15, NULL, '127.0.0.1', '2025-08-30 10:46:54', '2025-08-30 10:46:54'),
(35, 10, NULL, '127.0.0.1', '2025-09-01 06:17:33', '2025-09-01 06:17:33'),
(36, 1, NULL, '127.0.0.1', '2025-09-01 06:18:33', '2025-09-01 06:18:33'),
(37, 14, NULL, '127.0.0.1', '2025-09-01 06:18:53', '2025-09-01 06:18:53'),
(38, 10, NULL, '127.0.0.1', '2025-09-17 13:41:56', '2025-09-17 13:41:56'),
(39, 10, NULL, '127.0.0.1', '2025-09-17 14:28:06', '2025-09-17 14:28:06'),
(40, 10, NULL, '127.0.0.1', '2025-09-17 16:12:40', '2025-09-17 16:12:40'),
(41, 15, NULL, '127.0.0.1', '2025-09-17 16:20:42', '2025-09-17 16:20:42'),
(42, 14, NULL, '127.0.0.1', '2025-09-17 16:23:33', '2025-09-17 16:23:33'),
(43, 10, NULL, '127.0.0.1', '2025-09-17 16:44:21', '2025-09-17 16:44:21'),
(44, 1, NULL, '127.0.0.1', '2025-09-17 17:11:22', '2025-09-17 17:11:22'),
(45, 10, NULL, '127.0.0.1', '2025-09-17 17:16:17', '2025-09-17 17:16:17'),
(46, 14, NULL, '127.0.0.1', '2025-09-17 17:46:33', '2025-09-17 17:46:33'),
(47, 1, NULL, '127.0.0.1', '2025-09-17 17:50:00', '2025-09-17 17:50:00'),
(48, 10, NULL, '127.0.0.1', '2025-09-17 18:00:07', '2025-09-17 18:00:07'),
(49, 14, NULL, '127.0.0.1', '2025-09-18 07:26:44', '2025-09-18 07:26:44'),
(50, 15, NULL, '127.0.0.1', '2025-09-19 13:26:48', '2025-09-19 13:26:48'),
(51, 14, NULL, '127.0.0.1', '2025-09-19 13:36:46', '2025-09-19 13:36:46'),
(52, 1, NULL, '127.0.0.1', '2025-09-23 17:15:33', '2025-09-23 17:15:33'),
(53, 14, NULL, '127.0.0.1', '2025-09-28 08:58:08', '2025-09-28 08:58:08'),
(54, 14, NULL, '127.0.0.1', '2025-09-28 09:30:29', '2025-09-28 09:30:29'),
(55, 14, NULL, '127.0.0.1', '2025-09-28 10:02:07', '2025-09-28 10:02:07'),
(56, 1, NULL, '127.0.0.1', '2025-09-28 10:17:23', '2025-09-28 10:17:23'),
(57, 14, NULL, '127.0.0.1', '2025-09-28 10:45:17', '2025-09-28 10:45:17'),
(58, 15, NULL, '127.0.0.1', '2025-09-29 05:01:30', '2025-09-29 05:01:30'),
(59, 14, NULL, '127.0.0.1', '2025-09-29 05:09:29', '2025-09-29 05:09:29'),
(60, 1, NULL, '127.0.0.1', '2025-10-05 11:58:57', '2025-10-05 11:58:57'),
(61, 16, NULL, '127.0.0.1', '2025-10-15 05:13:18', '2025-10-15 05:13:18'),
(62, 16, NULL, '10.45.198.15', '2025-10-15 05:15:01', '2025-10-15 05:15:01'),
(63, 16, NULL, '10.45.198.15', '2025-10-15 05:45:28', '2025-10-15 05:45:28'),
(64, 14, NULL, '10.45.198.15', '2025-10-15 05:48:04', '2025-10-15 05:48:04'),
(65, 1, NULL, '127.0.0.1', '2025-10-29 05:08:19', '2025-10-29 05:08:19'),
(66, 10, NULL, '127.0.0.1', '2025-11-03 15:23:57', '2025-11-03 15:23:57'),
(67, 1, NULL, '127.0.0.1', '2025-11-03 15:25:05', '2025-11-03 15:25:05'),
(68, 14, NULL, '127.0.0.1', '2025-11-03 15:25:52', '2025-11-03 15:25:52'),
(69, 1, NULL, '127.0.0.1', '2025-11-03 16:40:13', '2025-11-03 16:40:13'),
(71, 18, NULL, '127.0.0.1', '2025-11-06 11:52:33', '2025-11-06 11:52:33'),
(74, 33, NULL, '127.0.0.1', '2025-11-09 07:51:31', '2025-11-09 07:51:31'),
(75, 1, NULL, '127.0.0.1', '2025-11-10 06:46:08', '2025-11-10 06:46:08'),
(76, 33, NULL, '127.0.0.1', '2025-11-10 06:46:14', '2025-11-10 06:46:14'),
(77, 1, NULL, '10.51.253.196', '2025-11-12 15:18:59', '2025-11-12 15:18:59'),
(78, 1, NULL, '127.0.0.1', '2026-01-07 07:26:24', '2026-01-07 07:26:24'),
(79, 33, NULL, '127.0.0.1', '2026-01-08 04:48:58', '2026-01-08 04:48:58'),
(80, 33, NULL, '127.0.0.1', '2026-01-28 15:49:38', '2026-01-28 15:49:38');

-- --------------------------------------------------------

--
-- Table structure for table `wallet`
--

CREATE TABLE `wallet` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `balance` decimal(10,2) DEFAULT 0.00,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `wallet`
--

INSERT INTO `wallet` (`id`, `user_id`, `balance`, `updated_at`) VALUES
(1, 3, 144.00, '2026-01-07 07:10:12'),
(2, 10, 0.00, '2025-11-10 05:41:33'),
(3, 1, 2038.00, '2025-11-12 15:23:55'),
(4, 11, 26.40, '2026-01-07 07:10:12'),
(5, 2, 0.00, '2025-11-13 04:33:03');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `comments`
--
ALTER TABLE `comments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lecture_id` (`lecture_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `followers`
--
ALTER TABLE `followers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_follow` (`follower_id`,`followed_id`),
  ADD KEY `fk_followed` (`followed_id`);

--
-- Indexes for table `lectures`
--
ALTER TABLE `lectures`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `lecture_tags`
--
ALTER TABLE `lecture_tags`
  ADD PRIMARY KEY (`lecture_id`,`tag_id`),
  ADD KEY `tag_id` (`tag_id`);

--
-- Indexes for table `live_comments`
--
ALTER TABLE `live_comments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `stream_id` (`stream_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `live_likes`
--
ALTER TABLE `live_likes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_like` (`stream_id`,`user_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `live_streams`
--
ALTER TABLE `live_streams`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `live_viewers`
--
ALTER TABLE `live_viewers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `stream_id` (`stream_id`,`user_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `live_waiting`
--
ALTER TABLE `live_waiting`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `stream_id` (`stream_id`,`user_id`);

--
-- Indexes for table `notes`
--
ALTER TABLE `notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `purchases`
--
ALTER TABLE `purchases`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `note_id` (`note_id`);

--
-- Indexes for table `quiz_attempts`
--
ALTER TABLE `quiz_attempts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `quiz_questions`
--
ALTER TABLE `quiz_questions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_quiz_lecture` (`video_id`);

--
-- Indexes for table `quiz_results`
--
ALTER TABLE `quiz_results`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_quiz_results_lecture` (`video_id`),
  ADD KEY `fk_quiz_results_student` (`user_id`);

--
-- Indexes for table `tags`
--
ALTER TABLE `tags`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `user_stream_keys`
--
ALTER TABLE `user_stream_keys`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `stream_key` (`stream_key`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `video_comments`
--
ALTER TABLE `video_comments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `video_id` (`video_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `video_events`
--
ALTER TABLE `video_events`
  ADD PRIMARY KEY (`id`),
  ADD KEY `lecture_id` (`lecture_id`);

--
-- Indexes for table `video_likes`
--
ALTER TABLE `video_likes`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_video_user` (`video_id`,`user_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `video_views`
--
ALTER TABLE `video_views`
  ADD PRIMARY KEY (`id`),
  ADD KEY `video_id` (`video_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `wallet`
--
ALTER TABLE `wallet`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `comments`
--
ALTER TABLE `comments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `followers`
--
ALTER TABLE `followers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `lectures`
--
ALTER TABLE `lectures`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=34;

--
-- AUTO_INCREMENT for table `live_comments`
--
ALTER TABLE `live_comments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `live_likes`
--
ALTER TABLE `live_likes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `live_streams`
--
ALTER TABLE `live_streams`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT for table `live_viewers`
--
ALTER TABLE `live_viewers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=109;

--
-- AUTO_INCREMENT for table `live_waiting`
--
ALTER TABLE `live_waiting`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `notes`
--
ALTER TABLE `notes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `purchases`
--
ALTER TABLE `purchases`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `quiz_attempts`
--
ALTER TABLE `quiz_attempts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `quiz_questions`
--
ALTER TABLE `quiz_questions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `quiz_results`
--
ALTER TABLE `quiz_results`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `tags`
--
ALTER TABLE `tags`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=18;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT for table `user_stream_keys`
--
ALTER TABLE `user_stream_keys`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `video_comments`
--
ALTER TABLE `video_comments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `video_events`
--
ALTER TABLE `video_events`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `video_likes`
--
ALTER TABLE `video_likes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=48;

--
-- AUTO_INCREMENT for table `video_views`
--
ALTER TABLE `video_views`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=81;

--
-- AUTO_INCREMENT for table `wallet`
--
ALTER TABLE `wallet`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `comments`
--
ALTER TABLE `comments`
  ADD CONSTRAINT `comments_ibfk_1` FOREIGN KEY (`lecture_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `followers`
--
ALTER TABLE `followers`
  ADD CONSTRAINT `fk_followed` FOREIGN KEY (`followed_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_follower` FOREIGN KEY (`follower_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lectures`
--
ALTER TABLE `lectures`
  ADD CONSTRAINT `lectures_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `lecture_tags`
--
ALTER TABLE `lecture_tags`
  ADD CONSTRAINT `lecture_tags_ibfk_1` FOREIGN KEY (`lecture_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `lecture_tags_ibfk_2` FOREIGN KEY (`tag_id`) REFERENCES `tags` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `live_comments`
--
ALTER TABLE `live_comments`
  ADD CONSTRAINT `live_comments_ibfk_1` FOREIGN KEY (`stream_id`) REFERENCES `live_streams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `live_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `live_likes`
--
ALTER TABLE `live_likes`
  ADD CONSTRAINT `live_likes_ibfk_1` FOREIGN KEY (`stream_id`) REFERENCES `live_streams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `live_likes_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `live_streams`
--
ALTER TABLE `live_streams`
  ADD CONSTRAINT `live_streams_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `live_viewers`
--
ALTER TABLE `live_viewers`
  ADD CONSTRAINT `live_viewers_ibfk_1` FOREIGN KEY (`stream_id`) REFERENCES `live_streams` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `live_viewers_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `live_waiting`
--
ALTER TABLE `live_waiting`
  ADD CONSTRAINT `live_waiting_ibfk_1` FOREIGN KEY (`stream_id`) REFERENCES `live_streams` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `notes`
--
ALTER TABLE `notes`
  ADD CONSTRAINT `notes_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `purchases`
--
ALTER TABLE `purchases`
  ADD CONSTRAINT `purchases_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchases_ibfk_2` FOREIGN KEY (`note_id`) REFERENCES `notes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `quiz_attempts`
--
ALTER TABLE `quiz_attempts`
  ADD CONSTRAINT `quiz_attempts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `quiz_questions`
--
ALTER TABLE `quiz_questions`
  ADD CONSTRAINT `fk_quiz_lecture` FOREIGN KEY (`video_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `quiz_results`
--
ALTER TABLE `quiz_results`
  ADD CONSTRAINT `fk_quiz_results_lecture` FOREIGN KEY (`video_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_quiz_results_student` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `transactions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `user_stream_keys`
--
ALTER TABLE `user_stream_keys`
  ADD CONSTRAINT `user_stream_keys_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `video_comments`
--
ALTER TABLE `video_comments`
  ADD CONSTRAINT `video_comments_ibfk_1` FOREIGN KEY (`video_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `video_comments_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `video_events`
--
ALTER TABLE `video_events`
  ADD CONSTRAINT `video_events_ibfk_1` FOREIGN KEY (`lecture_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `video_likes`
--
ALTER TABLE `video_likes`
  ADD CONSTRAINT `video_likes_ibfk_1` FOREIGN KEY (`video_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `video_likes_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `video_views`
--
ALTER TABLE `video_views`
  ADD CONSTRAINT `video_views_ibfk_1` FOREIGN KEY (`video_id`) REFERENCES `lectures` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `video_views_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `wallet`
--
ALTER TABLE `wallet`
  ADD CONSTRAINT `wallet_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

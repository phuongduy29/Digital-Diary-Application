-- MySQL dump 10.13  Distrib 8.0.41, for Win64 (x86_64)
--
-- Host: localhost    Database: memorygarden
-- ------------------------------------------------------
-- Server version	8.0.41

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `diary_logs`
--

DROP TABLE IF EXISTS `diary_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `diary_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `id_diary` bigint unsigned NOT NULL,
  `date_create` datetime DEFAULT NULL,
  `date_update` datetime DEFAULT NULL,
  `value_diary` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `diary_logs_id_diary_foreign` (`id_diary`),
  CONSTRAINT `diary_logs_id_diary_foreign` FOREIGN KEY (`id_diary`) REFERENCES `diaries` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `diary_logs`
--

LOCK TABLES `diary_logs` WRITE;
/*!40000 ALTER TABLE `diary_logs` DISABLE KEYS */;
INSERT INTO `diary_logs` VALUES (1,4,'2025-05-01 03:11:08','2025-05-01 03:11:08','biệt động sài gòn 50 năm giải phóng','2025-04-30 20:11:08','2025-04-30 20:11:08'),(2,4,'2025-05-01 03:11:15','2025-05-01 03:11:15','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:15','2025-04-30 20:11:15'),(3,4,'2025-05-01 03:11:27','2025-05-01 03:11:27','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:27','2025-04-30 20:11:27'),(4,4,'2025-05-01 03:11:35','2025-05-01 03:11:35','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:35','2025-04-30 20:11:35'),(5,4,'2025-05-01 03:11:41','2025-05-01 03:11:41','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:41','2025-04-30 20:11:41'),(6,4,'2025-05-01 03:11:51','2025-05-01 03:11:51','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:51','2025-04-30 20:11:51'),(7,4,'2025-05-01 03:11:57','2025-05-01 03:11:57','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:11:57','2025-04-30 20:11:57'),(8,4,'2025-05-01 03:21:57','2025-05-01 03:21:57','biệt động sài gòn 50 năm giải phóng....','2025-04-30 20:21:57','2025-04-30 20:21:57'),(9,4,'2025-05-01 03:44:02','2025-05-01 03:44:02','biệt động sài gòn 50 năm giải phóng........','2025-04-30 20:44:02','2025-04-30 20:44:02'),(10,4,'2025-05-01 03:59:58','2025-05-01 03:59:58','biệt động sài gòn 50 năm giải phóng........','2025-04-30 20:59:58','2025-04-30 20:59:58'),(11,6,'2025-05-02 03:38:40','2025-05-02 03:38:40','vl mấy bà chị nhà bên ồn vcc','2025-05-01 20:38:40','2025-05-01 20:38:40'),(12,4,'2025-05-05 02:38:39','2025-05-05 02:38:39','biệt động sài gòn 50 năm giải phóng........','2025-05-04 19:38:39','2025-05-04 19:38:39'),(13,8,'2025-05-05 02:45:49','2025-05-05 02:45:49','test lần cuối không được mai làm tiếp','2025-05-04 19:45:49','2025-05-04 19:45:49'),(14,12,'2025-05-24 05:21:12','2025-05-24 05:21:12','cá lăng 8kg','2025-05-23 22:21:12','2025-05-23 22:21:12'),(15,12,'2025-05-24 06:12:50','2025-05-24 06:12:50','cá lăng','2025-05-23 23:12:50','2025-05-23 23:12:50');
/*!40000 ALTER TABLE `diary_logs` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-05-25 22:09:20

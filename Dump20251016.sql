-- MySQL dump 10.13  Distrib 8.0.43, for Win64 (x86_64)
--
-- Host: localhost    Database: schvisitor
-- ------------------------------------------------------
-- Server version	8.0.43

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
-- Table structure for table `govid`
--

DROP TABLE IF EXISTS `govid`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `govid` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `id_type` varchar(500) NOT NULL,
  `id_number` varchar(500) NOT NULL,
  `id_photo_path` varchar(500) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_UNIQUE` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=79 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `govid`
--

LOCK TABLES `govid` WRITE;
/*!40000 ALTER TABLE `govid` DISABLE KEYS */;
INSERT INTO `govid` VALUES (8,'Applicants Father Name','PAN Card','ABCDE1234F','uploads\\id_cards\\id_photo_path_1757067856130_pan2.jpg'),(9,'gygygy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757068826069_new-pan-card-apply.jpg'),(10,'Data gdtb ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757069321489_new-pan-card-apply.jpg'),(11,'kahwdgk','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757073696921_new-pan-card-apply.jpg'),(12,'roniiinia hmmure','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757074243052_new-pan-card-apply.jpg'),(13,'raskesh roshan ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757075230730_new-pan-card-apply.jpg'),(14,'Ddmamiyyyy Ten Srsture','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757089187859_new-pan-card-apply.jpg'),(16,'kehfgcsuhuc,n','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757089317759_new-pan-card-apply.jpg'),(17,'ceygf agwdibk','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757089392059_new-pan-card-apply.jpg'),(18,'Ddmiyyyy Ten Srsture','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757097739233_new-pan-card-apply.jpg'),(19,'gautam gambhir','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757100564279_new-pan-card-apply.jpg'),(20,'rohit sharma','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757101561632_new-pan-card-apply.jpg'),(21,'hardik pandy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757102043481_new-pan-card-apply.jpg'),(22,'surya yadav','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757102527106_new-pan-card-apply.jpg'),(23,'manu bhai reddy ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757102752302_new-pan-card-apply.jpg'),(24,'manisha pandy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757103128440_new-pan-card-apply.jpg'),(25,'rakesh kumar ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757103288446_new-pan-card-apply.jpg'),(26,'rohit roy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757107101150_new-pan-card-apply.jpg'),(27,'harry nohara','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757110978294_new-pan-card-apply.jpg'),(28,'ruksaar mohil','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757117118677_new-pan-card-apply.jpg'),(29,'joyti phule','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757118763000_new-pan-card-apply.jpg'),(30,'revati mishra ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757136418695_new-pan-card-apply.jpg'),(31,'Riya choudhary','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757138194180_new-pan-card-apply.jpg'),(32,'rukmini roa ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757140220436_new-pan-card-apply.jpg'),(33,'anish more ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757152483779_new-pan-card-apply.jpg'),(34,'tushar shinde','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757153868861_new-pan-card-apply.jpg'),(35,'nihal wadera','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757226343313_new-pan-card-apply.jpg'),(36,'hhhdsafgf nbbvb','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757231015048_new-pan-card-apply.jpg'),(37,'nihar bhoir','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757315470700_new-pan-card-apply.jpg'),(38,'reshma more','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757320131603_new-pan-card-apply.jpg'),(39,'Kirtan Ajay Bhuta','Aadhaar Card','307165436073','uploads\\id_cards\\id_photo_path_1757332179164_id_capture.jpg'),(40,'rocky shinde','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1757341696376_addhar card.jpeg'),(41,'ronin more ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757341798251_new-pan-card-apply.jpg'),(42,'Dhanajay mali ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757346342029_new-pan-card-apply.jpg'),(43,'rohit sutar','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757346982683_new-pan-card-apply.jpg'),(44,'sahili shinde ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757351971141_new-pan-card-apply.jpg'),(45,'raddhika more','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757353470623_new-pan-card-apply.jpg'),(46,'pranit more ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757353634234_new-pan-card-apply.jpg'),(47,'mira yadav','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757354013865_new-pan-card-apply.jpg'),(48,'naresh modi ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757438902693_new-pan-card-apply.jpg'),(49,'mahesh modi ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757439004978_new-pan-card-apply.jpg'),(50,'riya modire','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757439176065_new-pan-card-apply.jpg'),(51,'manori roy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757439281915_new-pan-card-apply.jpg'),(52,'rashmi desai ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757439381430_new-pan-card-apply.jpg'),(53,'rohit shetty ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757439557208_new-pan-card-apply.jpg'),(54,'rakesh roshan','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757447446389_new-pan-card-apply.jpg'),(55,'taniya mehra','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757448288559_new-pan-card-apply.jpg'),(56,'roshani roa','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757448367361_new-pan-card-apply.jpg'),(57,'rani mote','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757448578122_new-pan-card-apply.jpg'),(58,'vinita mane ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757448685029_new-pan-card-apply.jpg'),(59,'kashish shahid ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757448855752_new-pan-card-apply.jpg'),(60,'lalit more','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757503836575_new-pan-card-apply.jpg'),(61,'kritan','Aadhaar Card','307165436073','uploads\\id_cards\\id_photo_path_1757512692780_id_capture.jpg'),(62,'manish mhalotra ','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1757574374119_addhar card.jpeg'),(63,'Aniket Ayre','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1757576439620_addhar card.jpeg'),(64,'Narsimha shahu','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1757597758366_addhar card.jpeg'),(65,'renuka roy','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757668398081_new-pan-card-apply.jpg'),(66,'Abhishek Bachan','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1757668753456_new-pan-card-apply.jpg'),(67,'Aniket','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1758174793301_addhar card.jpeg'),(70,'Ys Sunt Vi An','Aadhaar Card','307165436073','uploads\\id_cards\\id_photo_path_1758179151684_id_capture.jpg'),(71,'ani moni roni','addhar card ','989998996352','uploads\\id_cards\\id_photo_path_1759087685839_id_capture.jpg'),(72,'The Een A','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1759126114491_id_capture.jpg'),(73,'ronin more','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1759127754506_id_capture.jpg'),(74,'Rahuli jore','Aadhaar Card','983816042099','uploads\\id_cards\\id_photo_path_1759128746229_id_capture.jpg'),(75,'Om Eres Oe','Aadhaar Card','983616842000','uploads\\id_cards\\id_photo_path_1759129372865_id_capture.jpg'),(76,'Swapmil more','Aadhaar Card','983816842099','uploads\\id_cards\\id_photo_path_1759135355041_addhar card.jpeg'),(77,'naresh gadi ','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1759135802059_new-pan-card-apply.jpg'),(78,'Ddmamiyyyy Trus Rate','PAN Card','ABCDE1234A','uploads\\id_cards\\id_photo_path_1759234366078_new-pan-card-apply.jpg');
/*!40000 ALTER TABLE `govid` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `helmets`
--

DROP TABLE IF EXISTS `helmets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `helmets` (
  `id` int NOT NULL AUTO_INCREMENT,
  `helmet_id` varchar(50) NOT NULL,
  `color` varchar(50) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `helmet_id` (`helmet_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `helmets`
--

LOCK TABLES `helmets` WRITE;
/*!40000 ALTER TABLE `helmets` DISABLE KEYS */;
INSERT INTO `helmets` VALUES (1,'HTCS668777','Black','2025-10-09 20:31:05'),(2,'HTCS791695','Red','2025-10-09 20:37:21'),(3,'HTCS394818','black','2025-10-10 07:29:13'),(4,'HTCS647677','red','2025-10-10 10:23:10'),(5,'HTCS774722','Black','2025-10-10 10:56:02'),(6,'HTCS234054','Black','2025-10-10 11:03:16'),(7,'HTCS970063','black','2025-10-10 14:04:21'),(8,'HTCS521487','black','2025-10-10 14:05:06'),(9,'HTCS966817','Black','2025-10-14 09:37:00'),(10,'HTCS881400','Black','2025-10-14 10:51:31'),(11,'HTCS733034','Orange','2025-10-14 11:15:04');
/*!40000 ALTER TABLE `helmets` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `masemp`
--

DROP TABLE IF EXISTS `masemp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `masemp` (
  `id` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(45) NOT NULL,
  `Email` varchar(45) NOT NULL,
  `Phone` varchar(45) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Phone_UNIQUE` (`Phone`),
  UNIQUE KEY `Email_UNIQUE` (`Email`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `masemp`
--

LOCK TABLES `masemp` WRITE;
/*!40000 ALTER TABLE `masemp` DISABLE KEYS */;
INSERT INTO `masemp` VALUES (1,'Aniket Ayare','aniket@company.com','9876543210'),(2,'John Doe','john@company.com','9123456789'),(3,'Priya Sharma','priya@company.com','9988776655'),(19,'Rahul Sharma','rahul@example.com','9870543210'),(20,'Priya Verma','priya@example.com','9120456789'),(21,'Amit Kumar','amit@example.com','9988076655'),(22,'Sneha Patel','sneha@example.com','9090909090');
/*!40000 ALTER TABLE `masemp` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `maspurpose`
--

DROP TABLE IF EXISTS `maspurpose`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `maspurpose` (
  `Id` int NOT NULL AUTO_INCREMENT,
  `PurposeID` varchar(500) NOT NULL,
  PRIMARY KEY (`Id`,`PurposeID`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `maspurpose`
--

LOCK TABLES `maspurpose` WRITE;
/*!40000 ALTER TABLE `maspurpose` DISABLE KEYS */;
INSERT INTO `maspurpose` VALUES (1,'Interview'),(2,'Delivery'),(3,'Meeting'),(4,'Maintenance'),(5,'Visitor');
/*!40000 ALTER TABLE `maspurpose` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `masvisitor`
--

DROP TABLE IF EXISTS `masvisitor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `masvisitor` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(500) NOT NULL,
  `Email` varchar(500) NOT NULL,
  `Phone` varchar(255) NOT NULL,
  `gender` varchar(255) NOT NULL,
  `govid` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Phone_UNIQUE` (`Phone`),
  UNIQUE KEY `Email_UNIQUE` (`Email`),
  UNIQUE KEY `GovID_UNIQUE` (`govid`),
  CONSTRAINT `fk_masvisitor_govid` FOREIGN KEY (`govid`) REFERENCES `govid` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `masvisitor`
--

LOCK TABLES `masvisitor` WRITE;
/*!40000 ALTER TABLE `masvisitor` DISABLE KEYS */;
INSERT INTO `masvisitor` VALUES (1,'manisha pandy','manishapandy33@gmail.com','7410023659','female',NULL),(2,'rakesh kumar ','rakeshkumar33@gmail.com','9696969634','female',NULL),(3,'rohit roy','rohitroy22@gmail.com','7410852369','male',NULL),(4,'harry nohara','harrynohara22@gmail.com','7411023366','male',NULL),(5,'ruksaar mohil','ruksaarmohil99@gmail.com','8985623569','male',NULL),(6,'joyti phule','joytiphul22@gmail.com','9518576423','female',NULL),(7,'revati mishra ','revatimishra33@gmail.com','9868659547','female',NULL),(8,'Riya choudhary','Riyachoudhary@gmail.com','9868654758','female',NULL),(9,'rukmini roa ','rukminiroa33@gmail.com','7854896996','female',NULL),(10,'anish more ','anishmore22@gmail.com','9876965658','male',NULL),(11,'tushar shinde','tusharshinde22@gmail.com','9699645755','male',NULL),(12,'nihal wadera','nihalwadera66@gmail.com','9868972215','male',NULL),(13,'hhhdsafgf nbbvb','asdffre444@gmail.com','7995856853','female',NULL),(14,'nihar bhoir','niharbhoir44@gmail.com','5545879665','female',NULL),(15,'reshma more','reshmamore77@gmail.com','8546976349','female',NULL),(16,'Kirtan Ajay Bhuta','bhuta@gmail.com','7710009140','male',NULL),(17,'rocky shinde','rockyshinde44@gmail.com','9796986587','male',NULL),(18,'ronin more ','roninmore11@gmail.com','7456598665','male',NULL),(19,'Dhanajay mali ','dhanajaymail77@gmail.com','9798965859','male',NULL),(20,'rohit sutar','rohinisutar33@gmail.com','9584765346','female',NULL),(21,'sahili shinde ','sahilishinde33@gamil.com','7488566979','female',NULL),(22,'raddhika more','radhhikamore36@gmail.com','9865895855','female',NULL),(23,'pranit more ','pranitmore77@gmail.com','7845859665','female',NULL),(24,'mira yadav','mirayadav44@gmail.com','7895468579','female',NULL),(25,'naresh modi ','nareshmodi11@gmail.com','7856321565','male',NULL),(26,'mahesh modi ','maheshmodi88@gmail.com','8648659733','male',NULL),(27,'riya modire','riyamodire55@gmail.com','8756493223','female',NULL),(28,'manori roy','manoriroy66554@gmail.com','7156889796','female',NULL),(29,'rashmi desai ','reshmidesai42@gmail.com','9868647559','female',NULL),(30,'rohit shetty ','rohitshetty39@gmail.com','9187546258','male',NULL),(31,'rakesh roshan','rakeshroshan98@gmail.com','9868545726','male',NULL),(32,'taniya mehra','taniyamehra21@gmail.com','8223164979','female',NULL),(33,'roshani roa','roshaniroa45@gmail.com','8463183849','female',NULL),(34,'rani mote','ranimore55@gmail.com','8754692659','female',NULL),(35,'vinita mane ','vinitamane4455@gmail.com','9698468965','female',NULL),(36,'kashish shahid ','kashishshahid233@gmail.com','9764763246','male',NULL),(37,'lalit more','lalitmore98@gmail.com','8456746399','male',NULL),(38,'kritan','sfshyky44@gmail.com','7858699699','male',NULL),(39,'manish mhalotra ','manishmhalotra56@gmail.com','8796496234','male',NULL),(40,'Aniket Chandrakant Ayare','aniayre10@gmail.com','9769624087','Male',NULL),(41,'Narsimha shahu','narsimhashahu222@gmail.com','9786986865','male',NULL),(42,'renuka roy','renukaroy323@gmail.com','undefined','female',NULL),(43,'Abhishek Bachan','abhishekbachan82@gmail.com','9699866966','male',NULL),(44,'Aniket','aniet66@gmail.com','9868659896','male',NULL),(45,'Ys Sunt Vi An','shhbue66@gmail.com','9898969696','male',NULL),(46,'ani moni roni','animonoroni77@gmail.com','9878659966','female',NULL),(47,'The Een A','theeen877@gmail.com','9868969569','female',NULL),(48,'ronin more','roninmore76@gmail.com','9665845866','female',NULL),(49,'Rahuli jore','rahulijore33@gmail.com','9868636488','female',NULL),(50,'Om Eres Oe','dnaui99@gmail.com','9896464616','female',NULL),(53,'naresh gadi ','nareshgadi66@gmail.com','8458763166','male',NULL),(55,'Mena Boy Aq','qkhegbjnaf33@gmail.com','9769659866','Male',NULL),(56,'ronit jaya','ronitjaya33@gmail.com','9869966596','Male',NULL),(57,'Fs Chf','alhdj33@gmail.com','9866956896','Female',NULL),(58,'Ey Be T','aeuiu33@gmail.com','9868695669','Female',NULL),(59,'aniket ayre','aniaikkei66@gmail.com','9898968966','Male',NULL),(60,'roniine moti','ronniinemoti22@gmail.com','9869686996','Female',NULL),(61,'pavitra puinya','pavitrap66@gmail.com','9898996699','Female',NULL),(62,'Pe Ms','pems312@gmail.com','9869964446','Female',NULL),(63,'hgjyg ','rdctf65d@gmail.com','9896989669','Male',NULL),(64,'gvhf  futf','uykbyvkiy33@gmail.com','9869686659','Male',NULL);
/*!40000 ALTER TABLE `masvisitor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transactionalvisitor`
--

DROP TABLE IF EXISTS `transactionalvisitor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transactionalvisitor` (
  `id` int NOT NULL AUTO_INCREMENT,
  `visitorid` int NOT NULL,
  `empid` int DEFAULT NULL,
  `purposeid` int DEFAULT NULL,
  `InTime` datetime DEFAULT NULL,
  `OutTime` datetime DEFAULT NULL,
  `visitorphoto` varchar(1000) NOT NULL,
  `InByID` int DEFAULT NULL,
  `OutByID` int DEFAULT NULL,
  `qrToken` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transactionalvisitor_inby` (`InByID`),
  KEY `fk_transactionalvisitor_outby` (`OutByID`),
  CONSTRAINT `fk_transactionalvisitor_inby` FOREIGN KEY (`InByID`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_transactionalvisitor_outby` FOREIGN KEY (`OutByID`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=95 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transactionalvisitor`
--

LOCK TABLES `transactionalvisitor` WRITE;
/*!40000 ALTER TABLE `transactionalvisitor` DISABLE KEYS */;
INSERT INTO `transactionalvisitor` VALUES (1,2,3,2,NULL,'2025-09-06 02:35:09','stored_images\\visitorPhoto_1757103323944_visitor.jpg',NULL,NULL,NULL),(2,3,3,2,NULL,'2025-09-06 03:13:24','stored_images\\visitorPhoto_1757107144115_visitor.jpg',NULL,NULL,NULL),(3,4,22,1,NULL,'2025-09-06 05:47:02','stored_images\\visitorPhoto_1757111038311_visitor.jpg',NULL,NULL,NULL),(4,5,21,4,'2025-09-06 05:36:03','2025-09-06 06:07:29','stored_images\\visitorPhoto_1757117163975_visitor.jpg',NULL,NULL,NULL),(5,6,1,1,'2025-09-06 06:03:29','2025-09-06 10:58:01','stored_images\\visitorPhoto_1757118809865_visitor.jpg',NULL,NULL,NULL),(6,7,19,3,'2025-09-06 10:57:44','2025-09-06 06:09:56','stored_images\\visitorPhoto_1757136464002_visitor.jpg',NULL,NULL,NULL),(7,8,22,1,'2025-09-06 11:27:11','2025-09-06 06:33:34','stored_images\\visitorPhoto_1757138231908_visitor.jpg',NULL,NULL,NULL),(8,9,21,3,'2025-09-06 12:01:07','2025-09-06 09:55:52','stored_images\\visitorPhoto_1757140267394_visitor.jpg',NULL,NULL,NULL),(9,10,2,4,'2025-09-06 15:25:24','2025-09-06 10:18:40','stored_images\\visitorPhoto_1757152524360_visitor.jpg',NULL,NULL,NULL),(10,11,20,3,'2025-09-06 15:48:30','2025-09-07 06:26:38','stored_images\\visitorPhoto_1757153910399_visitor.jpg',NULL,NULL,NULL),(11,12,20,2,'2025-09-07 11:56:21','2025-09-07 06:26:35','stored_images\\visitorPhoto_1757226381316_visitor.jpg',NULL,NULL,NULL),(12,13,20,4,'2025-09-07 13:14:08','2025-09-08 04:41:16','stored_images\\visitorPhoto_1757231048989_visitor.jpg',NULL,NULL,NULL),(13,14,2,1,'2025-09-08 12:41:46','2025-09-08 08:30:01','stored_images\\visitorPhoto_1757315506091_visitor.jpg',NULL,NULL,NULL),(14,15,2,4,'2025-09-08 13:59:38','2025-09-08 11:50:44','stored_images\\visitorPhoto_1757320178676_visitor.jpg',NULL,NULL,NULL),(15,16,3,3,'2025-09-08 17:20:26','2025-09-08 11:50:48','stored_images\\visitorPhoto_1757332226636_visitor.jpg',NULL,NULL,NULL),(16,17,20,4,'2025-09-08 19:58:57','2025-09-08 14:35:30','stored_images\\visitorPhoto_1757341737632_visitor.jpg',NULL,NULL,NULL),(17,18,2,2,'2025-09-08 20:00:31','2025-09-08 14:48:28','stored_images\\visitorPhoto_1757341831623_visitor.jpg',NULL,NULL,NULL),(18,19,20,5,'2025-09-08 21:16:22','2025-09-08 16:52:03','stored_images\\visitorPhoto_1757346382953_visitor.jpg',NULL,NULL,NULL),(19,20,19,3,'2025-09-08 21:26:59','2025-09-08 17:23:36','stored_images\\visitorPhoto_1757347019048_visitor.jpg',NULL,NULL,NULL),(20,21,2,3,'2025-09-08 22:50:08','2025-09-08 23:05:48','stored_images\\visitorPhoto_1757352008239_visitor.jpg',NULL,NULL,NULL),(21,22,3,5,'2025-09-08 23:15:02','2025-09-08 17:47:57','stored_images\\visitorPhoto_1757353502649_visitor.jpg',NULL,NULL,NULL),(22,23,19,1,'2025-09-08 23:17:42','2025-09-08 17:54:18','stored_images\\visitorPhoto_1757353662967_visitor.jpg',NULL,NULL,NULL),(23,24,20,3,'2025-09-08 23:24:05','2025-09-08 18:01:15','stored_images\\visitorPhoto_1757354045459_visitor.jpg',NULL,NULL,NULL),(24,25,19,4,'2025-09-09 22:58:58','2025-09-09 19:12:08','stored_images\\visitorPhoto_1757438938560_visitor.jpg',NULL,NULL,NULL),(25,26,22,5,'2025-09-09 23:00:52','2025-09-09 18:17:33','stored_images\\visitorPhoto_1757439052929_visitor.jpg',NULL,NULL,NULL),(26,27,20,4,'2025-09-09 23:03:35','2025-09-09 17:45:44','stored_images\\visitorPhoto_1757439215137_visitor.jpg',NULL,NULL,NULL),(27,28,21,4,'2025-09-09 23:05:17','2025-09-09 19:28:47','stored_images\\visitorPhoto_1757439317486_visitor.jpg',NULL,NULL,NULL),(28,29,20,3,'2025-09-09 23:07:10','2025-09-09 17:45:27','stored_images\\visitorPhoto_1757439430775_visitor.jpg',NULL,NULL,NULL),(29,30,21,3,'2025-09-09 23:09:57','2025-09-09 19:30:00','stored_images\\visitorPhoto_1757439597324_visitor.jpg',NULL,NULL,NULL),(30,31,21,4,'2025-09-10 01:21:27','2025-09-10 01:37:42','stored_images\\visitorPhoto_1757447487487_visitor.jpg',NULL,NULL,NULL),(31,32,19,4,'2025-09-10 01:35:20','2025-09-10 01:38:03','stored_images\\visitorPhoto_1757448320478_visitor.jpg',NULL,NULL,NULL),(32,33,20,3,'2025-09-10 01:36:39','2025-09-10 02:49:29','stored_images\\visitorPhoto_1757448399841_visitor.jpg',NULL,NULL,NULL),(33,34,3,4,'2025-09-10 01:40:15','2025-09-10 14:35:14','stored_images\\visitorPhoto_1757448615714_visitor.jpg',NULL,NULL,NULL),(34,35,3,5,'2025-09-10 01:42:05','2025-09-10 14:35:37','stored_images\\visitorPhoto_1757448725261_visitor.jpg',NULL,NULL,NULL),(35,36,21,5,'2025-09-10 01:45:01','2025-09-10 04:15:17','stored_images\\visitorPhoto_1757448901650_visitor.jpg',NULL,NULL,NULL),(36,34,20,NULL,'2025-09-10 15:26:26','2025-09-10 15:27:40','stored_images/visitorPhoto_1757448615714_visitor.jpg',1,NULL,NULL),(37,34,20,NULL,'2025-09-10 15:26:52','2025-09-10 15:28:15','stored_images/visitorPhoto_1757448615714_visitor.jpg',1,NULL,NULL),(38,36,3,NULL,'2025-09-10 15:30:38','2025-09-10 15:30:54','stored_images/visitorPhoto_1757448901650_visitor.jpg',1,NULL,NULL),(39,31,21,NULL,'2025-09-10 15:36:19','2025-09-10 15:36:27','stored_images/visitorPhoto_1757447487487_visitor.jpg',1,NULL,NULL),(40,28,NULL,NULL,'2025-09-10 15:43:11','2025-09-10 15:46:44','stored_images/visitorPhoto_1757439317486_visitor.jpg',1,NULL,NULL),(41,29,NULL,NULL,'2025-09-10 15:57:46','2025-09-10 15:58:08','stored_images/visitorPhoto_1757439430775_visitor.jpg',1,NULL,NULL),(42,36,NULL,NULL,'2025-09-10 15:59:21','2025-09-10 15:59:31','stored_images/visitorPhoto_1757448901650_visitor.jpg',1,NULL,NULL),(43,30,NULL,NULL,'2025-09-10 16:21:53','2025-09-10 16:23:44','stored_images/visitorPhoto_1757439597324_visitor.jpg',1,NULL,NULL),(44,29,NULL,NULL,'2025-09-10 16:53:36','2025-09-10 16:53:42','stored_images/visitorPhoto_1757439430775_visitor.jpg',1,NULL,NULL),(45,35,NULL,NULL,'2025-09-10 16:53:58','2025-09-10 16:58:26','stored_images/visitorPhoto_1757448725261_visitor.jpg',1,NULL,NULL),(46,37,2,4,'2025-09-10 17:01:08','2025-09-10 17:06:06','stored_images\\visitorPhoto_1757503868104_visitor.jpg',NULL,NULL,NULL),(47,35,NULL,NULL,'2025-09-10 17:04:17','2025-09-10 18:49:19','stored_images/visitorPhoto_1757448725261_visitor.jpg',1,NULL,NULL),(48,35,NULL,NULL,'2025-09-10 18:48:56','2025-09-10 18:49:17','stored_images/visitorPhoto_1757448725261_visitor.jpg',1,NULL,NULL),(49,35,NULL,NULL,'2025-09-10 18:49:12','2025-09-10 18:49:18','stored_images/visitorPhoto_1757448725261_visitor.jpg',1,NULL,NULL),(50,37,NULL,NULL,'2025-09-10 18:49:25','2025-09-10 18:49:45','stored_images/visitorPhoto_1757503868104_visitor.jpg',1,NULL,NULL),(51,37,NULL,NULL,'2025-09-10 19:11:59','2025-09-10 22:57:11','stored_images/visitorPhoto_1757503868104_visitor.jpg',1,NULL,NULL),(52,38,19,3,'2025-09-10 19:28:48','2025-09-10 22:57:12','stored_images\\visitorPhoto_1757512728904_visitor.jpg',NULL,NULL,NULL),(53,30,20,4,'2025-09-10 19:39:58','2025-09-10 22:56:55','stored_images/visitorPhoto_1757439597324_visitor.jpg',1,NULL,NULL),(54,19,2,2,'2025-09-10 19:49:50','2025-09-10 19:50:02','stored_images/visitorPhoto_1757346382953_visitor.jpg',1,NULL,NULL),(55,34,19,3,'2025-09-10 19:56:15','2025-09-10 19:56:39','stored_images/visitorPhoto_1757448615714_visitor.jpg',1,NULL,NULL),(56,19,20,3,'2025-09-10 19:57:36','2025-09-10 22:51:13','stored_images/visitorPhoto_1757346382953_visitor.jpg',1,NULL,NULL),(57,30,19,4,'2025-09-11 12:17:00','2025-09-11 14:04:25','stored_images/visitorPhoto_1757439597324_visitor.jpg',1,NULL,NULL),(58,39,20,3,'2025-09-11 12:36:52','2025-09-11 14:08:04','stored_images\\visitorPhoto_1757574412005_visitor.jpg',NULL,NULL,NULL),(59,40,1,3,'2025-09-11 13:11:08','2025-09-11 14:08:35','stored_images\\visitorPhoto_1757576468851_visitor.jpg',NULL,NULL,NULL),(60,30,20,4,'2025-09-11 18:45:06','2025-09-12 12:08:57','stored_images/visitorPhoto_1757439597324_visitor.jpg',1,NULL,NULL),(61,41,20,5,'2025-09-11 19:06:49','2025-09-12 12:08:56','stored_images\\visitorPhoto_1757597809808_visitor.jpg',NULL,NULL,NULL),(62,7,19,3,'2025-09-11 19:31:28','2025-09-11 19:31:41','stored_images/visitorPhoto_1757136464002_visitor.jpg',1,NULL,NULL),(63,42,2,5,'2025-09-12 14:43:43','2025-09-16 16:36:01','stored_images\\visitorPhoto_1757668423167_visitor.jpg',NULL,NULL,NULL),(64,43,19,4,'2025-09-12 14:50:25','2025-09-16 16:36:02','stored_images\\visitorPhoto_1757668825588_visitor.jpg',NULL,NULL,NULL),(65,44,3,1,'2025-09-18 11:23:45','2025-09-26 15:54:37','stored_images\\visitorPhoto_1758174825009_visitor.jpg',NULL,NULL,NULL),(66,45,19,4,'2025-09-18 12:39:44','2025-09-18 12:47:48','stored_images\\visitorPhoto_1758179384623_visitor.jpg',NULL,NULL,NULL),(67,45,19,3,'2025-09-18 12:56:09','2025-09-26 15:54:39','stored_images/visitorPhoto_1758179384623_visitor.jpg',1,NULL,NULL),(68,46,19,3,'2025-09-29 00:59:11','2025-09-29 14:09:11','stored_images\\visitorPhoto_1759087751631_visitor.jpg',NULL,NULL,NULL),(69,47,21,4,'2025-09-29 11:39:30','2025-10-01 01:25:36','stored_images\\visitorPhoto_1759126170024_visitor.jpg',NULL,NULL,NULL),(70,47,21,4,'2025-09-29 11:39:40','2025-10-03 22:00:34','stored_images\\visitorPhoto_1759126180533_visitor.jpg',NULL,NULL,NULL),(71,48,2,3,'2025-09-29 12:06:42','2025-10-01 01:25:35','stored_images\\visitorPhoto_1759127802806_visitor.jpg',NULL,NULL,NULL),(72,48,2,3,'2025-09-29 12:08:00','2025-10-03 14:09:59','stored_images\\visitorPhoto_1759127880193_visitor.jpg',NULL,NULL,NULL),(73,49,3,3,'2025-09-29 12:23:23','2025-10-01 01:25:33','stored_images\\visitorPhoto_1759128803894_visitor.jpg',NULL,NULL,NULL),(74,50,20,4,'2025-09-29 12:37:58','2025-09-30 17:08:45','stored_images\\visitorPhoto_1759129678553_visitor.jpg',NULL,NULL,NULL),(77,53,22,4,'2025-09-29 14:22:13','2025-09-30 13:37:44','stored_images\\visitorPhoto_1759135933913_visitor.jpg',NULL,NULL,NULL),(79,55,1,1,'2025-10-04 16:23:22','2025-10-04 20:24:33','stored_images\\visitorPhoto_1759575202727_scaled_9683454a-e498-4b33-9045-a021cf95ec892026320473793423995.jpg',NULL,NULL,NULL),(80,56,1,1,'2025-10-04 16:26:03','2025-10-06 12:47:05','stored_images\\visitorPhoto_1759575363568_scaled_f31a8092-3d12-4ab3-84be-5c86c86d439f210973013553478974.jpg',NULL,NULL,NULL),(81,57,2,2,'2025-10-04 18:03:37','2025-10-07 15:46:16','stored_images\\visitorPhoto_1759581217635_scaled_6165e3c1-5812-47cb-a44d-bcd0db34dd367379355412899393697.jpg',NULL,NULL,NULL),(82,58,19,3,'2025-10-04 20:30:35',NULL,'stored_images\\visitorPhoto_1759590035816_scaled_a9108165-faed-4648-8394-6c32b7ce90c1882521626204010506.jpg',NULL,NULL,NULL),(83,55,2,2,'2025-10-05 01:43:57',NULL,'stored_images/visitorPhoto_1759575202727_scaled_9683454a-e498-4b33-9045-a021cf95ec892026320473793423995.jpg',1,NULL,NULL),(84,43,2,2,'2025-10-06 11:45:46',NULL,'stored_images/visitorPhoto_1757668825588_visitor.jpg',1,NULL,NULL),(85,59,2,3,'2025-10-07 12:53:40',NULL,'stored_images\\visitorPhoto_1759821820489_scaled_b1c32db1-e928-4919-80d0-e810251e589d6327818683137432901.jpg',NULL,NULL,'1759821819377'),(86,59,2,3,'2025-10-07 12:54:25',NULL,'stored_images\\visitorPhoto_1759821865263_scaled_b1c32db1-e928-4919-80d0-e810251e589d6327818683137432901.jpg',NULL,NULL,'1759821864185'),(87,60,20,3,'2025-10-07 13:00:37',NULL,'stored_images\\visitorPhoto_1759822237501_scaled_90c92aab-0ae3-48fb-8908-f049e43c9a6f4336469894680392225.jpg',NULL,NULL,'1759822236229'),(88,61,19,5,'2025-10-07 13:29:11',NULL,'stored_images\\visitorPhoto_1759823951326_scaled_b2a369b2-8217-45d4-a54d-0980f82e51a88810468234908533838.jpg',NULL,NULL,'1759823952987'),(89,62,21,3,'2025-10-07 13:37:40',NULL,'stored_images\\visitorPhoto_1759824460903_scaled_01334625-1e9f-44ca-9f54-11d11b115fec7222349450568624142.jpg',NULL,NULL,'1759824462568'),(90,63,20,4,'2025-10-07 13:41:36',NULL,'stored_images\\visitorPhoto_1759824696182_scaled_73e4bac4-8377-43ab-8063-de36dd74941d52840485530991261.jpg',NULL,NULL,'1759824697847'),(91,57,2,3,'2025-10-08 00:48:08','2025-10-08 02:04:01','stored_images/visitorPhoto_1759581217635_scaled_6165e3c1-5812-47cb-a44d-bcd0db34dd367379355412899393697.jpg',1,NULL,NULL),(92,40,19,3,'2025-10-09 09:31:59',NULL,'stored_images\\visitorPhoto_1759982519214_scaled_d56c1e3a-d3a5-4072-88e3-162eafddcf406028099771102197159.jpg',NULL,NULL,'1759982518854'),(93,46,2,5,'2025-10-09 10:15:47','2025-10-09 10:15:54','stored_images/visitorPhoto_1759087751631_visitor.jpg',1,NULL,NULL),(94,64,2,3,'2025-10-09 12:08:14',NULL,'stored_images\\visitorPhoto_1759991894655_scaled_72b93fe8-4434-439e-88f3-bdf4e486f11b2692603745542998742.jpg',NULL,NULL,'1759991893567');
/*!40000 ALTER TABLE `transactionalvisitor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_name` varchar(255) NOT NULL,
  `user_email` varchar(255) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `password` varchar(255) NOT NULL,
  `designation` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_email_UNIQUE` (`user_email`),
  UNIQUE KEY `phone_UNIQUE` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'aniket ayare','aniayre10@gmail.com','9769624087','$2b$10$WCpPxSm8Cip6q8RNX/E5wOhOjvuFOQjh9EvccDw18xBVF58vUHIzq','admin '),(2,'Rohit Sharma','rohit45@gmail.com','9867801478','$2b$10$LN2O08LNyWTRdQ.H9/pB6OyiQYPJPOY8jf4AYQB9oJ/4Rv7.wV4mq','manager'),(3,'Manish more','manish10@gmail.com','9898989898','$2b$10$Vmier8rin6pv.KcDoBkkAOSWbImvVrkGwUyRPFSIsmK6neu5Ea8GG','manager'),(4,'Rahul Shinde','rahul99@gmail.com','9876549876','$2b$10$GLO6e831QlD3yGAxwSZatu8ABW5mYkIIYusMYNr7j5bPfVW/XxGQq','HR'),(5,'Riya Roa','riyaroa33@gmail.com','9876549875','$2b$10$jhwN1H0VUB/eYLDP7PsIB.XqWshE391dHT4G8Kx3CY.vUHFAFiDUa','HR');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicles`
--

DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `vehicle_number` varchar(50) NOT NULL,
  `driver_name` varchar(100) NOT NULL,
  `driver_phone` varchar(20) NOT NULL,
  `driving_licence_number` varchar(50) NOT NULL,
  `vehicle_photo` varchar(255) NOT NULL,
  `insurance_photo` varchar(255) DEFAULT NULL,
  `rc_book_photo` varchar(255) DEFAULT NULL,
  `driving_licence_photo` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `out_time` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicles`
--

LOCK TABLES `vehicles` WRITE;
/*!40000 ALTER TABLE `vehicles` DISABLE KEYS */;
INSERT INTO `vehicles` VALUES (1,'MH04BG3265','Ravi shaha','9869865874','DL20215148H98','C:\\Users\\Ayare\\Desktop\\Visitor_management\\backend\\uploads\\1760180367887-980988894.jpg','C:\\Users\\Ayare\\Desktop\\Visitor_management\\backend\\uploads\\1760180367954-75891297.jpg','C:\\Users\\Ayare\\Desktop\\Visitor_management\\backend\\uploads\\1760180368048-628007088.jpg','C:\\Users\\Ayare\\Desktop\\Visitor_management\\backend\\uploads\\1760180368171-215719762.jpg','2025-10-11 10:59:28','2025-10-14 05:23:04');
/*!40000 ALTER TABLE `vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `visitor_guests`
--

DROP TABLE IF EXISTS `visitor_guests`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `visitor_guests` (
  `id` int NOT NULL AUTO_INCREMENT,
  `transactionid` int NOT NULL,
  `no_of_guests` int NOT NULL,
  `guest_name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `visitor_guests`
--

LOCK TABLES `visitor_guests` WRITE;
/*!40000 ALTER TABLE `visitor_guests` DISABLE KEYS */;
INSERT INTO `visitor_guests` VALUES (1,81,3,'asgfswghs'),(2,81,3,'gerheb'),(3,81,3,'qtw4hy'),(4,82,3,'affvewf rgrg'),(5,82,3,'dagrshsrb'),(6,82,3,'sdgrdh'),(7,85,1,'jeetendra'),(8,86,1,'jchakuech'),(9,87,1,'jhyfguggyi7 g jtfgy 6u'),(10,88,1,'mahesh'),(11,89,2,'laiejfjji  nfune'),(12,89,2,'djlf  o oqu hoq'),(13,92,1,'andy');
/*!40000 ALTER TABLE `visitor_guests` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `visitor_helmet_assignments`
--

DROP TABLE IF EXISTS `visitor_helmet_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `visitor_helmet_assignments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `transactionId` int NOT NULL,
  `helmet_id` varchar(50) NOT NULL,
  `assigned_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `collected_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `transactionId` (`transactionId`),
  KEY `helmet_id` (`helmet_id`),
  CONSTRAINT `visitor_helmet_assignments_ibfk_1` FOREIGN KEY (`transactionId`) REFERENCES `transactionalvisitor` (`id`),
  CONSTRAINT `visitor_helmet_assignments_ibfk_2` FOREIGN KEY (`helmet_id`) REFERENCES `helmets` (`helmet_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `visitor_helmet_assignments`
--

LOCK TABLES `visitor_helmet_assignments` WRITE;
/*!40000 ALTER TABLE `visitor_helmet_assignments` DISABLE KEYS */;
/*!40000 ALTER TABLE `visitor_helmet_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `visitor_vehicles`
--

DROP TABLE IF EXISTS `visitor_vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `visitor_vehicles` (
  `id` int NOT NULL AUTO_INCREMENT,
  `transactionid` int NOT NULL,
  `vehicle_number` varchar(50) DEFAULT NULL,
  `driver_name` varchar(100) DEFAULT NULL,
  `vehicle_photo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `transactionid` (`transactionid`),
  CONSTRAINT `visitor_vehicles_ibfk_1` FOREIGN KEY (`transactionid`) REFERENCES `transactionalvisitor` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `visitor_vehicles`
--

LOCK TABLES `visitor_vehicles` WRITE;
/*!40000 ALTER TABLE `visitor_vehicles` DISABLE KEYS */;
INSERT INTO `visitor_vehicles` VALUES (1,94,'MH04BG5567','sfstr  yfdtfy','uploads\\others\\vehiclePhoto_1759991894582_1184cd45-69ca-4e0e-b96d-46410886ae879002857105323402608.jpg','2025-10-09 06:38:14');
/*!40000 ALTER TABLE `visitor_vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vwgetvisitorcards`
--

DROP TABLE IF EXISTS `vwgetvisitorcards`;
/*!50001 DROP VIEW IF EXISTS `vwgetvisitorcards`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vwgetvisitorcards` AS SELECT 
 1 AS `TransactionID`,
 1 AS `name`,
 1 AS `email`,
 1 AS `phone`,
 1 AS `gender`,
 1 AS `person_to_meet`,
 1 AS `purpose`,
 1 AS `InTime`,
 1 AS `OutTime`,
 1 AS `visitorphoto`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vwgetvisitorcards`
--

/*!50001 DROP VIEW IF EXISTS `vwgetvisitorcards`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vwgetvisitorcards` AS select `tv`.`id` AS `TransactionID`,`mv`.`name` AS `name`,`mv`.`Email` AS `email`,`mv`.`Phone` AS `phone`,`mv`.`gender` AS `gender`,`me`.`Name` AS `person_to_meet`,`mp`.`PurposeID` AS `purpose`,`tv`.`InTime` AS `InTime`,`tv`.`OutTime` AS `OutTime`,`tv`.`visitorphoto` AS `visitorphoto` from ((((((`transactionalvisitor` `tv` join `masvisitor` `mv` on((`tv`.`visitorid` = `mv`.`id`))) left join `govid` `g` on((`mv`.`govid` = `g`.`id`))) left join `masemp` `me` on((`tv`.`empid` = `me`.`id`))) left join `maspurpose` `mp` on((`tv`.`purposeid` = `mp`.`Id`))) left join `users` `u1` on((`tv`.`InByID` = `u1`.`id`))) left join `users` `u2` on((`tv`.`OutByID` = `u2`.`id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-10-16 18:46:52

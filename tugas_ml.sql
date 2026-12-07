-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Aug 10, 2026 at 12:03 PM
-- Server version: 8.4.3
-- PHP Version: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `tugas_ml`
--

-- --------------------------------------------------------

--
-- Table structure for table `absensi`
--

CREATE TABLE `absensi` (
  `id` bigint UNSIGNED NOT NULL,
  `pertemuan_id` bigint UNSIGNED NOT NULL,
  `mahasiswa_id` bigint UNSIGNED NOT NULL,
  `status` enum('hadir','tidak_hadir') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `absensi`
--

INSERT INTO `absensi` (`id`, `pertemuan_id`, `mahasiswa_id`, `status`, `created_at`, `updated_at`) VALUES
(21, 23, 22, 'hadir', '2026-07-02 18:15:39', '2026-07-02 18:15:39'),
(23, 25, 22, 'hadir', '2026-07-10 03:05:09', '2026-07-10 03:05:09'),
(24, 26, 22, 'hadir', '2026-07-14 14:40:30', '2026-07-14 14:40:30'),
(25, 27, 22, 'hadir', '2026-07-14 14:51:31', '2026-07-14 14:51:31'),
(26, 28, 22, 'hadir', '2026-07-14 14:51:36', '2026-07-14 14:51:36'),
(27, 29, 22, 'hadir', '2026-07-14 14:53:35', '2026-07-14 14:53:35');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('laravel-cache-adindaseptiana@gmail.compassword|127.0.0.1', 'i:1;', 1781802411),
('laravel-cache-adindaseptiana@gmail.compassword|127.0.0.1:timer', 'i:1781802411;', 1781802411),
('laravel-cache-admin.campus@test|127.0.0.1', 'i:1;', 1783614440),
('laravel-cache-admin.campus@test|127.0.0.1:timer', 'i:1783614440;', 1783614440),
('laravel-cache-admin@admin.com|127.0.0.1', 'i:1;', 1783613483),
('laravel-cache-admin@admin.com|127.0.0.1:timer', 'i:1783613483;', 1783613483),
('laravel-cache-admin@cust|127.0.0.1', 'i:1;', 1781159918),
('laravel-cache-admin@cust|127.0.0.1:timer', 'i:1781159918;', 1781159918),
('laravel-cache-admin@example.com|127.0.0.1', 'i:1;', 1783623644),
('laravel-cache-admin@example.com|127.0.0.1:timer', 'i:1783623644;', 1783623644),
('laravel-cache-admin@gmail.com|127.0.0.1', 'i:2;', 1783613536),
('laravel-cache-admin@gmail.com|127.0.0.1:timer', 'i:1783613536;', 1783613536),
('laravel-cache-admin@gunadarma.ac.id|127.0.0.1', 'i:1;', 1783613575),
('laravel-cache-admin@gunadarma.ac.id|127.0.0.1:timer', 'i:1783613575;', 1783613575),
('laravel-cache-admin@mail.com|127.0.0.1', 'i:1;', 1783613518),
('laravel-cache-admin@mail.com|127.0.0.1:timer', 'i:1783613518;', 1783613518),
('laravel-cache-admin@tugas-ml.test|127.0.0.1', 'i:1;', 1783613501),
('laravel-cache-admin@tugas-ml.test|127.0.0.1:timer', 'i:1783613501;', 1783613501),
('laravel-cache-mahasiswa1@example.com|127.0.0.1', 'i:1;', 1783623617),
('laravel-cache-mahasiswa1@example.com|127.0.0.1:timer', 'i:1783623617;', 1783623617),
('laravel-cache-maya anggraini, s.kom., ph.d.|127.0.0.1', 'i:1;', 1784040290),
('laravel-cache-maya anggraini, s.kom., ph.d.|127.0.0.1:timer', 'i:1784040290;', 1784040290),
('laravel-cache-superadmin@gmail.com|127.0.0.1', 'i:1;', 1783613555),
('laravel-cache-superadmin@gmail.com|127.0.0.1:timer', 'i:1783613555;', 1783613555);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `dosen_masters`
--

CREATE TABLE `dosen_masters` (
  `id` bigint UNSIGNED NOT NULL,
  `nidn` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Belum Registrasi',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `dosen_masters`
--

INSERT INTO `dosen_masters` (`id`, `nidn`, `nama`, `email`, `status`, `created_at`, `updated_at`) VALUES
(1, '0410118501', 'Dr. Hendra Saputra, S.Kom., M.T.', 'hendra.saputra@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-06-26 03:56:40'),
(2, '0412128602', 'Rina Kusumawati, S.T., M.Kom.', 'rina.kusumawati@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:19'),
(3, '0415038703', 'Prof. Dr. Budi Hartono, M.Sc.', 'budi.hartono@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:19'),
(4, '0418048804', 'Anita Wulandari, S.Kom., M.IT.', 'anita.wulandari@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:19'),
(5, '0420058905', 'Dr. Fajar Nugroho, S.T., M.Eng.', 'fajar.nugroho@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:20'),
(6, '0422069006', 'Diana Lestari, S.Si., M.Kom.', 'diana.lestari@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:20'),
(7, '0425079107', 'Reza Fahlevi, S.T., M.Cs.', 'reza.fahlevi@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:20'),
(8, '0428089208', 'Siti Nurhaliza, S.Kom., M.T.', 'siti.nurhaliza@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:20'),
(9, '0430099309', 'Dedi Syahputra, S.T., M.Kom.', 'dedi.syahputra@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:21'),
(10, '0401109410', 'Maya Anggraini, S.Kom., Ph.D.', 'maya.anggraini@kampus.ac.id', 'Sudah Registrasi', '2026-06-22 17:12:14', '2026-07-10 03:00:21');

-- --------------------------------------------------------

--
-- Table structure for table `enrollments`
--

CREATE TABLE `enrollments` (
  `id` bigint UNSIGNED NOT NULL,
  `matakuliah_id` bigint UNSIGNED NOT NULL,
  `mahasiswa_id` bigint UNSIGNED NOT NULL,
  `status` enum('pending','approved','rejected') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `enrollments`
--

INSERT INTO `enrollments` (`id`, `matakuliah_id`, `mahasiswa_id`, `status`, `created_at`, `updated_at`) VALUES
(28, 17, 22, 'approved', '2026-07-02 18:14:54', '2026-07-02 18:15:19'),
(29, 26, 22, 'approved', '2026-07-14 14:36:35', '2026-07-14 14:46:58'),
(30, 21, 22, 'approved', '2026-07-14 14:42:30', '2026-07-14 14:44:20');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jawaban`
--

CREATE TABLE `jawaban` (
  `id` bigint UNSIGNED NOT NULL,
  `tugas_id` bigint UNSIGNED NOT NULL,
  `mahasiswa_id` bigint UNSIGNED NOT NULL,
  `file_jawaban` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `jawaban_teks` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `similarity_percentage` decimal(5,2) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `jawaban`
--

INSERT INTO `jawaban` (`id`, `tugas_id`, `mahasiswa_id`, `file_jawaban`, `jawaban_teks`, `similarity_percentage`, `created_at`, `updated_at`) VALUES
(13, 20, 22, NULL, 'sebuah perusahaan ingin membangun sistem manajemen proyek untuk mengelola proyek proyek yang dikerjakan oleh insinyur data. sistem ini harus mencangkup informasi tentang : insinyur, proyek, tugas dalam proyek, dan keterlibatan insinyur dalam proyek', 16.61, '2026-07-03 04:13:24', '2026-07-03 04:13:24'),
(14, 21, 22, NULL, 'pada bagian awal kode menginisialisai aplikasi flask dan mengaktifkan fitur cors agar server mengizinkan akses pertukaran data dari domain atau aplikasi lain. selain itu sistem menetapkan folder videoa sebagai acuan utama lokasi penyimpanan seluruh file media', 19.95, '2026-07-03 04:27:00', '2026-07-03 04:27:00'),
(17, 26, 22, NULL, '1.Pengantar Desain Basis data desain basis data adalah proses menciptakan skema logis dan fisik dari basis data untuk memenuhi kebutuhann informasi pengguna secara efisien. desain yang buruk dapat menyebabkan redudansi data, anomali pembaruan(update anomlies), dan inkosistensi yang merusak integritas sistem secara keseluruhan\r\n\r\n2. kardinalitas relasi kardinalitas relasi menentukan jumlah malsimum instans entitas yang dapat berelasi dengan instans lain. pemetaan kardinalitas meliputi : one-to-one (1;1), one to many(1;N), dan many to many(N:M). relasi many to many wajib di transformasikan menjadi entitas asosiatif(tabel perantara) pada tahap desain logis', 95.93, '2026-07-10 09:56:48', '2026-07-10 09:56:48'),
(18, 29, 22, NULL, '1. Pengantar Desain Basis data desain basis data adalah proses menciptakan skema logis dan fisik dari basis data untuk memenuhi kebutuhan informasi pengguna secara efisien. desain yang buruk dapat menyebabkan redudansi data, anomalu pembaruan (update anomalies), dan inkosistensi yang merusak integritas sistem secara keseluruhan\r\n2. kardinalitas relasi kardinalitas menentukan jumlag maksimum instans entitas yang dapat berelasi dengan instans entitas lain. pemetaan kardinalitas meliputi: one to one(1:1), one to many (1:N), dan many to many(N:M). relasi many to many wajib ditransformasikan menjadi entitas asosiatif(tabel perantara) pada tahap desain logis.', 97.67, '2026-07-14 15:34:59', '2026-07-14 15:34:59');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` tinyint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `kelas_masters`
--

CREATE TABLE `kelas_masters` (
  `id` bigint UNSIGNED NOT NULL,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `kelas_masters`
--

INSERT INTO `kelas_masters` (`id`, `nama`, `created_at`, `updated_at`) VALUES
(1, '1IA01', '2026-07-01 15:13:22', '2026-07-01 15:13:22'),
(2, '1IA02', '2026-07-01 15:13:22', '2026-07-01 15:13:22'),
(3, '1IA03', '2026-07-01 15:13:22', '2026-07-01 15:13:22'),
(4, '1IA04', '2026-07-01 15:13:22', '2026-07-01 15:13:22'),
(5, '1IA05', '2026-07-01 15:21:41', '2026-07-01 15:21:41'),
(6, '1IA06', '2026-07-01 15:21:41', '2026-07-01 15:21:41'),
(7, '1IA07', '2026-07-01 15:21:41', '2026-07-01 15:21:41'),
(8, '1IA08', '2026-07-01 15:21:41', '2026-07-01 15:21:41'),
(9, '1IA09', '2026-07-01 15:21:41', '2026-07-01 15:21:41'),
(10, '1IA10', '2026-07-01 15:21:41', '2026-07-01 15:21:41');

-- --------------------------------------------------------

--
-- Table structure for table `matakuliah`
--

CREATE TABLE `matakuliah` (
  `id` bigint UNSIGNED NOT NULL,
  `nama_matkul` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `kelas` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tahun_ajaran` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `semester` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dosen_id` bigint UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `matakuliah`
--

INSERT INTO `matakuliah` (`id`, `nama_matkul`, `kelas`, `tahun_ajaran`, `semester`, `dosen_id`, `created_at`, `updated_at`) VALUES
(17, 'Algoritma Pemograman', '1-IA-01', '2025/2026', 'ATA', 24, '2026-06-26 04:20:13', '2026-06-26 04:20:13'),
(21, 'Jaringan Komputer', '1IA01', '2025/2026', 'ATA', 46, '2026-07-10 03:09:29', '2026-07-10 03:09:29'),
(22, 'Kecerdasan Buatan', '1IA01', '2025/2026', 'ATA', 41, '2026-07-10 03:10:02', '2026-07-10 03:10:02'),
(23, 'Machine Learning', '1IA01', '2025/2026', 'ATA', 42, '2026-07-10 03:10:31', '2026-07-10 03:10:31'),
(24, 'Pemrograman Berorientasi Objek', '1IA01', '2025/2026', 'ATA', 43, '2026-07-10 03:11:08', '2026-07-10 03:11:08'),
(25, 'Rekayasa Perangkat Lunak', '1IA01', '2025/2026', 'ATA', 44, '2026-07-10 03:11:38', '2026-07-10 03:11:38'),
(26, 'Sistem Basis Data', '1IA01', '2025/2026', 'ATA', 38, '2026-07-10 03:12:38', '2026-07-10 03:12:38');

-- --------------------------------------------------------

--
-- Table structure for table `matakuliah_masters`
--

CREATE TABLE `matakuliah_masters` (
  `id` bigint UNSIGNED NOT NULL,
  `kode_matkul` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nama_matkul` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `matakuliah_masters`
--

INSERT INTO `matakuliah_masters` (`id`, `kode_matkul`, `nama_matkul`, `created_at`, `updated_at`) VALUES
(1, 'AP101', 'Algoritma Pemograman', '2026-07-01 15:13:22', '2026-07-07 10:46:10'),
(2, 'ML401', 'Machine Learning', '2026-07-01 15:13:22', '2026-07-07 10:46:10'),
(3, 'ST201', 'Statistika', '2026-07-01 15:13:22', '2026-07-07 10:46:10'),
(4, 'SD202', 'Struktur Data', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(5, 'PBO203', 'Pemrograman Berorientasi Objek', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(6, 'SBD204', 'Sistem Basis Data', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(7, 'SO301', 'Sistem Operasi', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(8, 'KB302', 'Kecerdasan Buatan', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(9, 'JK303', 'Jaringan Komputer', '2026-07-01 15:21:41', '2026-07-07 10:46:10'),
(10, 'RPL304', 'Rekayasa Perangkat Lunak', '2026-07-01 15:21:41', '2026-07-07 10:46:10');

-- --------------------------------------------------------

--
-- Table structure for table `materi`
--

CREATE TABLE `materi` (
  `id` bigint UNSIGNED NOT NULL,
  `pertemuan_id` bigint UNSIGNED NOT NULL,
  `judul` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `file` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_visible` tinyint(1) NOT NULL DEFAULT '1',
  `extracted_text` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `materi`
--

INSERT INTO `materi` (`id`, `pertemuan_id`, `judul`, `file`, `is_visible`, `extracted_text`, `created_at`, `updated_at`) VALUES
(16, 15, 'MATERI PDF 1', 'materi/KtQ1nznwKt6yrCbf9MfnYNIr2FMnQggNTl9PP15U.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-06-26 04:22:02', '2026-07-07 10:59:43'),
(17, 16, 'MATERI PDF 1', 'materi/m0MgbZ4dKSrafFwQjwdYDkpKG6JXSumMljS5xrVr.pdf', 1, 'Membuat dan Menguji Basis Data Studi Kasus : Sebuah perusahaan ingin membangun sistem manajemen proyek untuk mengelola proyek-proyek yang dikerjakan oleh insinyur data. Sistem ini harus mencakup informasi tentang: insinyur, proyek, tugas dalam proyek, dan keterlibatan insinyur dalam proyek. Kebutuhan: Insinyur Data (Engineers): Menyimpan informasi tentang insinyur data seperti : ID, nama, email, dan tanggal bergabung. Proyek (Projects): Menyimpan informasi tentang proyek seperti :ID proyek, nama proyek, tanggal mulai, dan tanggal berakhir. Tugas (Tasks): Menyimpan informasi tentang tugas yang terkait dengan proyek seperti : ID tugas, deskripsi tugas, status, dan tanggal jatuh tempo. Keterlibatan Insinyur (Engineer_Projects): Menyimpan informasi tentang keterlibatan insinyur dalam proyek, termasuk peran mereka dalam proyek tersebut. Membuat ERD : Mapping dari ERD ke Basis Data Relasional : Setiap Binary Relationship M:N, buatlah relasi baru dimana Primary Keynya merupakan gabungan dari Primary Key kedua tipe Entity yang berelasi Engineers(EngineerID,Name,Email,JoinDate) Project(ProjectID,Name,StartDate,EndDate) Engineer_Projects(EngineerID, ProjectID,Role) Setiap Binary Relationship 1 : N, dimana tipe Entity yang bersisi N mempunyai Participation Constraint Total, maka Primary Key pada relasi yang bersisi 1 dijadikan Foreign Key pada relasi yang bersisi N Task(TaskID,Description,Status,DueDate,ProjectID*) Keterhubungan antar table : Membuat Database: CREATE DATABASE ProjectManagement; USE ProjectManagement; Membuat Tabel ‘Engineers’ : CREATE TABLE Engineers ( EngineerID INT PRIMARY KEY, Name VARCHAR(100), Email VARCHAR(100), JoinDate DATE ); Membuat Tabel ‘Projects’ : CREATE TABLE Projects ( ProjectID INT PRIMARY KEY, Name VARCHAR(100), StartDate DATE, EndDate DATE ); Membuat Tabel ‘Tasks’: CREATE TABLE Tasks ( TaskID INT PRIMARY KEY, ProjectID INT, Description VARCHAR(255), Status VARCHAR(50), DueDate DATE, FOREIGN KEY (ProjectID) REFERENCES Projects(ProjectID) ); Membuat Tabel ‘Engineer_Projects’: CREATE TABLE Engineer_Projects ( EngineerID INT, ProjectID INT, Role VARCHAR(50), PRIMARY KEY (EngineerID, ProjectID), FOREIGN KEY (EngineerID) REFERENCES Engineers(EngineerID), FOREIGN KEY (ProjectID) REFERENCES Projects(ProjectID) ); Menambahkan Data ke Tabel ‘Engineers’: INSERT INTO Engineers (EngineerID, Name, Email, JoinDate) VALUES (1, \'John Doe\', \'john.doe@example.com\', \'2020-01-15\'), (2, \'Jane Smith\', \'jane.smith@example.com\', \'2021-05-23\'); Menambahkan Data ke Tabel ‘Projects’: INSERT INTO Projects (ProjectID, Name, StartDate, EndDate) VALUES (1, \'Project Alpha\', \'2021-01-01\', \'2021-06-30\'), (2, \'Project Beta\', \'2021-07-01\', \'2021-12-31\'); Menambahkan Data ke Tabel ‘Tasks’: INSERT INTO Tasks (TaskID, ProjectID, Description, Status, DueDate) VALUES (1, 1, \'Task 1 for Project Alpha\', \'In Progress\', \'2021-03-01\'), (2, 1, \'Task 2 for Project Alpha\', \'Completed\', \'2021-04-15\'), (3, 2, \'Task 1 for Project Beta\', \'Not Started\', \'2021-09-01\'); Menambahkan Data ke Tabel ‘Engineer_Projects’: INSERT INTO Engineer_Projects (EngineerID, ProjectID, Role) VALUES (1, 1, \'Lead Engineer\'), (2, 1, \'Support Engineer\'), (1, 2, \'Project Manager\'); Menampilkan Data Menampilkan Semua Insinyur : SELECT * FROM Engineers; Menampilkan Semua Proyek : SELECT * FROM Projects; Menampilkan Semua Tugas : SELECT * FROM Tasks; Menampilkan Keterlibatan Insinyur dalam Proyek : SELECT e.Name, p.Name AS ProjectName, ep.Role FROM Engineer_Projects ep JOIN Engineers e ON ep.EngineerID = e.EngineerID JOIN Projects p ON ep.ProjectID = p.ProjectID;', '2026-06-26 04:34:04', '2026-07-07 10:59:43'),
(19, 20, 'MATERI PDF 1', 'materi/2wmXpDU9vSxch2myusdhQYCPtb3ncEHAxs9Sdlyj.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-07-01 18:09:27', '2026-07-07 10:59:43'),
(20, 21, 'MATERI PDF 1', 'materi/mZBrIqG71Ua8dxDOjDojtjCwT6aLsJfhEuymu7nR.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-07-02 16:24:47', '2026-07-07 10:59:43'),
(21, 22, 'MATERI PDF 1', 'materi/rrudZeFzhAR16qlKlU1L9kiwj9T82vHRXkUuzPKA.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-07-02 16:38:30', '2026-07-07 10:59:43');
INSERT INTO `materi` (`id`, `pertemuan_id`, `judul`, `file`, `is_visible`, `extracted_text`, `created_at`, `updated_at`) VALUES
(22, 23, 'MATERI PDF 1', 'materi/BKS59r2iCez9lU3oudSJ25Y4XAfjmF99fVXB0BsT.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-07-02 18:13:46', '2026-07-07 10:59:43'),
(23, 24, 'MATERI PDF 1', 'materi/bwVZyO9Wo3ycbkbZt6GjsGhhm5qmgt0wbR4KRNeA.pdf', 1, 'Membuat dan Menguji Basis Data MEMBUAT DATABASE Pengertian Database : Database adalahkumpulan datayang terorganisirsedemikianrupasehingga memungkinkanuntukdiakses,dikelola,dan diperbaruidenganmudah.Datadidalam databasedisimpandalambentuktabelyang terdiridaribarisdankolom. Sistem Manajemen Basis Data (DBMS) DBMS adalah perangkat lunak yang digunakan untuk mengelola dan mengontrol database. Contoh DBMS populer antara lain MySQL, PostgreSQL, Oracle, Microsoft SQL Server, dan MariaDB. Langkah-Langkah Membuat Database : 1.Merancang Database Sebelum membuat database, penting untuk merancangnya terlebih dahulu. Langkah-langkah perancangan meliputi: •Identifikasi Entitas: Entitas adalah objek atau hal yang memiliki data untuk disimpan. Contoh entitas adalah \"Mahasiswa\", \"Mata Kuliah\", dan \"Dosen\". •Identifikasi Atribut: Atribut adalah detail atau informasi tentang entitas. Contoh atribut untuk entitas \"Mahasiswa\" adalah \"NIM\", \"Nama\", dan \"Tanggal Lahir“ •Identifikasi Relasi: Relasi adalah hubungan antara entitas. Contoh relasi adalah \"Mahasiswa mengikuti Mata Kuliah\". Membuat Database dengan SQL SQL (Structured Query Language) adalah bahasa yang digunakan untuk berinteraksi dengan database. Berikut adalah langkah- langkah dasar untuk membuat database dengan SQL. ▪Membuat Database : CREATE DATABASE nama_database; ▪Memilih Database : USE nama_database; ▪Membuat Tabel : CREATE TABLE nama_tabel ( kolom1 tipe_data_kolom1 constraints, kolom2 tipe_data_kolom2 constraints, ... PRIMARY KEY (kolom1) ); Contoh : CREATE TABLE Mahasiswa ( NIM INT PRIMARY KEY, Nama VARCHAR(100), Tanggal_Lahir DATE ); ▪Menambah Data ke Tabel : INSERT INTO nama_tabel (kolom1, kolom2, ...) VALUES (nilai1, nilai2, ...); Contoh : INSERT INTO Mahasiswa (NIM, Nama, Tanggal_Lahir) VALUES (123456, \'Budi\', \'1995-01-01\'); ▪Mengupdate Data : UPDATE nama_tabel SET kolom1 = nilai_baru WHERE kondisi; Contoh : UPDATE Mahasiswa SET Nama = \'Andi\' WHERE NIM = 123456; ▪Menghapus Data : DELETE FROM nama_tabel WHERE kondisi; Contoh : DELETE FROM Mahasiswa WHERE NIM = 123456; Normalisasi Database Normalisasi adalah proses mengorganisir data dalam database untuk mengurangi redudansi dan meningkatkan integritas data. Beberapa bentuk normalisasi antara lain: •First Normal Form (1NF): Menghapus grup berulang dari tabel. •Second Normal Form (2NF): Memastikan bahwa setiap atribut non-kunci bergantung sepenuhnya pada kunci utama. •Third Normal Form (3NF): Memastikan bahwa atribut non-kunci tidak bergantung pada atribut non-kuncilainnya. Penggunaan Indeks Indeks digunakan untuk meningkatkan kecepatan pengambilan data dari tabel. Contoh pembuatan indeks: CREATE INDEX nama_indeks ON nama_tabel (kolom); Keamanan Database Keamanan database melibatkan pengaturan hak akses dan izin pengguna untuk melindungi data dari akses yang tidak sah. Contoh perintah untuk memberi izin: GRANT SELECT, INSERT ON nama_database.nama_tabel TO \'username\'@\'host\'; Backup dan Recovery Backup adalah proses membuat salinan data untuk mencegah kehilangan data. Recovery adalah proses mengembalikan data dari backup jika terjadi kegagalan sistem. Implementasi Database dalam Aplikasi Setelah database dirancang dan dibuat, langkah selanjutnya adalah mengintegrasikan database dengan aplikasi menggunakan bahasa pemrograman seperti PHP, Python, atau Java. Contoh Kasus: Membuat Database Perpustakaan Identifikasi Entitas: Buku, Anggota, Peminjaman Membuat Database : CREATE DATABASE Perpustakaan; USE Perpustakaan; Membuat Tabel : CREATE TABLE Buku ( ID_Buku INT PRIMARY KEY, Judul VARCHAR(255), Penulis VARCHAR(255), Tahun_Terbit INT ); CREATE TABLE Anggota ( ID_Anggota INT PRIMARY KEY, Nama VARCHAR(255), Alamat VARCHAR(255), Tanggal_Lahir DATE ); CREATE TABLE Peminjaman ( ID_Peminjaman INT PRIMARY KEY, ID_Buku INT, ID_Anggota INT, Tanggal_Pinjam DATE, Tanggal_Kembali DATE, FOREIGN KEY (ID_Buku) REFERENCES Buku(ID_Buku), FOREIGN KEY (ID_Anggota) REFERENCES Anggota(ID_Anggota) ); Menambah Data : INSERT INTO Buku (ID_Buku, Judul, Penulis, Tahun_Terbit) VALUES (1, \'Belajar SQL\', \'Budi\', 2020); INSERT INTO Anggota (ID_Anggota, Nama, Alamat, Tanggal_Lahir) VALUES (1, \'Andi\', \'Jl. Merdeka\', \'2000-05-15\'); INSERT INTO Peminjaman (ID_Peminjaman, ID_Buku, ID_Anggota, Tanggal_Pinjam, Tanggal_Kembali) VALUES (1, 1, 1, \'2024-01-01\', \'2024-01-15\'); Data Integrity Pengertian:Data integrity (integritas data) adalah konsep untuk memastikan keakuratan dan konsistensi data selama masa hidupnya. Ini adalah salah satu aspek penting dalam desain dan manajemen database. Jenis-jenis Data Integrity: 1.Entity Integrity (Integritas Entitas): Setiap tabel dalam database harus memiliki kunci utama (primary key) yang unik dan tidak boleh bernilai null. Hal ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi secara unik. 2.Referential Integrity (Integritas Referensial): Menjaga hubungan antar tabel melalui foreign key. Referential integrity memastikan bahwa nilai foreign key di satu tabel harus cocok dengan nilai primary key di tabel lain, atau nilai tersebut harus null. 3. Domain Integrity (Integritas Domain): Memastikan bahwa setiap kolom dalam tabel hanya berisi nilai yang valid, sesuai dengan jenis data yang telah ditentukan. Misalnya, kolom umur tidak boleh berisi nilai negatif. 4. User-defined Integrity (Integritas yang Didefinisikan Pengguna): Aturan-aturan yang ditentukan oleh pengguna untuk memenuhi kebutuhan bisnis tertentu. Misalnya, aturan yang menetapkan bahwa gaji karyawan tidak boleh melebihi batas tertentu. Foreign Key Pengertian:Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam tabel yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, DepartmentID di tabel Employees adalah foreign key yang mengacu pada DepartmentID di tabel Departments. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel Departments Primary Key Pengertian:Primary key (kunci utama) adalah kolom atau kumpulan kolom dalam tabel yang secara unik mengidentifikasi setiap baris dalam tabel tersebut. Setiap tabel hanya boleh memiliki satu primary key. Karakteristik Primary Key: 1. Unik: Setiap nilai dalam kolom primary key harus unik. Tidak boleh ada dua baris dengan nilai primary key yang sama. 2. Tidak Boleh Null: Kolom primary key tidak boleh berisi nilai null. Ini memastikan bahwa setiap baris dalam tabel dapat diidentifikasi dengan nilai primary key. 3. Immutable (Tidak Dapat Diubah): Nilai primary key biasanya tidak berubah selama masa hidup baris tersebut. Contoh CREATE TABLE Employees ( E mployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, Department VARCHAR(50) ); Dalam contoh ini, ‘EmployeeID’ adalah primary key yang secara unik mengidentifikasi setiap karyawan dalam tabel ‘Employees’. Foreign Key Pengertian: Foreign key (kunci asing) adalah kolom atau kumpulan kolom dalam table yang menciptakan hubungan antara dua tabel. Foreign key mengacu pada primary key di tabel lain, sehingga memastikan referential integrity. Karakteristik Foreign Key: 1. Hubungan Antar Tabel: Foreign key digunakan untuk membuat hubungan antar tabel. Ini memungkinkan data dalam satu tabel untuk merujuk ke data di tabel lain. 2. Referential Integrity: Foreign key memastikan bahwa nilai dalam kolom foreign key harus cocok dengan nilai primary key di tabel yang dirujuk, atau harus null. Contoh: CREATE TABLE Departments ( DepartmentID INT PRIMARY KEY, DepartmentName VARCHAR(100) ); CREATE TABLE Employees ( EmployeeID INT PRIMARY KEY, Name VARCHAR(100), Age INT, DepartmentID INT, FOREIGN KEY (DepartmentID) REFERENCES Departments(DepartmentID) ); Dalam contoh ini, ‘DepartmentID’ di tabel ‘Employees’ adalah foreign key yang mengacu pada ‘DepartmentID’ di tabel ‘Departments’. Hal ini memastikan bahwa setiap karyawan hanya dapat terdaftar di departemen yang valid yang ada dalam tabel ‘Departments’. MENGUJI DATABASE Teknik Pengujian Database : ▪Validasi Skema -Memverifikasi bahwa struktur database (tabel, indeks, kunci asing, dll.) sesuai dengan desain yang diharapkan. -Menggunakan alat seperti SQL Server Management Studio (SSMS), pgAdmin, atau MySQL Workbench. ▪Pengujian Data: -Menggunakan query SQL untuk memvalidasi data yang disimpan di dalam tabel. Contoh: SELECT * FROM nama_tabel WHERE kondisi ; ▪Pengujian Transaksi •Memastikan bahwa transaksi database mematuhi properti ACID (Atomicity, Consistency, Isolation, Durability) •Menggunakan alat seperti JMeter atau LoadRunner untuk simulasi beban transaksi. ▪Pengujian Indeks •Memverifikasi bahwa indeks bekerja dengan efektif untuk meningkatkan kinerja query •Menggunakan query analisis kinerja seperti ‘EXPLAIN’ di MySQL atau PostgreSQL. ▪PROSEDUR PENGUJIAN DATABASE a.Persiapan •Membuat scenario pengujian berdasarkan kebutuhan bisnis •Menyiapkan data uji yang relevan dan representative. b.Eksekusi Pengujian •Menjalankan tes dengan alat yang dipilih. •Mencatat hasil pengujian dan membandingkannya dengan hasil yang diharapkan c.Analisis Hasil •Menganalisis hasil pengujian untuk mengidentifikasi bug atau ketidaksesuaian •Menggunakan laporan pengujian untuk mendokumentasikan temuan. d.Perbaikan dan Pengujian Ulang •Memperbaiki masalah yang ditemukan selama pengujian. •Melakukan pengujian ulang untuk memastikan bahwa perbaikan hasil. ▪STUDI KASUS a.Validasi Skema •Verifikasi bahwa setiap table dan kolom yang diperlukan sudah dibuat. •Memastikan bahwa kunci utama dan kunci asing ditetapkan dengan baik. b.Pengujian Data •Menggunakan query untuk memastikan bahwa data pengguna, produk, dan pesanan sudah disimpan dengan benar. •Contoh : ‘SELECT * FROM orders WHERE order_date > ‘24-01-01’ ; ‘ c.Pengujian Kinerja •Menjalankan query yang kompleks dan mengukur waktu responnya. •Menggunakan Jmeter untuk mensimulasikan beban pengguna pada database. Contoh studi kasus : Misalkan anda memiliki aplikasi e-commerce dengan table-table seperti ‘users’, ‘product’,’orders’, dan ‘order items’. Pengujian database untuk aplikasi ini mungkin melibatkan langkah-langkah berikut : d.Pengujian Keamanan •Menggunakan SQLMap untuk mendetekasi potensi SQL injection vulnerabilities. •Memastikan bahwa hanya pengguna yang berwenang yang dapat mengakses data sensitive. e.Pengujian Backup & Recovery •Menjalankan proses backup dan menguji pemulihan data dari backup tersebut. •Memastikan bahwa data dapat dipulihkan tanpa kehilangan informasi.', '2026-07-03 04:10:15', '2026-07-07 10:59:43'),
(24, 23, 'MATERI PDF 2', 'materi/9cE6iq2NaumladdhSkdCzNwfWWftaMCP8HaSobKJ.pdf', 1, 'LAPORAN AKHIR Mata Praktikum : Pemograman Jaringan Kelas : 4IA23 Praktikum ke : 5 Tanggal : 22 Mei 2026 Materi : Peer To Peer NPM : 51422363 Nama : Raka Abdilah Syahbana Ketua Asisten : M Qurtubi Nama Asisten : Paraf Asisten : Jumlah Lembar : 7 LABORATORIUM INFORMATIKA UNIVERSITAS GUNADARMA 2026 LISTING LOGIKA Bagian ini berfungsi untuk memuat semua modul atau pustaka (library) bawaan Python yang dibutuhkan: socket untuk mengatur komunikasi jaringan berbasis TCP/IP, threading agar server dapat menangani banyak koneksi atau proses transfer file secara simultan tanpa membekukan program utama, dan os untuk memproses berkas atau memvalidasi direktori lokal. Di sini juga ditentukan beberapa variabel konfigurasi utama, seperti alamat IP SERVER dan nomor PORT yang dipasangkan ke dalam tuple ADDR sebagai pintu masuk jaringan. Selain itu, terdapat variabel ukuran pemisahan data (CHUNKSIZE) sebesar 4 KB untuk mengoptimalkan proses pembacaan file, serta sebuah string SEPARATOR yang bertindak sebagai pembatas khusus saat mengirimkan informasi metadata berkas.. Fungsi send_file dirancang khusus untuk menangani logika pengiriman berkas melalui koneksi jaringan yang aktif. Langkah pertama yang dilakukan adalah memeriksa eksistensi file menggunakan modul os; jika berkas tidak ada, program akan mengirimkan pesan galat (error) ke pihak penerima dan menghentikan fungsinya. Jika berkas ditemukan, fungsi akan mengambil ukuran file tersebut lalu mengirimkan pesan kemasan metadata berupa nama berkas dan ukurannya yang dipisahkan oleh simbol khusus, kemudian menunggu konfirmasi kesiapan dari penerima. Proses pengiriman dilanjutkan dengan membuka berkas dalam mode biner (read binary) dan membacanya secara bertahap seukuran konstanta blok data hingga seluruh isi berkas habis terkirim menggunakan metode sendall. Fungsi receive_file bertanggung jawab untuk memproses dan merakit kembali data biner berkas yang dikirimkan oleh komputer lawan. Di awal proses, fungsi menangkap kiriman informasi awal; jika mendapati sinyal kendala berupa string kesalahan, fungsi akan mencetaknya ke layar dan langsung membatalkan operasi. Apabila data awal valid, fungsi memisahkan string tersebut berdasarkan tanda pembatas (separator) untuk mengisolasi informasi nama berkas dasar serta ukuran totalnya dalam tipe data integer, lalu membalasnya dengan status siap penyerapan data. Sebuah berkas kosong baru kemudian dibuka dalam mode tulis biner (write binary), di mana program akan melakukan pengulangan penerimaan potongan data jaringan hingga akumulasi ukuran biner yang ditulis cocok dengan kapasitas ukuran asli dokumen. Fungsi handle_client bertindak sebagai pengatur lalu lintas atau pelayan independen bagi setiap klien baru yang terhubung ke sistem server. Fungsi ini berjalan di dalam sebuah perulangan tanpa batas (infinite loop) yang diproteksi oleh struktur penanganan galat (try-except) untuk mengantisipasi pemutusan jaringan mendadak. Program mendengarkan instruksi perintah dari klien: jika menerima kode perintah unggah berkas (\"SEND\"), server membalas dengan status persetujuan lalu mengalihkan proses ke fungsi penerimaan data. Sebaliknya, jika klien mengirimkan instruksi unduh berkas (\"RECEIVE\"), server memberikan balasan konfirmasi, mendengarkan nama berkas spesifik yang diminta, dan mengesekusi fungsi pengiriman data lokal. Jalur soket komunikasi ini dipastikan akan ditutup secara aman (conn.close) apabila klien mengirimkan data kosong atau terjadi gangguan koneksi. Fungsi start_server digunakan untuk menginisialisasi sekaligus menghidupkan komponen server agar komputer dapat menerima koneksi masuk dari jaringan luar. Di sini objek soket berbasis alamat IPv4 dan protokol TCP dikonfigurasi, diikat (bind) pada parameter alamat IP serta port yang telah didefinisikan sebelumnya, lalu diatur ke mode mendengarkan jaringan (listen). Ketika berjalan, server akan masuk ke mode tunggu tak terbatas; setiap kali ada permintaan interaksi yang lolos masuk (server.accept), sistem secara otomatis melahirkan objek saluran komunikasi baru. Data interaksi baru tersebut langsung dilemparkan ke dalam utas (thread) cabang baru yang menjalankan tugas pelayanan klien secara paralel sehingga server utama dapat seketika kembali fokus bersiap menyambut antrean koneksi berikutnya. Fungsi send_file_to_server merepresentasikan perilaku perangkat ketika bertindak sebagai klien yang ingin menaruh atau mengunggah suatu dokumen ke komputer server tujuan. Fungsi ini membangun jalur pipa soket komunikasi TCP baru secara dinamis mengarah pada alamat IP tujuan serta port target spesifik yang dimasukkan pengguna. Segera setelah jembatan komunikasi tersebut berhasil terhubung (client.connect), klien melempar string instruksi awal berupa sinyal unggah data (\"SEND\") ke server dan menanti respons konfirmasi balik. Jika pihak server membalas dengan status setuju (\"OK\"), barulah klien mengoperasikan sub-fungsi pengiriman data biner lokal (send_file) hingga tuntas, lalu mengakhiri sesi interaksi dengan mengunci kembali gerbang soket klien demi menjaga efisiensi memori jaringan Fungsi ini mengatur logika klien untuk mengunduh berkas dari server jarak jauh. Klien membuka koneksi TCP ke IP server dan mengirimkan kode instruksi \"RECEIVE\". Jika server merespons dengan \"OK\", klien akan mengirimkan nama berkas yang diminta, lalu memicu fungsi receive_file untuk menerima dan merakit data biner menjadi file utuh sebelum akhirnya menutup koneksi. Blok ini adalah titik masuk utama program (main entry point) yang menampilkan antarmuka menu berbasis teks (CLI). Menggunakan kondisional if-elif-else, sistem mengarahkan fitur berdasarkan input pengguna: opsi 1 untuk mengaktifkan server, opsi 2 untuk mengunggah file ke IP tujuan, dan opsi 3 untuk mengunduh file dari server. Jika input tidak sesuai dengan pilihan yang tersedia, program otomatis menampilkan pesan kesalahan/validasi. OUTPUT', '2026-07-03 04:15:36', '2026-07-07 10:59:43'),
(29, 25, 'MATERI PDF 5', 'materi/InNnYumXiLw61RSMDZJGGSOiWRelYdAAcPlxxg1I.pdf', 1, '1. Pengantar Desain Basis Data Desain basis data adalah proses menciptakan skema logis dan fisik dari basis data untuk memenuhi kebutuhan informasi pengguna secara efisien. Desain yang buruk dapat menyebabkan redundansi data, anomali pembaruan (update anomalies), dan inkonsistensi yang merusak integritas sistem secara keseluruhan 2. Kardinalitas Relasi Kardinalitas menentukan jumlah maksimum instans entitas yang dapat berelasi dengan instans entitas lain. Pemetaan kardinalitas meliputi: One-to- One (1:1), One-to-Many (1:N), dan Many-to-Many (N:M). Relasi Many-to-Many wajib ditransformasikan menjadi entitas asosiatif (tabel perantara) pada tahap desain logis.', '2026-07-10 09:51:01', '2026-07-10 09:51:01'),
(30, 26, 'MATERI PDF 1', 'materi/QdoLAWioG45m2ZjEmepjo7e0xNDgx42TAbSgxODW.pdf', 1, 'S<>i<>s<>t<>e<>m<> <>B<>a<>s<>i<>s<> <>D<>a<>t<>a<> <>(<>S<>B<>D<>) Modul Ringkas: Desain Basis Data Relasional & Normalisasi Materi: Entity-Relationship Diagram (ERD) & 1NF, 2NF, 3NF • Tingkat: S1 Teknik Informatika / Sistem Informasi 1. Pengantar Desain Basis Data Desain<> basis<> data<> adalah<> proses<> menciptakan<> skema<> logis<> dan<> fisik<> dari<> basis<> data<> untuk<> memenuhi kebutuhan<> informasi<> pengguna<> secara<> efisien.<> Desain<> yang<> buruk<> dapat<> menyebabkan<> redundansi<> data, anomali<> pembaruan<> (update<> anomalies),<> dan<> inkonsistensi<> yang<> merusak<> integritas<> sistem<> secara keseluruhan. Aturan Integritas Utama: Integritas Entitas: Tidak ada atribut kunci primer (PK) yang boleh bernilai null. Integritas Referensial: Setiap nilai kunci tamu (FK) harus merujuk pada nilai kunci primer yang valid di tabel relasinya. 2. Entity-Relationship Diagram (ERD) ERD<> adalah<> model<> konseptual<> yang<> digunakan<> untuk<> menggambarkan<> struktur<> data<> dan<> hubungan<> antar data. Komponen utama ERD meliputi: Entitas (Entity): Objek di dunia nyata yang dapat diidentifikasi secara unik (contoh: Mahasiswa, Mata_Kuliah). Atribut (Attribute): Karakteristik atau properti yang melekat pada entitas (contoh: NIM, Nama). Hubungan (Relationship): Asosiasi antara satu atau beberapa entitas (contoh: Mahasiswa mengambil Mata_Kuliah). Kardinalitas Relasi Kardinalitas<> menentukan<> jumlah<> maksimum<> instans<> entitas<> yang<> dapat<> berelasi<> dengan<> instans<> entitas<> lain. Pemetaan<> kardinalitas<> meliputi:<> One-to-One<> (1:1),<> One-to-Many<> (1:N),<> dan<> Many-to-Many<> (N:M).<> Relasi Many-to-Many wajib ditransformasikan menjadi entitas asosiatif (tabel perantara) pada tahap desain logis. • • • • • Materi SBD - normalisasi & ERD Halaman 1 dari 4', '2026-07-14 14:41:04', '2026-07-14 14:41:04'),
(32, 29, 'MATERI PDF 1', 'materi/k9tk6igSGe1VUbqbaIkw7jE3a9yYKOAqzrZhwfoE.pdf', 1, '1. Pengantar Desain Basis Data Desain basis data adalah proses menciptakan skema logis dan fisik dari basis data untuk memenuhi kebutuhan informasi pengguna secara efisien. Desain yang buruk dapat menyebabkan redundansi data, anomali pembaruan (update anomalies), dan inkonsistensi yang merusak integritas sistem secara keseluruhan 2. Kardinalitas Relasi Kardinalitas menentukan jumlah maksimum instans entitas yang dapat berelasi dengan instans entitas lain. Pemetaan kardinalitas meliputi: One-to- One (1:1), One-to-Many (1:N), dan Many-to-Many (N:M). Relasi Many-to-Many wajib ditransformasikan menjadi entitas asosiatif (tabel perantara) pada tahap desain logis.', '2026-07-14 15:27:21', '2026-07-14 15:27:21');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_04_18_122550_add_role_to_users_table', 1),
(5, '2026_05_13_171757_create_matakuliah_table', 1),
(6, '2026_05_13_171814_create_enrollments_table', 1),
(7, '2026_05_13_171822_create_pertemuan_table', 1),
(8, '2026_05_13_171827_create_absensi_table', 1),
(9, '2026_05_13_171833_create_materi_table', 1),
(10, '2026_05_13_171855_create_tugas_table', 1),
(11, '2026_05_13_171902_create_jawaban_table', 1),
(12, '2026_06_09_101000_add_text_similarity_columns', 2),
(13, '2026_06_09_121000_add_semantic_fields_to_tugas_table', 3),
(14, '2026_06_09_130000_add_admin_to_role_enum', 4),
(15, '2026_06_09_131000_add_kelas_npm_to_users_table', 4),
(16, '2026_06_09_131500_create_npm_datasets_table', 4),
(17, '2026_06_09_132000_add_kelas_to_matakuliah_table', 4),
(18, '2026_06_11_140000_add_periode_to_users_and_npm_datasets', 5),
(19, '2026_06_11_140100_add_is_visible_to_materi_table', 5),
(20, '2026_06_11_140200_create_kelas_masters_table', 5),
(21, '2026_06_11_140300_create_matakuliah_masters_table', 5),
(22, '2026_06_22_113031_add_fields_to_npm_datasets_table', 6),
(23, '2026_06_22_155000_create_dosen_masters_table', 7),
(24, '2026_06_23_000742_add_nidn_to_users_table', 8),
(25, '2026_06_26_111600_add_tahun_ajaran_and_semester_to_matakuliah_table', 9),
(26, '2026_07_07_173200_add_kode_matkul_to_matakuliah_masters_table', 10),
(27, '2026_07_07_180200_add_materi_id_to_tugas_table', 11);

-- --------------------------------------------------------

--
-- Table structure for table `npm_datasets`
--

CREATE TABLE `npm_datasets` (
  `id` bigint UNSIGNED NOT NULL,
  `npm` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `nama` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tanggal_lahir` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kelas` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `periode` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Belum Registrasi',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `npm_datasets`
--

INSERT INTO `npm_datasets` (`id`, `npm`, `nama`, `tanggal_lahir`, `email`, `kelas`, `periode`, `status`, `created_at`, `updated_at`) VALUES
(1, '51422001', 'Jarwi Winarno', '2000-11-20', 'gasti.mustofa@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(2, '51422002', 'Titin Mandala', '2004-12-09', 'hassanah.gasti@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(3, '51422003', 'Ulya Rajata', '2003-12-08', 'padmi56@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(4, '51422004', 'Mustofa Hardiansyah', '2002-05-18', 'utami.hani@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(5, '51422005', 'Titi Permadi', '2007-10-02', 'heru81@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(6, '51422006', 'Puti Anggraini', '2003-02-14', 'zyulianti@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(7, '51422007', 'Puti Saragih', '2005-11-01', 'mustofa.gamblang@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(8, '51422008', 'Jamil Anggriawan', '2005-01-29', 'koktaviani@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(9, '51422009', 'Hamzah Uyainah', '2000-04-15', 'iusamah@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(10, '51422010', 'Cornelia Damanik', '2001-05-22', 'bpertiwi@gmail.com', '1IA01', '2024/2025', 'Sudah Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(11, '51422011', 'Tami Mayasari', '2007-01-10', 'trahimah@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(12, '51422012', 'Rachel Firgantoro', '2001-09-22', 'agnes.palastri@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(13, '51422013', 'Banara Mahendra', '2006-08-12', 'hthamrin@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(14, '51422014', 'Novi Saptono', '2000-07-17', 'jardianto@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(15, '51422015', 'Putri Narpati', '2002-05-18', 'permadi.darman@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(16, '51422016', 'Pia Siregar', '2005-11-22', 'suartini.dacin@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(17, '51422017', 'Bakiono Habibi', '2000-01-05', 'tarihoran.puput@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(18, '51422018', 'Nasim Hariyah', '2001-03-15', 'edison89@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(19, '51422019', 'Kacung Palastri', '2002-08-16', 'ratna52@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(20, '51422020', 'Bajragin Rajata', '2000-06-17', 'wrahayu@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(21, '51422021', 'Endah Mangunsong', '2005-09-12', 'isamosir@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(22, '51422022', 'Bahuraksa Adriansyah', '2001-03-02', 'tampubolon.karya@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(23, '51422023', 'Dasa Adriansyah', '2005-09-29', 'wulandari.victoria@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(24, '51422024', 'Novi Najmudin', '2006-02-08', 'sihotang.bella@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(25, '51422025', 'Jarwi Widodo', '2000-07-10', 'hanggriawan@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(26, '51422026', 'Elma Padmasari', '2000-05-02', 'fitria43@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(27, '51422027', 'Karsa Oktaviani', '2006-10-01', 'bakianto20@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(28, '51422028', 'Oni Rajata', '2000-08-18', 'harimurti53@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(29, '51422029', 'Gaman Utami', '2001-08-17', 'jailani.ganep@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(30, '51422030', 'Titi Rajata', '2000-01-20', 'chelsea.mayasari@gmail.com', '1IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(31, '51422031', 'Yuni Megantara', '2005-08-28', 'rsamosir@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(32, '51422032', 'Maman Prasasta', '2000-08-13', 'imam.kusmawati@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(33, '51422033', 'Julia Novitasari', '2005-09-27', 'swijayanti@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(34, '51422034', 'Surya Wibisono', '2003-10-28', 'xpuspasari@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(35, '51422035', 'Yuni Rahayu', '2007-11-05', 'hamzah41@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(36, '51422036', 'Adika Prasetya', '2003-12-30', 'hariyah.maman@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(37, '51422037', 'Tantri Yulianti', '2002-05-15', 'ehardiansyah@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(38, '51422038', 'Padmi Nurdiyanti', '2000-01-14', 'osaputra@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(39, '51422039', 'Hardana Novitasari', '2003-07-29', 'enasyidah@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(40, '51422040', 'Alika Kuswandari', '2003-07-11', 'endah.setiawan@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(41, '51422041', 'Jais Purwanti', '2000-01-22', 'bprasasta@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(42, '51422042', 'Jessica Usada', '2005-10-22', 'mandasari.halim@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(43, '51422043', 'Jati Uyainah', '2006-07-31', 'eka97@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(44, '51422044', 'Estiono Putra', '2007-01-04', 'jane.padmasari@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(45, '51422045', 'Sabri Setiawan', '2006-01-13', 'maya.aryani@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(46, '51422046', 'Caraka Salahudin', '2006-07-12', 'aurora.handayani@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(47, '51422047', 'Juli Laksita', '2007-02-27', 'widya.wahyuni@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(48, '51422048', 'Najib Saragih', '2002-09-20', 'ihsan87@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(49, '51422049', 'Karimah Safitri', '2002-08-25', 'ghassanah@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(50, '51422050', 'Nabila Marpaung', '2000-08-22', 'salwa95@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(51, '51422051', 'Farah Aryani', '2002-04-27', 'gaiman76@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(52, '51422052', 'Mitra Napitupulu', '2005-01-11', 'widodo.carub@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(53, '51422053', 'Gaduh Situmorang', '2006-05-03', 'uyainah.lili@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(54, '51422054', 'Bala Narpati', '2005-05-22', 'olivia99@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(55, '51422055', 'Tari Mandasari', '2004-07-25', 'anastasia63@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(56, '51422056', 'Baktiono Jailani', '2006-11-20', 'psuryatmi@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(57, '51422057', 'Sabrina Narpati', '2002-07-23', 'prayitna.budiman@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(58, '51422058', 'Among Rahimah', '2004-12-16', 'salsabila.pangestu@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(59, '51422059', 'Ratih Yulianti', '2007-04-11', 'ina.napitupulu@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(60, '51422060', 'Mila Nasyiah', '2006-08-06', 'budi.utami@gmail.com', '1IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(61, '51422061', 'Kuncara Sihotang', '2002-02-17', 'saefullah.jamal@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(62, '51422062', 'Ratna Prakasa', '2005-05-02', 'sakti.wahyuni@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(63, '51422063', 'Lidya Nurdiyanti', '2000-01-07', 'xsuryono@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(64, '51422064', 'Elma Purnawati', '2004-03-27', 'restu81@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(65, '51422065', 'Balangga Pangestu', '2003-11-30', 'cici.pertiwi@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(66, '51422066', 'Ganjaran Hutasoit', '2003-04-29', 'msantoso@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(67, '51422067', 'Eva Pratiwi', '2005-10-17', 'rika.rahayu@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(68, '51422068', 'Oman Widiastuti', '2004-06-12', 'upuspasari@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(69, '51422069', 'Muni Winarno', '2005-06-15', 'wacana.winda@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(70, '51422070', 'Ghaliyati Mansur', '2002-03-23', 'yfarida@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(71, '51422071', 'Jinawi Wijayanti', '2001-05-08', 'kusmawati.zalindra@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(72, '51422072', 'Nadia Prastuti', '2003-01-20', 'kemal.salahudin@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(73, '51422073', 'Sakura Budiman', '2000-12-02', 'nusada@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(74, '51422074', 'Tania Najmudin', '2000-06-03', 'bnajmudin@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(75, '51422075', 'Lalita Hariyah', '2003-07-17', 'saefullah.parman@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(76, '51422076', 'Nova Pratama', '2001-04-15', 'npradipta@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(77, '51422077', 'Utama Haryanto', '2002-03-03', 'enugroho@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(78, '51422078', 'Dinda Pangestu', '2001-12-13', 'cahyo.yulianti@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(79, '51422079', 'Icha Salahudin', '2000-10-10', 'prayoga.victoria@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(80, '51422080', 'Laswi Wahyudin', '2007-06-23', 'apermata@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(81, '51422081', 'Ella Riyanti', '2004-09-02', 'fitria.pudjiastuti@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(82, '51422082', 'Warsita Saragih', '2003-02-06', 'palastri.gatot@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(83, '51422083', 'Argono Prasasta', '2004-02-15', 'tarihoran.indah@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(84, '51422084', 'Galiono Zulaika', '2004-08-06', 'musamah@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(85, '51422085', 'Garang Haryanti', '2001-04-29', 'vsinaga@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(86, '51422086', 'Saka Halimah', '2005-02-10', 'alika15@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(87, '51422087', 'Emin Yuniar', '2006-08-16', 'daru39@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(88, '51422088', 'Gasti Thamrin', '2000-01-06', 'kamila81@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(89, '51422089', 'Sari Mangunsong', '2004-10-24', 'tsafitri@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(90, '51422090', 'Natalia Anggraini', '2005-12-01', 'hidayat.dalima@gmail.com', '1IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(91, '51422091', 'Wardaya Utami', '2007-06-26', 'unjani.budiyanto@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(92, '51422092', 'Najam Napitupulu', '2007-01-09', 'danu62@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(93, '51422093', 'Melinda Widodo', '2007-05-25', 'khalim@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(94, '51422094', 'Ibun Prastuti', '2002-12-02', 'kayla03@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(95, '51422095', 'Hardi Purwanti', '2001-11-28', 'hakim.mila@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(96, '51422096', 'Pia Pudjiastuti', '2000-03-31', 'kusmawati.talia@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(97, '51422097', 'Surya Dabukke', '2002-08-27', 'wuwais@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(98, '51422098', 'Zulfa Rahayu', '2005-07-09', 'inasyiah@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(99, '51422099', 'Kenzie Lestari', '2001-06-14', 'dbudiman@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(100, '51422100', 'Icha Susanti', '2006-03-25', 'bahuraksa.saptono@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(101, '51422101', 'Zaenab Usada', '2000-05-07', 'suryatmi.kamaria@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(102, '51422102', 'Laras Pranowo', '2003-04-07', 'lestari.shania@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(103, '51422103', 'Tantri Haryanto', '2007-11-05', 'mnamaga@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(104, '51422104', 'Rahmi Prakasa', '2002-04-17', 'jhutapea@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(105, '51422105', 'Nadia Situmorang', '2002-10-08', 'nwasita@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(106, '51422106', 'Radika Wijayanti', '2003-10-26', 'uda97@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(107, '51422107', 'Sakura Hasanah', '2004-04-13', 'iirawan@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(108, '51422108', 'Tira Zulkarnain', '2004-05-08', 'harimurti84@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(109, '51422109', 'Nurul Usamah', '2001-02-07', 'tutama@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(110, '51422110', 'Titi Widodo', '2007-05-22', 'pangeran.prakasa@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(111, '51422111', 'Budi Oktaviani', '2003-12-11', 'permata.jasmani@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(112, '51422112', 'Rizki Setiawan', '2006-09-10', 'dian.putra@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(113, '51422113', 'Raditya Prasasta', '2002-05-11', 'wmustofa@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(114, '51422114', 'Rina Saptono', '2005-01-04', 'laksmiwati.kasim@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(115, '51422115', 'Lurhur Mardhiyah', '2001-01-16', 'padma29@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(116, '51422116', 'Ira Santoso', '2003-05-28', 'ganep53@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(117, '51422117', 'Emas Mayasari', '2005-02-22', 'lala.yolanda@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(118, '51422118', 'Kajen Padmasari', '2007-03-07', 'queen.haryanti@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(119, '51422119', 'Iriana Hutapea', '2005-01-26', 'chandra.utami@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(120, '51422120', 'Putu Saefullah', '2005-01-08', 'safina00@gmail.com', '1KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(121, '51422121', 'Ayu Safitri', '2000-11-02', 'yunita10@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(122, '51422122', 'Rachel Halimah', '2003-02-19', 'ibrahim.fujiati@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(123, '51422123', 'Paulin Jailani', '2007-04-12', 'prabu.wastuti@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(124, '51422124', 'Puji Sihombing', '2005-04-28', 'azalea03@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(125, '51422125', 'Anom Wahyudin', '2004-09-21', 'juli23@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(126, '51422126', 'Ihsan Tarihoran', '2002-11-26', 'rprasasta@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(127, '51422127', 'Gangsa Winarno', '2005-08-02', 'xpangestu@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(128, '51422128', 'Jasmani Iswahyudi', '2007-04-08', 'tania03@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(129, '51422129', 'Erik Yuliarti', '2001-08-07', 'nmaryadi@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(130, '51422130', 'Elma Mandasari', '2004-01-31', 'llestari@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(131, '51422131', 'Mumpuni Mansur', '2004-02-08', 'siska25@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(132, '51422132', 'Titi Prastuti', '2003-08-16', 'kprasetyo@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(133, '51422133', 'Darmaji Andriani', '2003-08-31', 'wastuti.ella@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(134, '51422134', 'Lutfan Winarsih', '2007-12-17', 'narpati.lutfan@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(135, '51422135', 'Restu Uwais', '2002-09-20', 'tasnim43@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(136, '51422136', 'Natalia Dongoran', '2002-03-21', 'csitorus@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(137, '51422137', 'Labuh Pradana', '2003-07-03', 'iwijayanti@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(138, '51422138', 'Kania Safitri', '2000-12-07', 'nainggolan.vanesa@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(139, '51422139', 'Harjasa Samosir', '2005-11-19', 'xoktaviani@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(140, '51422140', 'Jinawi Rahayu', '2003-07-09', 'uwais.carub@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(141, '51422141', 'Nova Wibowo', '2006-05-07', 'kartika24@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(142, '51422142', 'Harimurti Purnawati', '2001-03-07', 'janet12@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(143, '51422143', 'Nugraha Pradana', '2002-05-18', 'kusmawati.hana@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(144, '51422144', 'Fitria Lailasari', '2006-07-19', 'gasti.natsir@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(145, '51422145', 'Vera Gunarto', '2007-12-05', 'dalimin.lailasari@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(146, '51422146', 'Jais Winarsih', '2005-02-16', 'adhiarja98@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(147, '51422147', 'Galur Hutagalung', '2007-07-16', 'baktiadi57@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(148, '51422148', 'Karman Pertiwi', '2005-09-20', 'lukita.permata@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(149, '51422149', 'Jail Tampubolon', '2006-10-07', 'hastuti.heryanto@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(150, '51422150', 'Yuliana Saragih', '2005-09-28', 'sprastuti@gmail.com', '1KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:47:59'),
(151, '51422151', 'Jamalia Yolanda', '2005-05-23', 'cindy.thamrin@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(152, '51422152', 'Eva Budiyanto', '2001-07-22', 'kamaria76@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(153, '51422153', 'Ibrani Lazuardi', '2001-03-22', 'fwastuti@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(154, '51422154', 'Belinda Prasasta', '2005-01-29', 'tarihoran.gangsar@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(155, '51422155', 'Salwa Suartini', '2006-04-24', 'firmansyah.pia@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(156, '51422156', 'Zaenab Iswahyudi', '2007-05-19', 'utama43@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(157, '51422157', 'Hana Rajasa', '2005-11-14', 'lpudjiastuti@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(158, '51422158', 'Cahyo Prakasa', '2006-12-06', 'kusmawati.vero@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(159, '51422159', 'Viktor Wibisono', '2004-08-04', 'farah.purnawati@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(160, '51422160', 'Ana Novitasari', '2005-09-09', 'puspita.uli@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(161, '51422161', 'Cindy Samosir', '2001-03-20', 'umi.yuniar@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(162, '51422162', 'Ridwan Suartini', '2005-12-18', 'maheswara.pardi@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(163, '51422163', 'Silvia Waskita', '2001-02-24', 'langgeng.dabukke@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(164, '51422164', 'Martaka Nainggolan', '2007-06-09', 'pangeran.laksita@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(165, '51422165', 'Padma Situmorang', '2005-03-01', 'raihan.puspita@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(166, '51422166', 'Indah Santoso', '2002-11-23', 'nurdiyanti.galur@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(167, '51422167', 'Intan Rahayu', '2004-03-18', 'lintang48@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(168, '51422168', 'Jagaraga Usada', '2001-09-14', 'fathonah.firmansyah@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(169, '51422169', 'Unjani Santoso', '2004-06-26', 'calista.maulana@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(170, '51422170', 'Talia Megantara', '2001-02-18', 'lprasetyo@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(171, '51422171', 'Dipa Dabukke', '2001-04-26', 'chelsea.haryanti@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(172, '51422172', 'Fitria Prakasa', '2006-07-08', 'msitorus@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(173, '51422173', 'Dirja Firmansyah', '2000-02-07', 'wahyudin.lalita@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(174, '51422174', 'Ani Prastuti', '2005-01-05', 'marpaung.kemba@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(175, '51422175', 'Hardi Dongoran', '2002-07-06', 'susanti.puspa@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(176, '51422176', 'Jasmin Maryadi', '2005-06-17', 'hari.nuraini@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(177, '51422177', 'Lidya Rajasa', '2004-10-28', 'anggabaya.pratiwi@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(178, '51422178', 'Farah Wacana', '2004-08-13', 'melani.fitria@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(179, '51422179', 'Bella Thamrin', '2001-01-07', 'sirait.jabal@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(180, '51422180', 'Cahyono Maheswara', '2003-11-24', 'eluh76@gmail.com', '1KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(181, '51422181', 'Ade Maryadi', '2002-07-03', 'emas.laksita@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(182, '51422182', 'Purwanto Pratiwi', '2002-08-23', 'hmulyani@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(183, '51422183', 'Ajeng Laksita', '2005-10-14', 'yoga.farida@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(184, '51422184', 'Devi Puspita', '2006-11-01', 'psitorus@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(185, '51422185', 'Caraka Kusumo', '2000-05-22', 'gabriella.fujiati@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(186, '51422186', 'Latika Widodo', '2004-10-03', 'iramadan@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(187, '51422187', 'Halim Riyanti', '2001-10-25', 'marpaung.argono@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(188, '51422188', 'Dina Novitasari', '2001-09-13', 'smardhiyah@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(189, '51422189', 'Heryanto Mahendra', '2006-07-08', 'plaksmiwati@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(190, '51422190', 'Bagiya Mandala', '2002-10-10', 'elisa.mahendra@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(191, '51422191', 'Nurul Astuti', '2003-04-20', 'bahuwirya24@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(192, '51422192', 'Yani Yuliarti', '2004-09-11', 'widiastuti.zahra@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(193, '51422193', 'Galih Handayani', '2000-05-23', 'wmandala@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(194, '51422194', 'Mariadi Prakasa', '2001-07-31', 'jail04@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(195, '51422195', 'Fathonah Lestari', '2001-06-03', 'winarsih.lintang@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(196, '51422196', 'Victoria Permadi', '2006-09-19', 'putri59@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(197, '51422197', 'Tasdik Natsir', '2004-08-04', 'purwa.rahayu@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(198, '51422198', 'Almira Samosir', '2000-12-19', 'zaenab.santoso@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(199, '51422199', 'Karman Lailasari', '2001-11-15', 'purnawati.saiful@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(200, '51422200', 'Elisa Laksita', '2002-07-10', 'puspita.cornelia@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(201, '51422201', 'Gabriella Maheswara', '2006-05-15', 'iyolanda@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(202, '51422202', 'Cagak Pradipta', '2007-05-18', 'jasmin20@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(203, '51422203', 'Murti Zulkarnain', '2005-08-09', 'widiastuti.jayeng@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(204, '51422204', 'Manah Hasanah', '2006-12-06', 'xutami@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(205, '51422205', 'Citra Haryanti', '2001-07-21', 'ddamanik@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(206, '51422206', 'Dewi Saragih', '2007-11-18', 'fwahyuni@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(207, '51422207', 'Tedi Puspasari', '2005-11-20', 'bzulaika@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(208, '51422208', 'Ifa Usamah', '2000-02-18', 'danu48@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(209, '51422209', 'Dadi Natsir', '2006-07-07', 'salahudin.emil@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(210, '51422210', 'Anggabaya Nurdiyanti', '2000-04-07', 'diah.handayani@gmail.com', '2IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(211, '51422211', 'Maya Pertiwi', '2002-08-17', 'aryani.dina@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(212, '51422212', 'Dwi Budiyanto', '2007-10-25', 'rpradana@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(213, '51422213', 'Vanesa Handayani', '2003-07-21', 'moktaviani@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(214, '51422214', 'Sidiq Melani', '2004-10-10', 'uwaluyo@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(215, '51422215', 'Michelle Ardianto', '2006-04-21', 'oyuliarti@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(216, '51422216', 'Dimaz Waluyo', '2003-04-08', 'genta69@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(217, '51422217', 'Dartono Megantara', '2000-12-31', 'jail.astuti@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(218, '51422218', 'Patricia Novitasari', '2005-09-15', 'nardi.tarihoran@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(219, '51422219', 'Harsaya Hastuti', '2002-11-08', 'jamalia77@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(220, '51422220', 'Viman Fujiati', '2002-11-27', 'kayla.sihombing@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(221, '51422221', 'Gading Farida', '2003-02-10', 'nsuartini@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(222, '51422222', 'Harjasa Mulyani', '2005-09-13', 'mmardhiyah@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(223, '51422223', 'Belinda Nuraini', '2003-10-08', 'edward.hutasoit@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(224, '51422224', 'Daliman Permata', '2001-05-20', 'farah95@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(225, '51422225', 'Rahmat Oktaviani', '2000-01-02', 'wnainggolan@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(226, '51422226', 'Nurul Rajasa', '2005-11-08', 'ihsan16@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(227, '51422227', 'Karman Najmudin', '2001-05-18', 'ihardiansyah@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(228, '51422228', 'Vanya Prastuti', '2001-05-28', 'baktianto43@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(229, '51422229', 'Ajimat Simbolon', '2004-02-25', 'ana.maryadi@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(230, '51422230', 'Betania Wibowo', '2000-09-14', 'vwaskita@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(231, '51422231', 'Artawan Fujiati', '2002-04-12', 'kasim.pudjiastuti@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(232, '51422232', 'Rahmat Laksmiwati', '2001-05-18', 'adriansyah.radit@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(233, '51422233', 'Lutfan Napitupulu', '2000-10-16', 'aurora83@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(234, '51422234', 'Qori Mulyani', '2004-12-05', 'amalia.nurdiyanti@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(235, '51422235', 'Jail Kuswandari', '2003-11-03', 'laksita.kenzie@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(236, '51422236', 'Tira Nasyidah', '2001-10-15', 'galang62@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(237, '51422237', 'Victoria Usamah', '2004-12-20', 'tarihoran.sari@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(238, '51422238', 'Fitriani Firmansyah', '2001-12-19', 'oni35@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(239, '51422239', 'Winda Firmansyah', '2006-12-19', 'ghani.simbolon@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(240, '51422240', 'Maimunah Winarsih', '2005-03-15', 'ciaobella63@gmail.com', '2IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(241, '51422241', 'Ella Mahendra', '2004-09-27', 'iswahyudi.zahra@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(242, '51422242', 'Nyana Pranowo', '2004-12-22', 'usyi.wasita@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(243, '51422243', 'Raden Susanti', '2006-09-16', 'wibowo.septi@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(244, '51422244', 'Zaenab Suryatmi', '2000-12-07', 'dinda88@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(245, '51422245', 'Prasetyo Utami', '2004-05-18', 'ciaobella.saragih@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(246, '51422246', 'Emin Rahayu', '2002-05-01', 'kezia.saputra@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(247, '51422247', 'Juli Saptono', '2000-11-16', 'vanggriawan@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(248, '51422248', 'Puji Ardianto', '2005-06-21', 'hari.sitorus@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(249, '51422249', 'Martana Usamah', '2006-04-15', 'hasanah.farah@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(250, '51422250', 'Mila Wijaya', '2002-03-20', 'lamar44@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(251, '51422251', 'Ilsa Sinaga', '2001-02-20', 'iswahyudi.keisha@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(252, '51422252', 'Rachel Setiawan', '2001-06-21', 'kiandra.halimah@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(253, '51422253', 'Zaenab Laksita', '2005-08-15', 'purwanti.prakosa@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(254, '51422254', 'Malika Hutasoit', '2003-12-03', 'esuryono@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(255, '51422255', 'Nadia Pradipta', '2006-12-14', 'nsudiati@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(256, '51422256', 'Narji Suryatmi', '2005-09-20', 'wijayanti.kanda@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(257, '51422257', 'Hasna Puspita', '2006-01-02', 'imarbun@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(258, '51422258', 'Galur Suartini', '2007-12-08', 'juli14@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(259, '51422259', 'Lutfan Susanti', '2002-05-06', 'ttarihoran@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(260, '51422260', 'Zamira Zulaika', '2002-08-17', 'zulaikha.nasyiah@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(261, '51422261', 'Karsana Prastuti', '2000-07-10', 'mahesa73@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(262, '51422262', 'Alika Nurdiyanti', '2003-07-14', 'arahayu@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(263, '51422263', 'Laras Hasanah', '2000-08-01', 'quwais@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(264, '51422264', 'Harja Waluyo', '2001-01-09', 'jaka29@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(265, '51422265', 'Laras Utami', '2000-12-19', 'riyanti.asman@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(266, '51422266', 'Hana Yuliarti', '2005-09-13', 'cager66@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(267, '51422267', 'Jasmani Haryanto', '2003-01-14', 'endra.prabowo@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(268, '51422268', 'Samiah Mandasari', '2005-06-06', 'tamba.lanang@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(269, '51422269', 'Malik Hariyah', '2007-03-14', 'putra.harja@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(270, '51422270', 'Michelle Kuswoyo', '2000-08-13', 'irma.saragih@gmail.com', '2IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(271, '51422271', 'Putri Widodo', '2006-05-28', 'aurora49@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(272, '51422272', 'Puti Usada', '2005-05-29', 'kurniawan.maryanto@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(273, '51422273', 'Titi Wibowo', '2001-10-13', 'zlaksmiwati@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(274, '51422274', 'Kala Nuraini', '2000-08-25', 'srahimah@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(275, '51422275', 'Raihan Hartati', '2001-09-26', 'jmansur@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(276, '51422276', 'Azalea Saptono', '2005-05-09', 'hwastuti@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(277, '51422277', 'Tugiman Marpaung', '2004-07-29', 'hari.susanti@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(278, '51422278', 'Sabar Saputra', '2005-03-10', 'dewi93@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(279, '51422279', 'Raina Handayani', '2006-09-17', 'gambira18@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(280, '51422280', 'Setya Natsir', '2004-08-16', 'chelsea.ardianto@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(281, '51422281', 'Mala Farida', '2005-01-22', 'widya.yuniar@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(282, '51422282', 'Maryadi Laksmiwati', '2006-03-19', 'kacung.latupono@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(283, '51422283', 'Mujur Saragih', '2006-03-13', 'bhartati@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(284, '51422284', 'Umi Hasanah', '2003-11-09', 'ghabibi@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(285, '51422285', 'Zamira Halim', '2003-12-11', 'vputra@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(286, '51422286', 'Okto Aryani', '2001-04-19', 'okuswoyo@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(287, '51422287', 'Yulia Sihombing', '2000-01-19', 'nashiruddin.karimah@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(288, '51422288', 'Paulin Hutapea', '2001-03-07', 'tsudiati@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(289, '51422289', 'Karja Permata', '2004-06-06', 'ihandayani@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(290, '51422290', 'Omar Lestari', '2003-02-04', 'namaga.putri@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(291, '51422291', 'Gabriella Sihotang', '2004-08-26', 'sandriani@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(292, '51422292', 'Kuncara Kusumo', '2003-01-06', 'nadine53@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(293, '51422293', 'Zalindra Puspita', '2003-01-27', 'snuraini@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(294, '51422294', 'Makuta Winarsih', '2005-08-11', 'hilda.sinaga@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(295, '51422295', 'Pranawa Utami', '2002-02-16', 'vino.sinaga@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(296, '51422296', 'Setya Narpati', '2002-11-09', 'pratama.martana@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(297, '51422297', 'Raisa Hardiansyah', '2006-06-18', 'usamah.tania@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(298, '51422298', 'Marwata Wahyudin', '2005-01-04', 'prastuti.violet@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(299, '51422299', 'Wardi Tampubolon', '2001-08-24', 'tampubolon.fitriani@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(300, '51422300', 'Padmi Gunawan', '2002-11-22', 'zizi.sirait@gmail.com', '2KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(301, '51422301', 'Luwar Utami', '2001-03-05', 'iswahyudi.rudi@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(302, '51422302', 'Ayu Usada', '2007-08-04', 'ghaliyati02@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(303, '51422303', 'Asirwanda Mardhiyah', '2001-11-23', 'ozulaika@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(304, '51422304', 'Widya Yolanda', '2000-12-26', 'xmaryadi@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(305, '51422305', 'Caket Kuswoyo', '2000-03-20', 'aurora10@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(306, '51422306', 'Lembah Wasita', '2003-06-02', 'queen86@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(307, '51422307', 'Prabawa Santoso', '2002-02-24', 'sgunawan@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(308, '51422308', 'Rachel Yuniar', '2004-11-14', 'rahman69@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00');
INSERT INTO `npm_datasets` (`id`, `npm`, `nama`, `tanggal_lahir`, `email`, `kelas`, `periode`, `status`, `created_at`, `updated_at`) VALUES
(309, '51422309', 'Kenes Andriani', '2000-09-11', 'suwarno.zizi@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(310, '51422310', 'Hasna Novitasari', '2004-05-08', 'samiah.sitorus@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(311, '51422311', 'Raihan Halimah', '2001-04-15', 'prabowo.usamah@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(312, '51422312', 'Ellis Sudiati', '2000-11-25', 'uwais.legawa@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(313, '51422313', 'Vanesa Rahmawati', '2000-10-30', 'wacana.jaya@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(314, '51422314', 'Eja Halimah', '2000-03-10', 'wasita.farah@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(315, '51422315', 'Kajen Zulkarnain', '2002-04-23', 'dinda.nugroho@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(316, '51422316', 'Ganda Yolanda', '2005-12-12', 'imahendra@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(317, '51422317', 'Cemeti Nasyidah', '2002-10-13', 'fathonah20@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(318, '51422318', 'Kemba Lazuardi', '2003-12-21', 'ira.uwais@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(319, '51422319', 'Citra Mansur', '2003-07-21', 'umaryati@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(320, '51422320', 'Janet Farida', '2007-08-13', 'ddamanik@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(321, '51422321', 'Wardi Siregar', '2007-03-11', 'pratama.leo@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(322, '51422322', 'Yuni Winarsih', '2003-12-23', 'plailasari@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(323, '51422323', 'Vero Riyanti', '2006-09-11', 'ppratiwi@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(324, '51422324', 'Tira Mustofa', '2001-12-08', 'harsana.narpati@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(325, '51422325', 'Nadine Farida', '2002-10-10', 'sudiati.titin@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(326, '51422326', 'Anastasia Widiastuti', '2003-09-22', 'uyulianti@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(327, '51422327', 'Ghaliyati Saputra', '2006-03-17', 'indah02@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(328, '51422328', 'Warsita Narpati', '2005-05-18', 'hwinarsih@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(329, '51422329', 'Queen Namaga', '2004-07-22', 'prasetyo.dalima@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(330, '51422330', 'Jagaraga Utami', '2004-09-18', 'kayla.hutapea@gmail.com', '2KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(331, '51422331', 'Lintang Saputra', '2002-10-31', 'wibowo.chelsea@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(332, '51422332', 'Purwanto Halimah', '2000-07-10', 'hardiansyah.prabawa@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(333, '51422333', 'Emin Nasyiah', '2006-09-24', 'ajimat.firgantoro@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(334, '51422334', 'Jessica Prabowo', '2003-04-22', 'akarsana.melani@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(335, '51422335', 'Digdaya Yuniar', '2001-12-11', 'ajiono.uyainah@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(336, '51422336', 'Umay Novitasari', '2000-11-21', 'adiarja.kuswoyo@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(337, '51422337', 'Belinda Siregar', '2007-11-10', 'hassanah.taufik@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(338, '51422338', 'Ina Hartati', '2003-02-28', 'sitorus.bahuwirya@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(339, '51422339', 'Ifa Natsir', '2001-12-24', 'waluyo.hasna@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(340, '51422340', 'Kezia Maryadi', '2002-02-23', 'dewi04@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(341, '51422341', 'Citra Usamah', '2006-01-11', 'latif44@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(342, '51422342', 'Ikhsan Zulaika', '2000-12-28', 'ramadan.emin@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(343, '51422343', 'Ajiono Napitupulu', '2006-10-25', 'usada.belinda@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(344, '51422344', 'Elvin Pudjiastuti', '2002-08-31', 'leo.sihombing@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(345, '51422345', 'Mustofa Maulana', '2001-08-25', 'qori.iswahyudi@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(346, '51422346', 'Nurul Anggriawan', '2003-08-30', 'susanti.makuta@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(347, '51422347', 'Puput Budiyanto', '2000-06-23', 'gzulaika@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(348, '51422348', 'Erik Namaga', '2001-08-27', 'cakrawangsa.wastuti@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(349, '51422349', 'Bahuraksa Padmasari', '2006-10-29', 'maras76@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(350, '51422350', 'Garan Simanjuntak', '2000-08-07', 'bahuwirya81@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(351, '51422351', 'Rina Pertiwi', '2000-09-03', 'hnasyidah@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(352, '51422352', 'Latika Handayani', '2003-07-16', 'harto29@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(353, '51422353', 'Queen Situmorang', '2000-07-01', 'qori08@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(354, '51422354', 'Kayun Yuliarti', '2005-08-27', 'puspita.zaenab@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(355, '51422355', 'Himawan Wulandari', '2006-11-15', 'tina38@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(356, '51422356', 'Karimah Prayoga', '2006-04-04', 'knasyiah@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(357, '51422357', 'Gada Padmasari', '2006-06-10', 'imaheswara@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(358, '51422358', 'Mala Pranowo', '2004-09-10', 'jessica.prayoga@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(359, '51422359', 'Vanesa Hastuti', '2007-05-03', 'widiastuti.lidya@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(360, '51422360', 'Harto Padmasari', '2004-10-20', 'mnatsir@gmail.com', '2KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(361, '51422361', 'Upik Nababan', '2000-06-27', 'luhung41@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(362, '51422362', 'Nilam Oktaviani', '2002-06-16', 'usamah.cornelia@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(363, '51422363', 'Estiono Hariyah', '2001-10-06', 'swaluyo@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(364, '51422364', 'Salimah Samosir', '2005-06-21', 'bakijan.hasanah@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(365, '51422365', 'Mustofa Saptono', '2004-07-01', 'safina12@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(366, '51422366', 'Zamira Astuti', '2007-08-30', 'prabu.prakasa@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(367, '51422367', 'Hairyanto Aryani', '2004-02-29', 'prakasa.karen@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(368, '51422368', 'Jasmani Januar', '2004-04-15', 'drajat.yuliarti@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(369, '51422369', 'Prima Winarsih', '2007-02-06', 'uprayoga@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(370, '51422370', 'Halima Yuniar', '2006-10-03', 'sihotang.rahmi@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(371, '51422371', 'Ulva Siregar', '2006-02-06', 'wahyuni.indah@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(372, '51422372', 'Indah Saragih', '2005-07-07', 'qgunawan@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(373, '51422373', 'Zizi Halimah', '2007-04-22', 'utama94@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(374, '51422374', 'Langgeng Permadi', '2004-08-12', 'hutapea.parman@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(375, '51422375', 'Jarwi Winarno', '2002-02-13', 'hassanah.ellis@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(376, '51422376', 'Raina Pratiwi', '2005-10-05', 'winarsih.dasa@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(377, '51422377', 'Gamanto Wijayanti', '2006-04-12', 'xhassanah@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(378, '51422378', 'Laila Zulkarnain', '2006-03-12', 'rahayu.widiastuti@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(379, '51422379', 'Daliman Pranowo', '2005-05-03', 'asman.santoso@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(380, '51422380', 'Enteng Puspita', '2006-05-18', 'raina16@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(381, '51422381', 'Harto Handayani', '2003-07-20', 'julia61@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(382, '51422382', 'Zizi Winarsih', '2004-01-29', 'maulana.aurora@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(383, '51422383', 'Ifa Yuniar', '2006-12-15', 'qsiregar@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(384, '51422384', 'Endah Nababan', '2007-09-01', 'zulaikha.habibi@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(385, '51422385', 'Lasmanto Pratiwi', '2000-05-18', 'dadap.hardiansyah@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(386, '51422386', 'Elvina Jailani', '2005-11-26', 'fputra@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(387, '51422387', 'Jayeng Mustofa', '2004-12-02', 'laksita.rahayu@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(388, '51422388', 'Mala Oktaviani', '2003-08-16', 'karsa.oktaviani@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(389, '51422389', 'Anastasia Wijayanti', '2002-11-24', 'eva92@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(390, '51422390', 'Jinawi Tampubolon', '2003-05-02', 'puti34@gmail.com', '3IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(391, '51422391', 'Jaswadi Rajasa', '2001-12-11', 'ivan.hartati@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(392, '51422392', 'Hani Nasyidah', '2005-06-25', 'karja15@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(393, '51422393', 'Puti Agustina', '2005-12-06', 'prakosa.nababan@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(394, '51422394', 'Johan Wacana', '2005-08-15', 'lazuardi.carub@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(395, '51422395', 'Cawuk Mandasari', '2000-04-09', 'rini.nasyidah@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(396, '51422396', 'Laras Suwarno', '2004-10-17', 'situmorang.vanya@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(397, '51422397', 'Dartono Mardhiyah', '2006-04-03', 'rahayu.gina@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(398, '51422398', 'Ihsan Putra', '2007-06-11', 'uyainah.maryanto@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(399, '51422399', 'Wani Napitupulu', '2002-03-03', 'kenzie.rahmawati@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(400, '51422400', 'Eva Hardiansyah', '2005-12-19', 'megantara.tantri@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(401, '51422401', 'Zelda Saptono', '2007-01-03', 'waskita.kani@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(402, '51422402', 'Nurul Waluyo', '2006-08-06', 'rahayu.riyanti@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(403, '51422403', 'Balangga Puspasari', '2007-10-17', 'usada.irwan@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(404, '51422404', 'Sabrina Nurdiyanti', '2002-08-06', 'balangga.wibisono@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(405, '51422405', 'Jamal Adriansyah', '2000-01-28', 'jessica46@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:00'),
(406, '51422406', 'Johan Namaga', '2003-03-28', 'tiara94@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(407, '51422407', 'Azalea Budiyanto', '2004-03-01', 'bhardiansyah@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(408, '51422408', 'Lintang Hakim', '2002-11-19', 'setya.prastuti@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(409, '51422409', 'Jaya Budiyanto', '2001-08-25', 'warta.yulianti@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(410, '51422410', 'Gabriella Nurdiyanti', '2001-01-23', 'ian65@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(411, '51422411', 'Citra Winarsih', '2000-10-11', 'edi14@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(412, '51422412', 'Dalima Winarno', '2004-02-16', 'salwa59@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(413, '51422413', 'Tania Nababan', '2004-02-25', 'langgeng82@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(414, '51422414', 'Artanto Kusmawati', '2001-12-11', 'oliva.kusmawati@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(415, '51422415', 'Dalima Pratiwi', '2005-07-17', 'ynugroho@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(416, '51422416', 'Aslijan Salahudin', '2003-03-24', 'fpermadi@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(417, '51422417', 'Maria Firgantoro', '2004-11-23', 'xlatupono@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(418, '51422418', 'Shakila Maryadi', '2001-11-28', 'rwastuti@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(419, '51422419', 'Cici Anggriawan', '2000-01-20', 'vyuliarti@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(420, '51422420', 'Artawan Mahendra', '2003-09-20', 'mnashiruddin@gmail.com', '3IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(421, '51422421', 'Ida Kuswandari', '2005-05-11', 'nadia72@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(422, '51422422', 'Oni Fujiati', '2002-02-17', 'harja.nurdiyanti@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(423, '51422423', 'Arta Yolanda', '2005-04-18', 'satya79@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(424, '51422424', 'Elma Nuraini', '2002-03-29', 'qmaryati@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(425, '51422425', 'Amalia Permata', '2004-08-24', 'ulya83@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(426, '51422426', 'Asirwada Nashiruddin', '2002-04-13', 'uli42@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(427, '51422427', 'Zamira Haryanti', '2004-01-26', 'himawan58@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(428, '51422428', 'Elma Wahyuni', '2005-11-14', 'onamaga@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(429, '51422429', 'Chandra Sihotang', '2003-02-03', 'zulaika.karya@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(430, '51422430', 'Yulia Anggraini', '2003-06-02', 'vanesa10@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(431, '51422431', 'Genta Yuniar', '2005-05-09', 'harsaya.prasetya@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(432, '51422432', 'Zulaikha Halimah', '2001-10-29', 'yolanda.reksa@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(433, '51422433', 'Bagya Hasanah', '2001-01-11', 'janggraini@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(434, '51422434', 'Ulva Safitri', '2004-04-11', 'ramadan.teddy@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(435, '51422435', 'Karya Firmansyah', '2003-11-06', 'amalia70@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(436, '51422436', 'Wawan Natsir', '2006-02-27', 'padmasari.maimunah@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(437, '51422437', 'Ade Lazuardi', '2004-10-01', 'ynababan@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(438, '51422438', 'Usyi Mangunsong', '2006-11-24', 'vanesa99@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(439, '51422439', 'Tania Astuti', '2007-03-13', 'hnugroho@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(440, '51422440', 'Endah Novitasari', '2003-08-11', 'simbolon.fitria@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(441, '51422441', 'Yuliana Nashiruddin', '2000-11-06', 'hpradipta@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(442, '51422442', 'Yuni Sihotang', '2006-06-22', 'melani.tami@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(443, '51422443', 'Ratih Riyanti', '2001-07-29', 'safina79@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(444, '51422444', 'Laras Hastuti', '2001-11-26', 'qlestari@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(445, '51422445', 'Jelita Padmasari', '2003-06-28', 'vwinarno@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(446, '51422446', 'Cawisono Wahyudin', '2000-01-29', 'padma.maheswara@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(447, '51422447', 'Nasrullah Habibi', '2002-01-27', 'vanesa.firgantoro@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(448, '51422448', 'Yuni Tarihoran', '2004-04-21', 'timbul.aryani@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(449, '51422449', 'Luthfi Hidayanto', '2000-01-30', 'yulianti.raden@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(450, '51422450', 'Diana Saputra', '2007-12-17', 'swidiastuti@gmail.com', '3IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(451, '51422451', 'Fathonah Sitorus', '2005-03-13', 'permata.yani@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(452, '51422452', 'Eja Wibisono', '2004-03-04', 'utami.kania@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(453, '51422453', 'Zelaya Mangunsong', '2005-05-02', 'dirja.andriani@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(454, '51422454', 'Jindra Yulianti', '2000-04-12', 'maulana.raden@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(455, '51422455', 'Paulin Hutagalung', '2003-07-16', 'clara18@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(456, '51422456', 'Suci Lailasari', '2004-11-25', 'utami.alika@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(457, '51422457', 'Silvia Hakim', '2005-01-22', 'jaeman76@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(458, '51422458', 'Ikhsan Pradipta', '2003-04-27', 'gharyanto@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(459, '51422459', 'Ciaobella Novitasari', '2007-05-01', 'balidin86@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(460, '51422460', 'Asmuni Laksmiwati', '2001-11-28', 'talia.pertiwi@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(461, '51422461', 'Hesti Firgantoro', '2002-03-26', 'azalea40@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(462, '51422462', 'Kania Purwanti', '2001-10-10', 'rajasa.siti@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(463, '51422463', 'Yessi Oktaviani', '2006-03-12', 'habibi.winda@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(464, '51422464', 'Caraka Wastuti', '2006-09-13', 'hutasoit.labuh@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(465, '51422465', 'Dimas Simanjuntak', '2004-01-14', 'prastuti.paiman@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(466, '51422466', 'Damu Wastuti', '2007-02-08', 'mardhiyah.umi@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(467, '51422467', 'Warji Kusumo', '2004-03-01', 'hwinarno@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(468, '51422468', 'Lili Sirait', '2006-05-29', 'flestari@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(469, '51422469', 'Cinta Safitri', '2006-09-07', 'dprasetyo@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(470, '51422470', 'Jabal Natsir', '2007-08-24', 'oktaviani.tari@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(471, '51422471', 'Laksana Zulaika', '2003-11-01', 'fitriani.hutasoit@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(472, '51422472', 'Rama Hakim', '2004-07-14', 'bakiman02@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(473, '51422473', 'Hamima Aryani', '2000-12-08', 'santoso.kartika@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(474, '51422474', 'Paramita Anggraini', '2002-05-28', 'irsad.lailasari@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(475, '51422475', 'Zamira Hidayanto', '2000-07-17', 'ulaksmiwati@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(476, '51422476', 'Martaka Yuliarti', '2000-10-17', 'ibudiyanto@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(477, '51422477', 'Syahrini Hassanah', '2005-05-01', 'urahayu@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(478, '51422478', 'Johan Tampubolon', '2006-09-03', 'dprasasta@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(479, '51422479', 'Jasmani Novitasari', '2001-06-27', 'fujiati.gangsa@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(480, '51422480', 'Mutia Mandasari', '2004-06-16', 'widiastuti.kamila@gmail.com', '3KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(481, '51422481', 'Samiah Namaga', '2004-01-04', 'winarno.fathonah@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(482, '51422482', 'Wakiman Andriani', '2001-01-20', 'victoria.puspasari@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(483, '51422483', 'Tira Anggraini', '2002-03-26', 'gatot.maheswara@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(484, '51422484', 'Maya Salahudin', '2003-11-14', 'shania58@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(485, '51422485', 'Adikara Laksita', '2000-11-11', 'maryati.tari@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(486, '51422486', 'Shania Halim', '2005-01-28', 'keisha83@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(487, '51422487', 'Genta Ramadan', '2005-07-29', 'habibi.zamira@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(488, '51422488', 'Prasetya Maryati', '2006-07-14', 'vivi66@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(489, '51422489', 'Eman Usada', '2004-02-04', 'obudiyanto@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(490, '51422490', 'Paris Astuti', '2006-10-07', 'yani.prasasta@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(491, '51422491', 'Mutia Budiman', '2005-08-06', 'srahimah@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(492, '51422492', 'Keisha Sirait', '2003-01-11', 'gatra.irawan@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(493, '51422493', 'Teddy Prayoga', '2006-08-23', 'genta64@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(494, '51422494', 'Labuh Prakasa', '2005-12-27', 'gina99@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(495, '51422495', 'Nabila Sihotang', '2004-01-22', 'zulaika.maras@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(496, '51422496', 'Baktiadi Halimah', '2005-05-05', 'paulin.mardhiyah@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(497, '51422497', 'Laswi Farida', '2002-08-24', 'purwanti.yance@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(498, '51422498', 'Kezia Halim', '2001-12-05', 'tugiman.halim@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(499, '51422499', 'Almira Rahayu', '2000-11-12', 'yani.jailani@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(500, '51422500', 'Ulva Palastri', '2001-06-19', 'artanto.wasita@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(501, '51422501', 'Olivia Prastuti', '2001-04-18', 'situmorang.malika@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(502, '51422502', 'Daliono Safitri', '2001-05-22', 'catur38@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(503, '51422503', 'Bakijan Sitorus', '2001-02-22', 'daru55@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(504, '51422504', 'Wage Mustofa', '2006-06-02', 'simbolon.rafi@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(505, '51422505', 'Wira Kusmawati', '2003-10-24', 'hariyah.digdaya@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(506, '51422506', 'Talia Suwarno', '2002-08-01', 'fwaluyo@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(507, '51422507', 'Dipa Prayoga', '2005-09-05', 'halim.prabowo@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(508, '51422508', 'Garda Wulandari', '2000-01-27', 'usamah.mahdi@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(509, '51422509', 'Hasta Andriani', '2001-07-10', 'bakijan65@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(510, '51422510', 'Laila Prakasa', '2006-02-24', 'paulin.situmorang@gmail.com', '3KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(511, '51422511', 'Prabu Mandasari', '2007-07-24', 'nkurniawan@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(512, '51422512', 'Tami Hastuti', '2001-10-13', 'caraka.santoso@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(513, '51422513', 'Putu Nasyidah', '2004-12-18', 'pangestu02@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(514, '51422514', 'Garang Wulandari', '2005-09-18', 'epratiwi@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(515, '51422515', 'Hartana Setiawan', '2006-09-13', 'elma03@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(516, '51422516', 'Cici Situmorang', '2004-10-22', 'anita.haryanti@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(517, '51422517', 'Laras Wibowo', '2007-06-15', 'yuniar.gilda@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(518, '51422518', 'Hendra Melani', '2006-05-24', 'rmangunsong@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(519, '51422519', 'Talia Maheswara', '2001-08-12', 'kmarpaung@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(520, '51422520', 'Rahmi Purnawati', '2003-02-07', 'siska.uyainah@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(521, '51422521', 'Perkasa Safitri', '2007-05-16', 'dariati00@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(522, '51422522', 'Ulya Manullang', '2002-01-24', 'knovitasari@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(523, '51422523', 'Samiah Kurniawan', '2006-06-25', 'putra.koko@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(524, '51422524', 'Yuliana Salahudin', '2007-02-12', 'purwanti.samiah@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(525, '51422525', 'Citra Riyanti', '2000-07-05', 'ganjaran.sinaga@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(526, '51422526', 'Zamira Putra', '2007-02-26', 'andriani.galang@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(527, '51422527', 'Vanesa Tamba', '2007-03-25', 'radit36@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(528, '51422528', 'Jayeng Nababan', '2001-12-10', 'hasna15@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(529, '51422529', 'Cakrajiya Maheswara', '2003-01-18', 'amelia.waskita@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(530, '51422530', 'Karma Hidayanto', '2000-04-29', 'caket69@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(531, '51422531', 'Rosman Fujiati', '2003-12-27', 'nabila.laksita@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(532, '51422532', 'Victoria Hastuti', '2000-09-27', 'susanti.mitra@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(533, '51422533', 'Wardaya Firgantoro', '2005-11-22', 'ymardhiyah@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(534, '51422534', 'Ira Sirait', '2005-03-30', 'cahyadi49@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(535, '51422535', 'Febi Nainggolan', '2003-10-03', 'nrahayu@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(536, '51422536', 'Melinda Usamah', '2003-10-18', 'mulyanto.saputra@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(537, '51422537', 'Puti Simanjuntak', '2005-07-15', 'darmaji.wijayanti@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(538, '51422538', 'Tina Irawan', '2003-02-28', 'hardana82@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(539, '51422539', 'Jail Permadi', '2005-10-04', 'eka.sitompul@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(540, '51422540', 'Yessi Riyanti', '2005-02-17', 'twibowo@gmail.com', '3KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(541, '51422541', 'Talia Prayoga', '2006-12-07', 'pprakasa@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(542, '51422542', 'Bakianto Laksita', '2001-11-28', 'damar41@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(543, '51422543', 'Empluk Simbolon', '2007-06-22', 'sfujiati@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(544, '51422544', 'Bakiono Hassanah', '2002-10-07', 'nova04@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(545, '51422545', 'Dalima Situmorang', '2001-08-02', 'wastuti.tirtayasa@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(546, '51422546', 'Ajimin Astuti', '2007-02-13', 'szulkarnain@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(547, '51422547', 'Estiono Safitri', '2002-05-09', 'cakrajiya81@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(548, '51422548', 'Ajeng Thamrin', '2003-10-15', 'nrima.nugroho@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(549, '51422549', 'Tirta Firmansyah', '2002-01-31', 'kania.wasita@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(550, '51422550', 'Balapati Padmasari', '2004-04-12', 'qpratiwi@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(551, '51422551', 'Ratih Pratama', '2006-02-17', 'plaksita@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(552, '51422552', 'Arsipatra Lazuardi', '2003-07-04', 'raisa66@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(553, '51422553', 'Rendy Prasasta', '2002-02-25', 'salimah06@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(554, '51422554', 'Queen Kuswoyo', '2007-08-10', 'gading62@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(555, '51422555', 'Zulfa Simanjuntak', '2005-10-29', 'cemplunk.prasetya@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(556, '51422556', 'Elisa Handayani', '2000-12-02', 'endah.mangunsong@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(557, '51422557', 'Rangga Simanjuntak', '2001-02-03', 'latika57@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(558, '51422558', 'Almira Sitorus', '2003-01-26', 'ranggraini@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(559, '51422559', 'Okta Usamah', '2004-06-13', 'vputra@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(560, '51422560', 'Ibrahim Habibi', '2003-06-18', 'karna11@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(561, '51422561', 'Tirtayasa Jailani', '2003-01-26', 'puspita.michelle@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(562, '51422562', 'Silvia Puspita', '2000-05-22', 'muni38@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(563, '51422563', 'Cakrabirawa Utama', '2001-06-09', 'ysuryatmi@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(564, '51422564', 'Dina Mansur', '2001-01-05', 'narpati.jelita@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(565, '51422565', 'Padmi Pudjiastuti', '2002-12-24', 'firgantoro.jarwi@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(566, '51422566', 'Gandewa Novitasari', '2006-02-16', 'lalita.narpati@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(567, '51422567', 'Nadine Nasyidah', '2002-11-16', 'purwanti.kanda@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(568, '51422568', 'Umi Yulianti', '2005-05-12', 'yessi.mulyani@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(569, '51422569', 'Aswani Wijayanti', '2004-05-14', 'lzulaika@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(570, '51422570', 'Darijan Sitorus', '2001-09-10', 'gprastuti@gmail.com', '4IA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(571, '51422571', 'Melinda Winarsih', '2006-06-18', 'lailasari.cengkir@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(572, '51422572', 'Puspa Riyanti', '2005-06-17', 'zusamah@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(573, '51422573', 'Ira Susanti', '2007-11-05', 'bakianto75@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(574, '51422574', 'Gaduh Permadi', '2001-05-04', 'nmandala@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(575, '51422575', 'Nrima Rahmawati', '2000-01-29', 'queen14@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(576, '51422576', 'Warji Nurdiyanti', '2004-08-29', 'fpradana@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(577, '51422577', 'Embuh Sihombing', '2006-11-13', 'umar.rajasa@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(578, '51422578', 'Warji Sudiati', '2000-06-28', 'tyolanda@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(579, '51422579', 'Winda Mahendra', '2007-02-22', 'umay.farida@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(580, '51422580', 'Winda Saptono', '2006-03-05', 'belinda13@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(581, '51422581', 'Oliva Kurniawan', '2005-05-22', 'kurniawan.zelda@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(582, '51422582', 'Cemani Palastri', '2001-04-09', 'rpurnawati@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(583, '51422583', 'Ratih Haryanti', '2007-08-29', 'gunarto.patricia@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(584, '51422584', 'Sari Megantara', '2005-03-16', 'irawan.raina@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(585, '51422585', 'Hasna Hakim', '2005-11-25', 'kasiyah40@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(586, '51422586', 'Raina Siregar', '2003-07-16', 'usuwarno@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(587, '51422587', 'Sakura Natsir', '2006-03-29', 'drajata@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(588, '51422588', 'Rika Wijayanti', '2004-01-22', 'keisha68@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(589, '51422589', 'Yuni Hakim', '2003-04-19', 'tari93@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(590, '51422590', 'Zaenab Hidayanto', '2004-01-02', 'padma.kuswandari@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(591, '51422591', 'Wulan Damanik', '2006-03-07', 'jail.dongoran@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(592, '51422592', 'Cengkir Kuswoyo', '2004-09-10', 'yosef53@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(593, '51422593', 'Mahfud Hasanah', '2002-02-11', 'elisa.suwarno@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(594, '51422594', 'Qori Prakasa', '2007-05-10', 'malika.andriani@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(595, '51422595', 'Mala Saragih', '2001-01-24', 'nuraini.maimunah@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(596, '51422596', 'Nadia Setiawan', '2006-01-08', 'prastuti.laras@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(597, '51422597', 'Salimah Suryono', '2003-08-29', 'waluyo.cawuk@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(598, '51422598', 'Muni Halimah', '2003-07-29', 'qyulianti@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(599, '51422599', 'Kurnia Saptono', '2001-04-30', 'fitria.januar@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(600, '51422600', 'Cecep Siregar', '2001-04-09', 'jessica.waluyo@gmail.com', '4IA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(601, '51422601', 'Raihan Santoso', '2007-07-09', 'fpudjiastuti@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(602, '51422602', 'Umi Rajata', '2001-08-17', 'kprayoga@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(603, '51422603', 'Irwan Rahimah', '2007-09-02', 'hpalastri@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(604, '51422604', 'Olivia Wahyudin', '2002-07-22', 'emil08@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(605, '51422605', 'Eka Maulana', '2006-09-23', 'zharyanto@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(606, '51422606', 'Samiah Hariyah', '2001-08-03', 'hartati.koko@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(607, '51422607', 'Enteng Rajasa', '2005-01-01', 'uastuti@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(608, '51422608', 'Hadi Ramadan', '2002-11-07', 'samiah.yulianti@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(609, '51422609', 'Dina Widiastuti', '2000-04-12', 'olivia15@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(610, '51422610', 'Jaya Rahimah', '2002-10-14', 'tania05@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(611, '51422611', 'Rachel Zulaika', '2002-09-09', 'fathonah.gunarto@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(612, '51422612', 'Dono Hariyah', '2001-04-15', 'legawa.farida@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(613, '51422613', 'Dewi Maryadi', '2006-10-30', 'saputra.raina@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(614, '51422614', 'Damu Handayani', '2002-07-17', 'fitriani56@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(615, '51422615', 'Reksa Waskita', '2001-06-19', 'mahesa98@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01');
INSERT INTO `npm_datasets` (`id`, `npm`, `nama`, `tanggal_lahir`, `email`, `kelas`, `periode`, `status`, `created_at`, `updated_at`) VALUES
(616, '51422616', 'Vero Samosir', '2006-07-03', 'farah68@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(617, '51422617', 'Catur Wijayanti', '2005-07-17', 'lpratama@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(618, '51422618', 'Reza Saputra', '2006-07-26', 'kurnia.suryono@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(619, '51422619', 'Sari Laksmiwati', '2007-05-07', 'siregar.silvia@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(620, '51422620', 'Artanto Wibowo', '2002-04-28', 'ymandala@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(621, '51422621', 'Natalia Sihombing', '2001-05-05', 'umustofa@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(622, '51422622', 'Kiandra Hutapea', '2004-08-29', 'cinthia.mulyani@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(623, '51422623', 'Tedi Lestari', '2003-04-07', 'rini.winarsih@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(624, '51422624', 'Dewi Simanjuntak', '2006-09-07', 'ythamrin@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(625, '51422625', 'Rika Safitri', '2006-10-08', 'mulyani.ida@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(626, '51422626', 'Fitriani Waskita', '2007-02-03', 'gpratama@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(627, '51422627', 'Unjani Setiawan', '2002-06-24', 'aryani.aris@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(628, '51422628', 'Karma Lazuardi', '2005-12-30', 'nnasyidah@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(629, '51422629', 'Bakiadi Lestari', '2006-08-27', 'leo.hakim@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(630, '51422630', 'Febi Rajata', '2007-12-06', 'yani.mandala@gmail.com', '4IA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(631, '51422631', 'Tania Marpaung', '2002-12-20', 'ithamrin@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(632, '51422632', 'Niyaga Anggraini', '2000-02-07', 'maryanto.puspasari@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(633, '51422633', 'Artanto Utama', '2005-12-03', 'darmana91@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(634, '51422634', 'Cawuk Pradipta', '2005-07-29', 'usyi.yuliarti@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(635, '51422635', 'Muhammad Utama', '2000-09-07', 'mayasari.padma@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(636, '51422636', 'Lanjar Prasetya', '2006-09-23', 'wirda34@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(637, '51422637', 'Enteng Wibisono', '2000-05-17', 'purnawati.warsita@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(638, '51422638', 'Jail Hidayat', '2001-12-11', 'wani11@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(639, '51422639', 'Farhunnisa Nurdiyanti', '2005-09-23', 'omar18@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(640, '51422640', 'Salimah Laksmiwati', '2005-10-23', 'daryani@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(641, '51422641', 'Karta Wijayanti', '2005-05-05', 'simbolon.restu@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(642, '51422642', 'Cager Pratama', '2007-01-11', 'mutia.lailasari@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(643, '51422643', 'Hari Hartati', '2006-08-03', 'rafi07@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(644, '51422644', 'Unggul Prastuti', '2005-03-01', 'unapitupulu@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(645, '51422645', 'Prasetyo Riyanti', '2005-12-15', 'mumpuni99@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(646, '51422646', 'Eka Fujiati', '2005-06-09', 'clara87@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(647, '51422647', 'Oskar Prasasta', '2004-09-10', 'wulan.winarno@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(648, '51422648', 'Gangsa Prasasta', '2006-03-18', 'opan72@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(649, '51422649', 'Shakila Usada', '2007-04-19', 'ayu62@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(650, '51422650', 'Empluk Lailasari', '2006-01-04', 'oni17@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(651, '51422651', 'Mahesa Yulianti', '2003-08-25', 'bpranowo@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(652, '51422652', 'Endra Lailasari', '2003-07-04', 'gamblang37@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(653, '51422653', 'Yuliana Zulkarnain', '2004-09-30', 'prabawa.uyainah@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(654, '51422654', 'Latika Wastuti', '2005-07-27', 'erik.anggraini@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(655, '51422655', 'Vera Rahmawati', '2007-06-21', 'susanti.rahmi@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(656, '51422656', 'Estiawan Hassanah', '2003-05-30', 'gandi.farida@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(657, '51422657', 'Hasna Simanjuntak', '2004-05-25', 'ihartati@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(658, '51422658', 'Dina Dabukke', '2003-11-10', 'zaenab11@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(659, '51422659', 'Zahra Hasanah', '2000-01-24', 'jutami@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(660, '51422660', 'Ihsan Tampubolon', '2004-01-23', 'msaputra@gmail.com', '4KA01', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(661, '51422661', 'Zelda Manullang', '2005-04-15', 'smandala@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(662, '51422662', 'Hani Nuraini', '2006-11-16', 'bancar.prayoga@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(663, '51422663', 'Warji Nuraini', '2001-11-11', 'lanang.widodo@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(664, '51422664', 'Tira Riyanti', '2003-08-11', 'kadir.farida@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(665, '51422665', 'Lutfan Sirait', '2000-03-16', 'dono74@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(666, '51422666', 'Maman Rahmawati', '2007-07-09', 'astuti.kusuma@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(667, '51422667', 'Novi Wastuti', '2004-07-29', 'rahmawati.salimah@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(668, '51422668', 'Laila Marbun', '2005-12-31', 'keisha34@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(669, '51422669', 'Purwanto Wahyudin', '2002-01-01', 'yono.anggraini@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(670, '51422670', 'Joko Wasita', '2007-11-08', 'yunita.nugroho@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(671, '51422671', 'Surya Irawan', '2000-10-12', 'julia08@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(672, '51422672', 'Paulin Wacana', '2000-01-06', 'cwaluyo@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(673, '51422673', 'Artanto Marpaung', '2007-01-23', 'gunawan.cemeti@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(674, '51422674', 'Pangeran Nugroho', '2002-07-14', 'fhalimah@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(675, '51422675', 'Eli Saptono', '2004-06-05', 'susanti.eva@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(676, '51422676', 'Padma Sinaga', '2001-08-26', 'megantara.janet@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(677, '51422677', 'Nilam Latupono', '2004-03-22', 'agustina.tania@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(678, '51422678', 'Hasna Iswahyudi', '2005-09-02', 'citra.wahyudin@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(679, '51422679', 'Latika Widiastuti', '2003-08-14', 'giswahyudi@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(680, '51422680', 'Gangsar Hasanah', '2006-05-30', 'vhidayanto@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(681, '51422681', 'Kalim Rahimah', '2000-07-27', 'fsetiawan@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(682, '51422682', 'Nova Latupono', '2001-11-14', 'umay.mangunsong@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(683, '51422683', 'Ellis Wastuti', '2003-07-30', 'dartono.yuliarti@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(684, '51422684', 'Vicky Zulkarnain', '2007-12-19', 'winarsih.farah@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(685, '51422685', 'Wani Prasetya', '2007-09-11', 'julia03@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(686, '51422686', 'Balamantri Hassanah', '2002-03-09', 'anggraini.darmaji@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(687, '51422687', 'Suci Laksmiwati', '2002-09-02', 'prayoga43@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(688, '51422688', 'Rendy Purnawati', '2004-02-09', 'xpratama@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(689, '51422689', 'Rahayu Mandala', '2006-01-28', 'dian.tarihoran@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(690, '51422690', 'Elisa Hasanah', '2000-11-19', 'apalastri@gmail.com', '4KA02', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(691, '51422691', 'Salsabila Riyanti', '2003-03-31', 'dina70@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(692, '51422692', 'Ghaliyati Sihombing', '2005-04-17', 'cakrabirawa55@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(693, '51422693', 'Faizah Yulianti', '2000-05-12', 'susanti.hairyanto@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(694, '51422694', 'Kayun Wasita', '2004-10-26', 'pranowo.ellis@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(695, '51422695', 'Gandewa Usada', '2007-01-01', 'cpadmasari@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(696, '51422696', 'Gara Maryadi', '2003-11-17', 'suartini.zelda@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(697, '51422697', 'Hendri Sudiati', '2001-03-20', 'palastri.vera@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(698, '51422698', 'Elvina Winarno', '2003-06-15', 'lidya.laksita@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(699, '51422699', 'Vega Susanti', '2007-05-02', 'xsamosir@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(700, '51422700', 'Raina Jailani', '2001-06-05', 'kartika.wasita@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:01'),
(701, '51422701', 'Nugraha Pranowo', '2002-01-20', 'catur76@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(702, '51422702', 'Kasiyah Maheswara', '2001-09-16', 'virman28@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(703, '51422703', 'Balamantri Saefullah', '2004-08-19', 'epratama@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(704, '51422704', 'Queen Saptono', '2005-08-11', 'ina07@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(705, '51422705', 'Teddy Usada', '2003-10-11', 'ewahyuni@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(706, '51422706', 'Gangsar Padmasari', '2007-07-15', 'lamar.halimah@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(707, '51422707', 'Kamal Pangestu', '2004-11-18', 'ani38@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(708, '51422708', 'Tari Samosir', '2004-04-23', 'dipa83@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(709, '51422709', 'Nova Anggraini', '2005-04-25', 'esitompul@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(710, '51422710', 'Ida Rahmawati', '2007-12-28', 'ksaragih@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(711, '51422711', 'Asirwada Narpati', '2005-09-07', 'artawan87@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(712, '51422712', 'Mila Suryatmi', '2002-03-11', 'margana.ramadan@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(713, '51422713', 'Lanang Wibisono', '2005-11-22', 'darsirah.wulandari@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(714, '51422714', 'Vino Winarsih', '2006-04-09', 'criyanti@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(715, '51422715', 'Aditya Nainggolan', '2004-04-07', 'malika75@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(716, '51422716', 'Hilda Marpaung', '2004-09-22', 'mahmud26@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(717, '51422717', 'Luis Ardianto', '2005-05-22', 'salwa.nainggolan@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(718, '51422718', 'Jinawi Rajasa', '2006-09-16', 'raihan.ardianto@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(719, '51422719', 'Bagya Melani', '2005-06-21', 'respati.mansur@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02'),
(720, '51422720', 'Eman Sihombing', '2003-03-04', 'vivi82@gmail.com', '4KA03', '2024/2025', 'Belum Registrasi', '2026-07-10 02:58:20', '2026-07-14 14:48:02');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pertemuan`
--

CREATE TABLE `pertemuan` (
  `id` bigint UNSIGNED NOT NULL,
  `matakuliah_id` bigint UNSIGNED NOT NULL,
  `judul` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `tanggal` date NOT NULL,
  `jam_mulai` time NOT NULL,
  `jam_selesai` time NOT NULL,
  `absensi_dibuka` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `pertemuan`
--

INSERT INTO `pertemuan` (`id`, `matakuliah_id`, `judul`, `tanggal`, `jam_mulai`, `jam_selesai`, `absensi_dibuka`, `created_at`, `updated_at`) VALUES
(15, 17, 'PERTEMUAN 1', '2026-06-26', '11:21:00', '13:00:00', 0, '2026-06-26 04:21:27', '2026-06-26 04:21:27'),
(16, 17, 'PERTEMUAN 2', '2026-06-26', '11:32:00', '12:00:00', 0, '2026-06-26 04:33:30', '2026-06-26 04:33:30'),
(20, 17, 'PERTEMUAN 3', '2026-07-02', '01:09:00', '02:00:00', 0, '2026-07-01 18:08:51', '2026-07-01 18:08:51'),
(21, 17, 'PERTEMUAN 4', '2026-07-02', '23:25:00', '23:59:00', 0, '2026-07-02 16:24:24', '2026-07-02 16:24:24'),
(22, 17, 'PERTEMUAN 5', '2026-07-02', '23:38:00', '23:59:00', 0, '2026-07-02 16:38:08', '2026-07-02 16:38:08'),
(23, 17, 'PERTEMUAN 6', '2026-07-03', '01:14:00', '01:30:00', 0, '2026-07-02 18:13:19', '2026-07-02 18:13:19'),
(24, 17, 'PERTEMUAN 7', '2026-07-03', '11:10:00', '11:30:00', 0, '2026-07-03 04:09:59', '2026-07-03 04:09:59'),
(25, 17, 'PERTEMUAN 8', '2026-07-10', '10:05:00', '23:00:00', 0, '2026-07-10 03:04:47', '2026-07-10 03:04:47'),
(26, 17, 'PERTEMUAN 9', '2026-07-14', '21:40:00', '23:00:00', 0, '2026-07-14 14:40:04', '2026-07-14 14:40:04'),
(27, 26, 'PERTEMUAN 1', '2026-07-14', '09:51:00', '23:00:00', 0, '2026-07-14 14:50:37', '2026-07-14 14:50:37'),
(28, 26, 'PERTEMUAN 2', '2026-07-14', '09:51:00', '23:00:00', 0, '2026-07-14 14:50:58', '2026-07-14 14:50:58'),
(29, 26, 'PERTEMUAN 3', '2026-07-14', '09:51:00', '23:00:00', 0, '2026-07-14 14:51:17', '2026-07-14 14:51:17');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `payload` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('7riS5vRo3qf6vHB1hUpnD0Nmvp9Zfk9M1IelkYUh', 9, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJ2QWQyakdheFNMNVlDd0ZYUmVrUzZCWHJSS0VHM2FGaVV0YUU4TlZ3IiwidXJsIjpbXSwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwXC9hZG1pblwvbWFzdGVyXC9tYWhhc2lzd2EiLCJyb3V0ZSI6ImFkbWluLm1hc3RlcnMubWFoYXNpc3dhIn0sIl9mbGFzaCI6eyJvbGQiOltdLCJuZXciOltdfSwibG9naW5fd2ViXzU5YmEzNmFkZGMyYjJmOTQwMTU4MGYwMTRjN2Y1OGVhNGUzMDk4OWQiOjl9', 1785436255),
('J0CzOtOEycNdU4lSFnh1dEAFNNTIO9eOuDV4YT61', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJ0Z2J2c2pCcDF4NEVPbnpkSEVra0lvTnp4WnBXRTRpYThRdm11WFFrIiwiX3ByZXZpb3VzIjp7InVybCI6Imh0dHA6XC9cLzEyNy4wLjAuMTo4MDAwIiwicm91dGUiOm51bGx9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX19', 1785989438),
('kzVfNYY9CzFSwIqoCzS5DRuhURHPeM1vTBlqjILp', NULL, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/151.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJMbEdvQnBqZWFUdUVibWlsbTVLbkladzVkUERRQ0VTSENzWUdoRUswIiwidXJsIjp7ImludGVuZGVkIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL2FkbWluXC9tYXN0ZXJcL21haGFzaXN3YSJ9LCJfcHJldmlvdXMiOnsidXJsIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL3JlZ2lzdGVyIiwicm91dGUiOiJyZWdpc3RlciJ9LCJfZmxhc2giOnsib2xkIjpbXSwibmV3IjpbXX19', 1785694855),
('OvTx7x0eUjG8HonshDlrlxZGFZd9oN5YpSS3Eme4', 9, '127.0.0.1', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Safari/537.36', 'eyJfdG9rZW4iOiJON2o3cnZEUXUzQmZ1SU1QYU1EWlQ4U3NJSGFWU1FvZjdhcWRaZzNXIiwiX2ZsYXNoIjp7Im9sZCI6W10sIm5ldyI6W119LCJfcHJldmlvdXMiOnsidXJsIjoiaHR0cDpcL1wvMTI3LjAuMC4xOjgwMDBcL2FkbWluXC9kYXNoYm9hcmQiLCJyb3V0ZSI6ImFkbWluLmRhc2hib2FyZCJ9LCJsb2dpbl93ZWJfNTliYTM2YWRkYzJiMmY5NDAxNTgwZjAxNGM3ZjU4ZWE0ZTMwOTg5ZCI6OX0=', 1785418079);

-- --------------------------------------------------------

--
-- Table structure for table `tugas`
--

CREATE TABLE `tugas` (
  `id` bigint UNSIGNED NOT NULL,
  `pertemuan_id` bigint UNSIGNED NOT NULL,
  `materi_id` bigint UNSIGNED DEFAULT NULL,
  `judul` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ringkasan_dosen` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `reference_embedding` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci,
  `deadline` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `tugas`
--

INSERT INTO `tugas` (`id`, `pertemuan_id`, `materi_id`, `judul`, `ringkasan_dosen`, `reference_embedding`, `deadline`, `created_at`, `updated_at`) VALUES
(13, 15, 16, 'TUGAS 1', NULL, NULL, '2026-06-27', '2026-06-26 04:28:42', '2026-07-07 11:12:39'),
(14, 16, 17, 'TUGAS 1', NULL, NULL, '2026-06-26', '2026-06-26 04:39:30', '2026-07-07 11:12:39'),
(16, 20, 19, 'TUGAS 1', NULL, NULL, '2026-07-03', '2026-07-01 18:09:55', '2026-07-07 11:12:39'),
(17, 21, 20, 'TUGAS 1', NULL, NULL, '2026-07-03', '2026-07-02 16:25:16', '2026-07-07 11:12:39'),
(18, 22, 21, 'TUGAS 1', NULL, NULL, '2026-07-03', '2026-07-02 16:38:37', '2026-07-07 11:12:39'),
(20, 23, 22, 'TUGAS 1', NULL, NULL, '2026-07-04', '2026-07-03 03:51:26', '2026-07-07 11:12:39'),
(21, 23, 22, 'TUGAS 2', NULL, NULL, '2026-07-04', '2026-07-03 04:16:25', '2026-07-07 11:12:39'),
(26, 25, 29, 'TUGAS 5', NULL, NULL, '2026-07-11', '2026-07-10 09:51:15', '2026-07-14 15:05:02'),
(27, 26, 30, 'TUGAS 1', NULL, NULL, '2026-07-31', '2026-07-14 14:41:16', '2026-07-14 14:41:16'),
(29, 29, 32, 'TUGAS 1', NULL, NULL, '2026-07-31', '2026-07-14 15:27:29', '2026-07-14 15:27:29');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `npm` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nidn` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `kelas` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `periode` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `role` enum('admin','dosen','mahasiswa') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'mahasiswa'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `npm`, `nidn`, `kelas`, `periode`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`, `role`) VALUES
(9, 'Admin', 'admin@campus.test', NULL, NULL, NULL, NULL, NULL, '$2y$12$AhK31ufms6HRgutuhvdn6OLaTIQvkQI8XnTNViPz8W50DsVoyovUu', 'xq5eTEfOfZtiS4JixLeOODygZzcL2rk4BH5SsGEy8yb53ugDNUhkmihAPi5a', '2026-06-09 07:40:19', '2026-07-09 18:54:41', 'admin'),
(22, 'Jarwi Winarno', 'gasti.mustofa@gmail.com', '51422001', NULL, '1IA01', '2024/2025', NULL, '$2y$12$0t0qm3olXDqWUWXDTVGMGucEpFLr/Sq2E8ya8Vb6EbCWgLSRDdt/S', NULL, '2026-06-22 16:29:24', '2026-07-14 14:48:02', 'mahasiswa'),
(24, 'Dr. Hendra Saputra, S.Kom., M.T', 'hendra.saputra@kampus.ac.id', NULL, '0410118501', NULL, NULL, NULL, '$2y$12$X4RP5MNhEGl6Ycpmweucvu0h/3cgV3m.a.YHgGXR5Tr773RPFxxWy', NULL, '2026-06-26 03:56:40', '2026-06-26 03:56:40', 'dosen'),
(29, 'Titin Mandala', 'hassanah.gasti@gmail.com', '51422002', NULL, '1IA01', '2024/2025', NULL, '$2y$12$/F9JW/fV.JGi9r6dhsH67.7QI9qH1EFFHPth2hngTXGYhytKcxlqC', NULL, '2026-07-10 02:59:24', '2026-07-14 14:48:02', 'mahasiswa'),
(30, 'Ulya Rajata', 'padmi56@gmail.com', '51422003', NULL, '1IA01', '2024/2025', NULL, '$2y$12$ULcTK8CAlu0IKfJ.ez5bye3pCQBBznOnu/.LVOpjFKijfFA2Pri7K', NULL, '2026-07-10 02:59:24', '2026-07-14 14:48:02', 'mahasiswa'),
(31, 'Mustofa Hardiansyah', 'utami.hani@gmail.com', '51422004', NULL, '1IA01', '2024/2025', NULL, '$2y$12$7ic3vgQCJ/G.qnARLuH1ROqp099iCWnvJxx066B8OsX0zfwzgSEIG', NULL, '2026-07-10 02:59:24', '2026-07-14 14:48:02', 'mahasiswa'),
(32, 'Titi Permadi', 'heru81@gmail.com', '51422005', NULL, '1IA01', '2024/2025', NULL, '$2y$12$UgZ.dVrcvkb7x56Ft/Jejuf5Ffjou6BHK4L2LmI40/i5a5y1ygdpG', NULL, '2026-07-10 02:59:25', '2026-07-14 14:48:02', 'mahasiswa'),
(33, 'Puti Anggraini', 'zyulianti@gmail.com', '51422006', NULL, '1IA01', '2024/2025', NULL, '$2y$12$DOhM5k7ausT59bU5pwyNP.klgw2DNpd0bQVgVuivYNyEGppoPnsXm', NULL, '2026-07-10 02:59:25', '2026-07-14 14:48:02', 'mahasiswa'),
(34, 'Puti Saragih', 'mustofa.gamblang@gmail.com', '51422007', NULL, '1IA01', '2024/2025', NULL, '$2y$12$.9u82LpSRCsk9dGehi7CTOyKOO0WcTY3J5WvnMZomRuwTMyeFFxP.', NULL, '2026-07-10 02:59:25', '2026-07-14 14:48:02', 'mahasiswa'),
(35, 'Jamil Anggriawan', 'koktaviani@gmail.com', '51422008', NULL, '1IA01', '2024/2025', NULL, '$2y$12$Js/lSQSx1BR5WF0PjlKK4uN6md7HYWGuFthmLTvw/TtKroDj7JaE2', NULL, '2026-07-10 02:59:26', '2026-07-14 14:48:02', 'mahasiswa'),
(36, 'Hamzah Uyainah', 'iusamah@gmail.com', '51422009', NULL, '1IA01', '2024/2025', NULL, '$2y$12$93/stQiCeQ462pPna1IR8uJFfR4NijJ/Glu650tj6Ylbx1nKaveKe', NULL, '2026-07-10 02:59:26', '2026-07-14 14:48:02', 'mahasiswa'),
(37, 'Cornelia Damanik', 'bpertiwi@gmail.com', '51422010', NULL, '1IA01', '2024/2025', NULL, '$2y$12$lDoS9WqT7OxZGOVv3KTCK.Enmr9M9CVIdiLMQpn1GOSfJEjg1hByW', NULL, '2026-07-10 02:59:26', '2026-07-14 14:48:02', 'mahasiswa'),
(38, 'Rina Kusumawati, S.T., M.Kom.', 'rina.kusumawati@kampus.ac.id', NULL, '0412128602', NULL, NULL, NULL, '$2y$12$Fmt5gJ7/CofGqMkUkxiFBeBVxagKnt2KphY/11uLh75sSq.AQqQLC', NULL, '2026-07-10 03:00:19', '2026-07-10 03:00:19', 'dosen'),
(39, 'Prof. Dr. Budi Hartono, M.Sc.', 'budi.hartono@kampus.ac.id', NULL, '0415038703', NULL, NULL, NULL, '$2y$12$AmPmXKqQ1QpU9NrCNRp23euBDZmuP825sVbOqbC78MaqKER2Me8Em', NULL, '2026-07-10 03:00:19', '2026-07-10 03:00:19', 'dosen'),
(40, 'Anita Wulandari, S.Kom., M.IT.', 'anita.wulandari@kampus.ac.id', NULL, '0418048804', NULL, NULL, NULL, '$2y$12$T6ZI7sl7DAYt7PU9H8mH2.O4sKV.58SZrMAFW/qlH75iDzHgQKikG', NULL, '2026-07-10 03:00:19', '2026-07-10 03:00:19', 'dosen'),
(41, 'Dr. Fajar Nugroho, S.T., M.Eng.', 'fajar.nugroho@kampus.ac.id', NULL, '0420058905', NULL, NULL, NULL, '$2y$12$G5RZ/Se2ckj.t5N3/znVxejO3/obJ6tr0berpQIzIV0nt8QJIEADO', NULL, '2026-07-10 03:00:20', '2026-07-10 03:00:20', 'dosen'),
(42, 'Diana Lestari, S.Si., M.Kom.', 'diana.lestari@kampus.ac.id', NULL, '0422069006', NULL, NULL, NULL, '$2y$12$YrN/mZ/IScaH7vEzeazyE.54D9EWqaJzCAoNwBtwH3RDACEoteJO6', NULL, '2026-07-10 03:00:20', '2026-07-10 03:00:20', 'dosen'),
(43, 'Reza Fahlevi, S.T., M.Cs.', 'reza.fahlevi@kampus.ac.id', NULL, '0425079107', NULL, NULL, NULL, '$2y$12$Zk8ttC6WRaztdcSoeMq96uNz/85nbvWb7Jjz5dFp0HCJVTpNjhGS6', NULL, '2026-07-10 03:00:20', '2026-07-10 03:00:20', 'dosen'),
(44, 'Siti Nurhaliza, S.Kom., M.T.', 'siti.nurhaliza@kampus.ac.id', NULL, '0428089208', NULL, NULL, NULL, '$2y$12$DnmdwSgBo.ajAOdlaLgY9OE3.D/SOblNbGzoR.OKjnGHf6mdVl0ha', NULL, '2026-07-10 03:00:20', '2026-07-10 03:00:20', 'dosen'),
(45, 'Dedi Syahputra, S.T., M.Kom.', 'dedi.syahputra@kampus.ac.id', NULL, '0430099309', NULL, NULL, NULL, '$2y$12$61ynV2VSBtNlCO0JHOzHXermOJq/mzh9OHqxN7IrRK6yNBWZUxnky', NULL, '2026-07-10 03:00:21', '2026-07-10 03:00:21', 'dosen'),
(46, 'Maya Anggraini, S.Kom., Ph.D.', 'maya.anggraini@kampus.ac.id', NULL, '0401109410', NULL, NULL, NULL, '$2y$12$XOozE3IDis95zlujTmhm2uyyvULmE7vI6n7kJznOjeq2/woWEUYfG', NULL, '2026-07-10 03:00:21', '2026-07-10 03:00:21', 'dosen');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `absensi`
--
ALTER TABLE `absensi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `absensi_pertemuan_id_foreign` (`pertemuan_id`),
  ADD KEY `absensi_mahasiswa_id_foreign` (`mahasiswa_id`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `dosen_masters`
--
ALTER TABLE `dosen_masters`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `dosen_masters_nidn_unique` (`nidn`);

--
-- Indexes for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `enrollments_matakuliah_id_foreign` (`matakuliah_id`),
  ADD KEY `enrollments_mahasiswa_id_foreign` (`mahasiswa_id`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jawaban`
--
ALTER TABLE `jawaban`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jawaban_tugas_id_foreign` (`tugas_id`),
  ADD KEY `jawaban_mahasiswa_id_foreign` (`mahasiswa_id`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `kelas_masters`
--
ALTER TABLE `kelas_masters`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kelas_masters_nama_unique` (`nama`);

--
-- Indexes for table `matakuliah`
--
ALTER TABLE `matakuliah`
  ADD PRIMARY KEY (`id`),
  ADD KEY `matakuliah_dosen_id_foreign` (`dosen_id`);

--
-- Indexes for table `matakuliah_masters`
--
ALTER TABLE `matakuliah_masters`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `matakuliah_masters_nama_matkul_unique` (`nama_matkul`),
  ADD UNIQUE KEY `matakuliah_masters_kode_matkul_unique` (`kode_matkul`);

--
-- Indexes for table `materi`
--
ALTER TABLE `materi`
  ADD PRIMARY KEY (`id`),
  ADD KEY `materi_pertemuan_id_foreign` (`pertemuan_id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `npm_datasets`
--
ALTER TABLE `npm_datasets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `npm_datasets_npm_unique` (`npm`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `pertemuan`
--
ALTER TABLE `pertemuan`
  ADD PRIMARY KEY (`id`),
  ADD KEY `pertemuan_matakuliah_id_foreign` (`matakuliah_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `tugas`
--
ALTER TABLE `tugas`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tugas_pertemuan_id_foreign` (`pertemuan_id`),
  ADD KEY `tugas_materi_id_foreign` (`materi_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD UNIQUE KEY `users_npm_unique` (`npm`),
  ADD UNIQUE KEY `users_nidn_unique` (`nidn`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `absensi`
--
ALTER TABLE `absensi`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `dosen_masters`
--
ALTER TABLE `dosen_masters`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `enrollments`
--
ALTER TABLE `enrollments`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jawaban`
--
ALTER TABLE `jawaban`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `kelas_masters`
--
ALTER TABLE `kelas_masters`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `matakuliah`
--
ALTER TABLE `matakuliah`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `matakuliah_masters`
--
ALTER TABLE `matakuliah_masters`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `materi`
--
ALTER TABLE `materi`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=33;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `npm_datasets`
--
ALTER TABLE `npm_datasets`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=721;

--
-- AUTO_INCREMENT for table `pertemuan`
--
ALTER TABLE `pertemuan`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `tugas`
--
ALTER TABLE `tugas`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=47;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `absensi`
--
ALTER TABLE `absensi`
  ADD CONSTRAINT `absensi_mahasiswa_id_foreign` FOREIGN KEY (`mahasiswa_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `absensi_pertemuan_id_foreign` FOREIGN KEY (`pertemuan_id`) REFERENCES `pertemuan` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `enrollments`
--
ALTER TABLE `enrollments`
  ADD CONSTRAINT `enrollments_mahasiswa_id_foreign` FOREIGN KEY (`mahasiswa_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `enrollments_matakuliah_id_foreign` FOREIGN KEY (`matakuliah_id`) REFERENCES `matakuliah` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `jawaban`
--
ALTER TABLE `jawaban`
  ADD CONSTRAINT `jawaban_mahasiswa_id_foreign` FOREIGN KEY (`mahasiswa_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `jawaban_tugas_id_foreign` FOREIGN KEY (`tugas_id`) REFERENCES `tugas` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `matakuliah`
--
ALTER TABLE `matakuliah`
  ADD CONSTRAINT `matakuliah_dosen_id_foreign` FOREIGN KEY (`dosen_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `materi`
--
ALTER TABLE `materi`
  ADD CONSTRAINT `materi_pertemuan_id_foreign` FOREIGN KEY (`pertemuan_id`) REFERENCES `pertemuan` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `pertemuan`
--
ALTER TABLE `pertemuan`
  ADD CONSTRAINT `pertemuan_matakuliah_id_foreign` FOREIGN KEY (`matakuliah_id`) REFERENCES `matakuliah` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `tugas`
--
ALTER TABLE `tugas`
  ADD CONSTRAINT `tugas_materi_id_foreign` FOREIGN KEY (`materi_id`) REFERENCES `materi` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `tugas_pertemuan_id_foreign` FOREIGN KEY (`pertemuan_id`) REFERENCES `pertemuan` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

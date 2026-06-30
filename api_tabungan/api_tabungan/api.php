<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

$host = 'localhost';
$port = '3306';
$user = 'root';
$pass = '';
$dbname = 'db_tabungan';

try {
    $pdo = new PDO("mysql:host=$host;port=$port;charset=utf8", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    $pdo->exec("CREATE DATABASE IF NOT EXISTS $dbname");
    $pdo->exec("USE $dbname");
    
    // ============================================================
    // FIX: TABEL PAKAI INT BUKAN VARCHAR!
    // ============================================================
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS users (
            id INT AUTO_INCREMENT PRIMARY KEY,
            username VARCHAR(50) UNIQUE NOT NULL,
            password VARCHAR(255) NOT NULL
        )
    ");
    
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS tabungan (
            id INT AUTO_INCREMENT PRIMARY KEY,
            nominal INT NOT NULL,  -- <-- PAKAI INT!
            kategori VARCHAR(20) NOT NULL,
            tanggal DATETIME NOT NULL,
            userId INT NOT NULL,
            FOREIGN KEY (userId) REFERENCES users(id) ON DELETE CASCADE
        )
    ");
    
    $stmt = $pdo->prepare("SELECT id FROM users WHERE username = 'admin'");
    $stmt->execute();
    if ($stmt->rowCount() == 0) {
        $pdo->exec("INSERT INTO users (username, password) VALUES ('admin', 'admin123')");
    }
    
} catch (PDOException $e) {
    echo json_encode([
        'status' => 'error',
        'message' => 'DB Error: ' . $e->getMessage()
    ]);
    exit();
}

$method = $_SERVER['REQUEST_METHOD'];
$input = json_decode(file_get_contents('php://input'), true);

function response($status, $message, $data = null) {
    echo json_encode(['status' => $status, 'message' => $message, 'data' => $data]);
    exit;
}

// ACTION HANDLER
if (isset($_GET['action'])) {
    $action = $_GET['action'];
    
    if ($action == 'register' && $method == 'POST') {
        $username = $input['username'] ?? '';
        $password = $input['password'] ?? '';
        
        if (empty($username) || empty($password)) {
            response('error', 'Username dan password harus diisi!');
        }
        
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ?");
        $stmt->execute([$username]);
        if ($stmt->rowCount() > 0) {
            response('error', 'Username sudah digunakan!');
        }
        
        $stmt = $pdo->prepare("INSERT INTO users (username, password) VALUES (?, ?)");
        if ($stmt->execute([$username, $password])) {
            response('sukses', 'Registrasi berhasil!');
        } else {
            response('error', 'Gagal registrasi!');
        }
    }
    
    if ($action == 'login' && $method == 'POST') {
        $username = $input['username'] ?? '';
        $password = $input['password'] ?? '';
        
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ? AND password = ?");
        $stmt->execute([$username, $password]);
        if ($stmt->rowCount() > 0) {
            response('sukses', 'Login berhasil!');
        } else {
            response('error', 'Username atau password salah!');
        }
    }
    
    if ($action == 'getUserId' && $method == 'GET') {
        $username = $_GET['username'] ?? '';
        $stmt = $pdo->prepare("SELECT id FROM users WHERE username = ?");
        $stmt->execute([$username]);
        if ($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            response('sukses', 'User ditemukan', ['userId' => intval($row['id'])]);
        } else {
            response('error', 'User tidak ditemukan');
        }
    }
    
    response('error', 'Action tidak dikenali!');
}

// CRUD TABUNGAN
switch ($method) {
    case 'GET':
        if (isset($_GET['userId'])) {
            $userId = intval($_GET['userId']);
            $stmt = $pdo->prepare("SELECT * FROM tabungan WHERE userId = ? ORDER BY id DESC");
            $stmt->execute([$userId]);
            $data = $stmt->fetchAll(PDO::FETCH_ASSOC);
            response('sukses', 'Data berhasil diambil', $data);
        } else {
            response('error', 'Parameter userId diperlukan!');
        }
        break;

    case 'POST':
        if (isset($input['nominal']) && isset($input['kategori']) && isset($input['userId'])) {
            // ============================================================
            // FIX: PASTIKAN NOMINAL ADALAH INTEGER!
            // ============================================================
            $nominal = intval($input['nominal']);
            $kategori = $input['kategori'];
            $userId = intval($input['userId']);
            $tanggal = date('Y-m-d H:i:s');

            $stmt = $pdo->prepare("
                INSERT INTO tabungan (nominal, kategori, tanggal, userId) 
                VALUES (?, ?, ?, ?)
            ");
            if ($stmt->execute([$nominal, $kategori, $tanggal, $userId])) {
                response('sukses', 'Data berhasil ditambahkan', ['id' => $pdo->lastInsertId()]);
            } else {
                response('error', 'Gagal menambahkan data!');
            }
        } else {
            response('error', 'Parameter tidak lengkap! (nominal, kategori, userId)');
        }
        break;

    case 'PUT':
        if (isset($input['id']) && isset($input['nominal']) && isset($input['kategori'])) {
            $id = intval($input['id']);
            $nominal = intval($input['nominal']);
            $kategori = $input['kategori'];
            $tanggal = date('Y-m-d H:i:s');

            $stmt = $pdo->prepare("
                UPDATE tabungan SET nominal = ?, kategori = ?, tanggal = ? WHERE id = ?
            ");
            if ($stmt->execute([$nominal, $kategori, $tanggal, $id])) {
                response('sukses', 'Data berhasil diupdate');
            } else {
                response('error', 'Gagal update data!');
            }
        } else {
            response('error', 'Parameter tidak lengkap! (id, nominal, kategori)');
        }
        break;

    case 'DELETE':
        if (isset($_GET['id'])) {
            $id = intval($_GET['id']);
            $stmt = $pdo->prepare("DELETE FROM tabungan WHERE id = ?");
            if ($stmt->execute([$id])) {
                response('sukses', 'Data berhasil dihapus');
            } else {
                response('error', 'Gagal hapus data!');
            }
        } else {
            response('error', 'Parameter id tidak ditemukan!');
        }
        break;

    default:
        response('error', 'Method tidak didukung!');
        break;
}
?>
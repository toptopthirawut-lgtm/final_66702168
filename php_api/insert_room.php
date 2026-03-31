<?php
include 'condb.php';

header('Content-Type: application/json');

$eq_name = $_POST['eq_name'];
$num = $_POST['num'];
$detail = $_POST['detail'];



$imageName = "";

if (isset($_FILES['image'])) {

    $targetDir = "images/";   // ✅ โฟลเดอร์เก็บรูป
    $imageName = time() . "_" . basename($_FILES["image"]["name"]);
    $targetFile = $targetDir . $imageName;

    if (!move_uploaded_file($_FILES["image"]["tmp_name"], $targetFile)) {
        echo json_encode([
            "success" => false,
            "error" => "Upload image failed"
        ]);
        exit;
    }
}

////////////////////////////////////////////////////////////
// ✅ Insert DB
////////////////////////////////////////////////////////////

try {

    $stmt = $conn->prepare("
        INSERT INTO equipment (eq_name, num, detail, image)
        VALUES (:eq_name, :num, :detail, :image)
    ");

    $stmt->bindParam(":eq_name", $eq_name);
    $stmt->bindParam(":detanumil", $num);
    $stmt->bindParam(":detail", $detail);
    $stmt->bindParam(":image", $imageName);

    if ($stmt->execute()) {
        echo json_encode(["success" => true]);
    } else {
        echo json_encode(["success" => false]);
    }

} catch (PDOException $e) {
    echo json_encode([
        "success" => false,
        "error" => $e->getMessage()
    ]);
}

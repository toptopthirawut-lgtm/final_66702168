<?php

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *"); // เพิ่มเพื่อให้ Flutter เรียกใช้งานได้ไม่มีปัญหาเรื่อง CORS

include "condb.php";

try {

    // ตรวจสอบว่ามี room_id ส่งมาหรือไม่ (id ของอุปกรณ์ในตาราง equipment)
    if(isset($_GET['room_id'])){

        $room_id = $_GET['room_id'];

        $sql = "SELECT 
                    b.id,
                    r.eq_name, 
                    r.image,
                    b.booking_date,
                    b.start_time,
                    b.end_time,
                    b.user_name
                FROM bookings b
                JOIN equipment r ON b.room_id = r.id 
                WHERE b.room_id = ?
                AND b.booking_date >= CURDATE()
                ORDER BY b.booking_date ASC";

        $stmt = $conn->prepare($sql);
        $stmt->execute([$room_id]);

    } else {

        // ดึงข้อมูลการจอง/ยืม ทั้งหมด
        $sql = "SELECT 
                    b.id,
                    r.eq_name, 
                    r.image,
                    b.booking_date,
                    b.start_time,
                    b.end_time,
                    b.user_name
                FROM bookings b
                JOIN equipment r ON b.room_id = r.id 
                WHERE b.booking_date >= CURDATE()
                ORDER BY b.booking_date ASC";

        $stmt = $conn->query($sql);
    }

    $result = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode($result);

} catch (PDOException $e) {
    echo json_encode(["status" => "error", "message" => $e->getMessage()]);
}

?>
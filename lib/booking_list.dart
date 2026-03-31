import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

// ✅ ปรับ URL ให้ตรงกับโปรเจกต์ของคุณ
const String baseUrl = "http://localhost/final_66702168/php_api/";
const String imageUrl = "http://localhost/final_66702168/php_api/images/";

class BookingList extends StatefulWidget {
  final int? roomId;

  const BookingList({super.key, this.roomId});

  @override
  State<BookingList> createState() => _BookingListState();
}

class _BookingListState extends State<BookingList> {
  List bookings = [];

  @override
  void initState() {
    super.initState();
    fetchBookings();
  }

  ////////////////////////////////////////////////////////////
  // FETCH BOOKINGS
  ////////////////////////////////////////////////////////////

  Future fetchBookings() async {
    String url;
    // ใช้ eq_id แทน room_id ตามโครงสร้างอุปกรณ์
    if (widget.roomId != null) {
      url = "${baseUrl}get_bookings.php?eq_id=${widget.roomId}";
    } else {
      url = "${baseUrl}get_bookings.php";
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        setState(() {
          bookings = json.decode(response.body);
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE), // ✅ พื้นหลังแดงอ่อน
      appBar: AppBar(
        title: const Text("ประวัติการยืมอุปกรณ์", 
          style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[700], // ✅ AppBar สีแดง
        foregroundColor: Colors.white,
      ),
      body: bookings.isEmpty
          ? const Center(
              child: Text("ไม่มีข้อมูลการยืม", 
                style: TextStyle(fontSize: 18, color: Colors.red)))
          : ListView.builder(
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final b = bookings[index];

                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  elevation: 3,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        "$imageUrl${b['image'] ?? ''}",
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => 
                            const Icon(Icons.inventory, color: Colors.red, size: 40),
                      ),
                    ),
                    title: Text(
                      b['eq_name'] ?? "ไม่ระบุชื่ออุปกรณ์", // ✅ แก้เป็น eq_name
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.red, // ✅ หัวข้อสีแดง
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 5),
                        Text("ผู้ยืม: ${b['user_name'] ?? 'ไม่ระบุ'}", 
                          style: const TextStyle(fontWeight: FontWeight.w500)),
                        Text("วันที่ยืม: ${b['booking_date']}"),
                        Text("เวลา: ${b['start_time']} - ${b['end_time']}",
                          style: TextStyle(color: Colors.grey[700])),
                      ],
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}

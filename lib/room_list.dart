import 'package:flutter/material.dart';
// ใช้ Relative Import เพื่อป้องกันปัญหาชื่อ Package ไม่ตรง
import 'Home_page.dart'; 
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'booking_page.dart';
import 'booking_list.dart';

//////////////////////////////////////////////////////////////
// API URL
//////////////////////////////////////////////////////////////

// ⚠️ ตรวจสอบว่าไฟล์ PHP SELECT ข้อมูลจากตาราง equipment
const String baseUrl = "http://localhost/final_66702168/php_api/";

//////////////////////////////////////////////////////////////
// EQUIPMENT LIST PAGE
//////////////////////////////////////////////////////////////

class RoomList extends StatefulWidget {
  final String name;

  const RoomList({super.key, required this.name});

  @override
  State<RoomList> createState() => _RoomListState();
}

class _RoomListState extends State<RoomList> {
  List equipments = []; 
  List filteredEquipments = []; 

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchEquipments();
  }

  // ดึงข้อมูลอุปกรณ์จากฐานข้อมูล
  Future<void> fetchEquipments() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}get_rooms.php"));

      if (response.statusCode == 200) {
        setState(() {
          equipments = json.decode(response.body);
          filteredEquipments = equipments;
        });
      }
    } catch (e) {
      debugPrint("Error fetching equipments: $e");
    }
  }

  // ค้นหาอุปกรณ์ด้วย eq_name
  void searchEquipment(String keyword) {
    final results = equipments.where((item) {
      final name = item['eq_name'].toString().toLowerCase(); 
      return name.contains(keyword.toLowerCase());
    }).toList();

    setState(() {
      filteredEquipments = results;
    });
  }

  void logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("ยืนยัน", style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold)),
        content: const Text("ต้องการออกจากระบบหรือไม่?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ยกเลิก", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomePage()),
                (route) => false,
              );
            },
            child: const Text("ออกจากระบบ", style: TextStyle(color: Colors.pink)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6), // ✅ พื้นหลังสีชมพูอ่อน
      appBar: AppBar(
        title: Text("รายการอุปกรณ์ (${widget.name})", 
          style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pinkAccent, 
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_outlined), 
            tooltip: "ประวัติการยืม",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BookingList()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "ค้นหาชื่ออุปกรณ์...", 
                prefixIcon: const Icon(Icons.search, color: Colors.pinkAccent),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(color: Colors.pinkAccent, width: 1),
                ),
              ),
              onChanged: searchEquipment,
            ),
          ),
          Expanded(
            child: filteredEquipments.isEmpty
                ? const Center(child: Text("ไม่พบข้อมูลอุปกรณ์", style: TextStyle(color: Colors.pink)))
                : ListView.builder(
                    itemCount: filteredEquipments.length,
                    itemBuilder: (context, index) {
                      final item = filteredEquipments[index];
                      String imageUrl = "${baseUrl}images/${item['image'] ?? ''}";

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 2,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              imageUrl,
                              width: 70,
                              height: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.devices_other, size: 40, color: Colors.pinkAccent), 
                            ),
                          ),
                          title: Text(
                            item['eq_name'] ?? "ไม่ระบุชื่อ", 
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.pink, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              "คงเหลือ: ${item['num']} ชิ้น\n${item['detail']}",
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pinkAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                              elevation: 0,
                            ),
                            child: const Text("ยืม"), 
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookingPage(
                                      equipment: item, name: widget.name),
                                ),
                              );
                            },
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BookingList(roomId: item['id']),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
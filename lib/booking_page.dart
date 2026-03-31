import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class BookingPage extends StatefulWidget {
  final Map equipment; // เปลี่ยนจาก room เป็น equipment
  final String name;

  const BookingPage({super.key, required this.equipment, required this.name});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  var nameController = TextEditingController();
  final dateController = TextEditingController();
  final startController = TextEditingController();
  final endController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
  }

  ////////////////////////////////////////////////////////////
  // DATE PICKER
  ////////////////////////////////////////////////////////////

  Future pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      // ปรับแต่งสี DatePicker เป็นสีแดง
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: Colors.red.shade700),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dateController.text =
            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // TIME PICKER
  ////////////////////////////////////////////////////////////

  Future pickStartTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        startController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  Future pickEndTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        endController.text = "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // SAVE BOOKING (ยืมอุปกรณ์)
  ////////////////////////////////////////////////////////////

  Future saveBooking() async {
    if (dateController.text.isEmpty || startController.text.isEmpty || endController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบถ้วน"), backgroundColor: Colors.red),
      );
      return;
    }

    var url = Uri.parse("http://localhost/final_66702168/php_api/save_booking.php");

    var response = await http.post(url, body: {
      "user_name": nameController.text,
      "eq_id": widget.equipment['id'].toString(), // ส่ง ID ของอุปกรณ์
      "booking_date": dateController.text,
      "start_time": startController.text,
      "end_time": endController.text,
    });

    var data = json.decode(response.body);

    if (data['status'] == "success") {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("บันทึกการยืมอุปกรณ์เรียบร้อย"), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ไม่สามารถบันทึกได้"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE), // พื้นหลังแดงอ่อน
      appBar: AppBar(
        title: const Text("แบบฟอร์มการยืมอุปกรณ์"),
        backgroundColor: Colors.red[700], // AppBar สีแดง
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // แสดงชื่ออุปกรณ์ที่เลือก
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const Icon(Icons.inventory, color: Colors.red),
                title: const Text("อุปกรณ์ที่เลือก", style: TextStyle(fontSize: 14, color: Colors.grey)),
                subtitle: Text(
                  widget.equipment['eq_name'] ?? "ไม่พบชื่ออุปกรณ์", // แก้เป็น eq_name
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
                ),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: nameController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "ชื่อผู้ยืม",
                prefixIcon: Icon(Icons.person, color: Colors.red),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            TextField(
              controller: dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "วันที่ต้องการยืม",
                prefixIcon: Icon(Icons.calendar_today, color: Colors.red),
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
              onTap: pickDate,
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: startController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: "เวลาเริ่ม",
                      prefixIcon: Icon(Icons.access_time, color: Colors.red),
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    onTap: pickStartTime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: endController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: "เวลาสิ้นสุด",
                      prefixIcon: Icon(Icons.access_time, color: Colors.red),
                      filled: true, fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                    onTap: pickEndTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: saveBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("ยืนยันการยืมอุปกรณ์", style: TextStyle(fontSize: 18)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

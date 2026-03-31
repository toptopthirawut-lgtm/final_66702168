import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

// ✅ เปลี่ยนชื่อ Class ให้ตรงกับที่เรียกในหน้า RoomPage (CRUD)
class AddEquipmenPage extends StatefulWidget {
  const AddEquipmenPage({super.key});

  @override
  State<AddEquipmenPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddEquipmenPage> {
  ////////////////////////////////////////////////////////////
  // ✅ Controllers (ปรับตาม Database)
  ////////////////////////////////////////////////////////////
  final TextEditingController nameController = TextEditingController();
  final TextEditingController numController = TextEditingController(); // จำนวน (num)
  final TextEditingController detailController = TextEditingController(); // รายละเอียด (detail)

  XFile? selectedImage;

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        selectedImage = pickedFile;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ Save Data (ส่งค่า eq_name, num, detail)
  ////////////////////////////////////////////////////////////
  Future<void> saveProduct() async {
    if (nameController.text.isEmpty || numController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("กรุณากรอกชื่อและจำนวนอุปกรณ์"), backgroundColor: Colors.red),
      );
      return;
    }

    var request = http.MultipartRequest(
      'POST',
      Uri.parse("http://localhost/final_66702168/php_api/add_data.php"),
    );

    // ✅ ปรับ Key ให้ตรงกับที่ไฟล์ PHP/DB รอรับ
    request.fields['eq_name'] = nameController.text;
    request.fields['num'] = numController.text;
    request.fields['detail'] = detailController.text;

    if (selectedImage != null) {
      if (kIsWeb) {
        var bytes = await selectedImage!.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'image', bytes, filename: selectedImage!.name,
        ));
      } else {
        request.files.add(await http.MultipartFile.fromPath(
          'image', selectedImage!.path,
        ));
      }
    }

    var response = await request.send();

    if (response.statusCode == 200) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("บันทึกอุปกรณ์เรียบร้อย"), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("เกิดข้อผิดพลาด"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE), // พื้นหลังแดงอ่อน
      appBar: AppBar(
        title: const Text("เพิ่มอุปกรณ์ใหม่", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[700], // ✅ AppBar สีแดง
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // 🖼 ส่วนเลือกรูป
              GestureDetector(
                onTap: pickImage,
                child: Container(
                  height: 200, width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: selectedImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 50, color: Colors.red),
                            Text("เลือกรูปอุปกรณ์", style: TextStyle(color: Colors.red)),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: kIsWeb
                              ? Image.network(selectedImage!.path, fit: BoxFit.cover)
                              : Image.file(File(selectedImage!.path), fit: BoxFit.cover),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              // 🏷 ชื่ออุปกรณ์
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "ชื่ออุปกรณ์ (eq_name)",
                  prefixIcon: const Icon(Icons.devices, color: Colors.red),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 15),

              // 🔢 จำนวน (num)
              TextField(
                controller: numController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "จำนวนที่มี (num)",
                  prefixIcon: const Icon(Icons.format_list_numbered, color: Colors.red),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 15),

              // 📝 รายละเอียด (detail)
              TextField(
                controller: detailController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: "รายละเอียดอุปกรณ์ (detail)",
                  prefixIcon: const Icon(Icons.description, color: Colors.red),
                  filled: true, fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
              const SizedBox(height: 30),

              // ✅ ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700], // ✅ ปุ่มสีแดง
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: const Text("บันทึกข้อมูลอุปกรณ์", style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

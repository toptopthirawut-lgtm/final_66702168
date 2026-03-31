import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'room_list.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();

  bool isPasswordHidden = true;

  Future login() async {
    // แนะนำให้ใช้ IP แทน localhost ถ้าทดสอบบน Simulator/Device จริง (เช่น 10.0.2.2 สำหรับ Android Emulator)
    var url = Uri.parse("http://localhost/final_66702168/php_api/login.php");

    var response = await http.post(
      url,
      body: {"username": username.text, "password": password.text},
    );

    var data = json.decode(response.body);

    if (data["status"] == "success") {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => RoomList(name: data["name"])), //เพิ่มการส่งค่า name  ไปยัง RoomList
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Username หรือ Password ไม่ถูกต้อง", style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.redAccent, // ใช้สีแดงที่ดูสดขึ้นเล็กน้อย
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF1F6), // ✅ พื้นหลังสีชมพูอ่อนมาก ดูละมุน
      appBar: AppBar(
        title: const Text("Login User", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pinkAccent, // ✅ เปลี่ยนเป็นสีชมพูสดใส
        foregroundColor: Colors.white, // ✅ ตัวอักษรสีขาว
        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(30), // เพิ่ม Padding เล็กน้อยให้ดูไม่อึดอัด

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            // ✅ ไอคอนโปรไฟล์สีชมพูสดใส
            const Icon(Icons.account_circle, size: 120, color: Colors.pinkAccent),

            const SizedBox(height: 40),

            // ✅ TextField สำหรับ Username คุมโทนชมพู
            TextField(
              controller: username,
              decoration: InputDecoration(
                labelText: "Username",
                prefixIcon: const Icon(Icons.person, color: Colors.pinkAccent), // เพิ่มไอคอนด้านหน้า
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), // ✅ ขอบมน
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.pinkAccent, width: 2), // ✅ สีขอบเมื่อเลือก
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.pink.withOpacity(0.3)), // ✅ สีขอบปกติ
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ✅ TextField สำหรับ Password คุมโทนชมพู
            TextField(
              controller: password,
              obscureText: isPasswordHidden,
              decoration: InputDecoration(
                labelText: "Password",
                prefixIcon: const Icon(Icons.lock, color: Colors.pinkAccent), // เพิ่มไอคอนด้านหน้า
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15), // ✅ ขอบมน
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Colors.pinkAccent, width: 2), // ✅ สีขอบเมื่อเลือก
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.pink.withOpacity(0.3)), // ✅ สีขอบปกติ
                ),

                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordHidden ? Icons.visibility_off : Icons.visibility,
                    color: Colors.pinkAccent, // ✅ สีไอคอนตาสีชมพู
                  ),
                  onPressed: () {
                    setState(() {
                      isPasswordHidden = !isPasswordHidden;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 40),

            // ✅ ปุ่ม LOGIN สไตล์น่ารักคุมโทน
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pinkAccent, // ✅ ปุ่มสีชมพูสดใส
                  foregroundColor: Colors.white, // ✅ ตัวอักษรสีขาว
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30), // ✅ ปุ่มขอบมน
                  ),
                  elevation: 5, // เพิ่มเงาให้ปุ่มดูมีมิติ
                ),
                child: const Text("LOGIN", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:final_66702168/Login.dart';

// import หน้าอื่น
import 'booking_list.dart';
import 'login_admin.dart';

// สร้างหน้า HomePage (หน้าแรก)
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔹 พื้นหลังสีชมพูอ่อนมาก ดูสะอาดตา
      backgroundColor: const Color(0xFFFFF1F6), 
      
      appBar: AppBar(
        title: const Text('หน้าแรก', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pinkAccent, // ✅ เปลี่ยนเป็นสีชมพูสดใส
        foregroundColor: Colors.white, // ✅ ตัวอักษรสีขาว
        elevation: 0,
      ),

      // 🔹 Drawer = เมนูด้านข้าง
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // 🔸 Header ของ Drawer (ส่วนหัว)
            const UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Colors.pinkAccent, // ✅ พื้นหลังเมนูด้านบนเป็นสีชมพู
              ),
              accountName: Text('ธีรวุฒิ พุธพา'), 
              accountEmail: Text('66702168@chonburi.spu.ac.th'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.pinkAccent, size: 40),
              ),
            ),

            // 🔸 เมนูต่างๆ ปรับไอคอนให้เป็นสีชมพู
            ListTile(
              leading: const Icon(Icons.home, color: Colors.pinkAccent),
              title: const Text('หน้าแรก'),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: const Icon(Icons.event_available, color: Colors.pinkAccent),
              title: const Text('ข้อมูลการจอง'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BookingList()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.manage_accounts, color: Colors.pinkAccent),
              title: const Text('Admin'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginAdmin()),
                );
              },
            ),
          ],
        ),
      ),

      // 🔹 Body = ส่วนเนื้อหาหลัก
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),
            
            // 🖼 รูปจาก assets พร้อมใส่กรอบมนๆ
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.pink.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/1.jpg',
                    width: 350,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 📝 ข้อความต้อนรับ
            const Text(
              'ยินดีต้อนรับเข้าสู่ระบบ',
              style: TextStyle(
                fontSize: 24, 
                fontWeight: FontWeight.bold, 
                color: Colors.pink, // ✅ ข้อความสีชมพูเข้ม
              ),
            ),

            const SizedBox(height: 30),

            // 🔘 ปุ่ม Login สไตล์น่ารัก
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.login),
                  label: const Text('เข้าสู่ระบบ', style: TextStyle(fontSize: 18)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent, // ✅ ปุ่มสีชมพู
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30), // ✅ ปุ่มขอบมน
                    ),
                    elevation: 5,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
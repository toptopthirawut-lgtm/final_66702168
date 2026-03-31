import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'add_product_page.dart';
import 'edit_product_page.dart';

//////////////////////////////////////////////////////////////
// ✅ CONFIG
//////////////////////////////////////////////////////////////

const String baseUrl = "http://127.0.0.1/final_66702168/php_api/";

class RoomPage extends StatefulWidget {
  final String name;
  const RoomPage({super.key, required this.name});

  @override
  State<RoomPage> createState() => _ProductListState();
}

class _ProductListState extends State<RoomPage> {
  List products = [];
  List filteredProducts = [];

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  ////////////////////////////////////////////////////////////
  // ✅ FETCH DATA (ดึงข้อมูลอุปกรณ์)
  ////////////////////////////////////////////////////////////

  Future<void> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse("${baseUrl}show_data.php"));
      if (response.statusCode == 200) {
        setState(() {
          products = json.decode(response.body);
          filteredProducts = products;
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ DELETE (ลบอุปกรณ์)
  ////////////////////////////////////////////////////////////

  Future<void> deleteProduct(int id) async {
    final response = await http.post(
      Uri.parse("${baseUrl}delete_data.php"),
      body: {"id": id.toString()},
    );

    if (response.statusCode == 200) {
      fetchProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ลบอุปกรณ์เรียบร้อย"), backgroundColor: Colors.red),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  // ✅ SEARCH (ค้นหาด้วย eq_name)
  ////////////////////////////////////////////////////////////

  void searchProduct(String keyword) {
    final results = products.where((item) {
      final name = item['eq_name'].toString().toLowerCase();
      return name.contains(keyword.toLowerCase());
    }).toList();

    setState(() {
      filteredProducts = results;
    });
  }

  ////////////////////////////////////////////////////////////
  // ✅ FUNCTION ไปหน้าเพิ่มอุปกรณ์ (เรียกใช้ซ้ำได้)
  ////////////////////////////////////////////////////////////

  void _navigateToAddProduct() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddEquipmenPage()),
    ).then((_) => fetchProducts()); // ดึงข้อมูลใหม่หลังกลับมา
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE), // พื้นหลังแดงระเรื่อ
      appBar: AppBar(
        title: const Text("จัดการอุปกรณ์", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          // 🆕 ปุ่มเพิ่มอุปกรณ์บน AppBar
          IconButton(
            icon: const Icon(Icons.add_circle),
            tooltip: "เพิ่มอุปกรณ์ใหม่",
            onPressed: _navigateToAddProduct, // เรียกใช้ฟังก์ชันที่สร้างไว้
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔍 Search Bar แดง
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "ค้นหาอุปกรณ์...",
                prefixIcon: const Icon(Icons.search, color: Colors.red),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: const BorderSide(color: Colors.red, width: 1)),
              ),
              onChanged: searchProduct,
            ),
          ),

          // รายการอุปกรณ์
          Expanded(
            child: ListView.builder(
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final item = filteredProducts[index];
                String imageUrl = "${baseUrl}images/${item['image'] ?? ''}";

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        imageUrl, width: 60, height: 60, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.devices, color: Colors.red),
                      ),
                    ),
                    title: Text(item['eq_name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                    subtitle: Text("คงเหลือ: ${item['num']} ชิ้น\n${item['detail']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => EditProductPage(product: item)),
                            ).then((_) => fetchProducts());
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("ยืนยันการลบ"),
                                content: const Text("คุณแน่ใจหรือไม่ว่าต้องการลบอุปกรณ์นี้?"),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("ยกเลิก")),
                                  TextButton(
                                    onPressed: () {
                                      deleteProduct(int.parse(item['id'].toString()));
                                      Navigator.pop(context);
                                    },
                                    child: const Text("ลบ", style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      
      // 🆕 ปุ่มเพิ่มอุปกรณ์แบบ FloatingActionButton (มุมขวาล่าง)
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddProduct,
        backgroundColor: Colors.red[700],
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("เพิ่มอุปกรณ์", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
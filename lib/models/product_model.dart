import 'package:pocketbase/pocketbase.dart';
import '../pocketbase_client.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String? imageUrl; // URL รูปจาก PocketBase (field2)

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    this.imageUrl,
  });

  factory Product.fromRecord(RecordModel r) {
    // ✅ อ่านค่าจาก field จริงใน PocketBase
    final name = (r.data['field'] ?? '').toString(); // ใช้ชื่อ field เป็นชื่อสินค้า
    final description = 'A delicious dish from Foodie Haven 🍽️'; // ค่าเริ่มต้นหากไม่มี description
    final price = 0.0; // ยังไม่มี field ราคา

    // ✅ ถ้ามี field2 เป็นรูปภาพ ให้สร้าง URL รูป
    String? imageUrl;
    final img = r.data['field2'];
    if (img is String && img.isNotEmpty) {
      imageUrl = pb.getFileUrl(r, img).toString();
    }

    return Product(
      id: r.id,
      name: name,
      price: price,
      description: description,
      imageUrl: imageUrl,
    );
  }
}

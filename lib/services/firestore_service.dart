
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';

class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  // Save a new order
  Future<void> placeOrder(List<Product> cartItems, double total) async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    List<Map<String, dynamic>> items = [];

    for (var product in cartItems) {
      items.add({
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
      });
    }

    await db.collection('orders').add({
      'userId': user.uid,
      'items': items,
      'total': total,
      'date': DateTime.now().toString(),
      'status': 'Placed',
    });
  }

  // Retrieve orders belonging to the current user
  Future<List<Map<String, dynamic>>> getOrders() async {
    User? user = FirebaseAuth.instance.currentUser;

    if (user == null) return [];

    QuerySnapshot snapshot = await db
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .get();

    List<Map<String, dynamic>> orders = [];

    for (var doc in snapshot.docs) {
      Map<String, dynamic> data =
          doc.data() as Map<String, dynamic>;

      data['id'] = doc.id;
      orders.add(data);
    }

    return orders;
  }
}

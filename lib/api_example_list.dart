import 'dart:convert';
import 'package:app_name/addProduct.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_name/updateProduct.dart';
import 'package:app_name/api_service.dart';

class ApiExampleList extends StatefulWidget {
  const ApiExampleList({super.key});
  @override
  State<ApiExampleList> createState() => ApiExampleListStates();
}

class ApiExampleListStates extends State<ApiExampleList> {
  List<ApiInfo> listPhone = [];
  @override
  void initState() {
    super.initState();
    fetchData();
  }

  void fetchData() async {
    try {
      final jsonList = await ApiService.fetchProducts();
      setState(() {
        listPhone = jsonList.map((item) => ApiInfo.fromJson(item)).toList();
      });

      /*var response = await http.get(
        Uri.parse('http://localhost:8001/products'),
      );
      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        setState(() {
          listPhone = jsonList.map((item) => ApiInfo.fromJson(item)).toList();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Success!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception("Failed to load products");
      }*/
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> createProduct(
    String name,
    String description,
    double price,
  ) async {
    try {
      var response = await http.post(
        Uri.parse("http://localhost:8001/products"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "description": description,
          "price": price,
        }),
      );
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Success!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception("Failed to load products");
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<bool> updateProduct(
    int id,
    String name,
    String description,
    double price,
  ) async {
    try {
      var response = await http.put(
        Uri.parse("http://localhost:8001/products/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "name": name,
          "description": description,
          "price": price,
        }),
      );

      print("Response code: ${response.statusCode}");
      print("Response body: ${response.body}");

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Success!'),
            backgroundColor: Colors.green,
          ),
        );
        return true;
      } else {
        throw Exception("Failed to load products");
      }
    } catch (e) {
      print('Error: $e');
    }
    return false;
  }

  Future<void> deleteProduct({dynamic idDelete = "44b7"}) async {
    try {
      var response = await http.delete(
        Uri.parse('http://localhost:8001/products/$idDelete'),
      );
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Success!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception("Failed to delete products");
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('API Example'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView.separated(
              itemCount: listPhone.length,
              itemBuilder: (context, index) {
                final product = listPhone[index];
                return ListTile(
                  leading: Text('${product.id}'),
                  title: Text('${product.name}'),
                  subtitle: Text('${product.description}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${product.price.toStringAsFixed(1)}'),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.orange),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UpdateProductPage(
                                product: product,
                                onProductUpdated: fetchData,
                              ),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Confirm Delete"),
                              content: Text(
                                "คุณต้องการลบสินค้า '${product.name}' หรือไม่?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("ยกเลิก"),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text("ลบ"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await deleteProduct(idDelete: product.id);
                            fetchData(); // refresh list หลังลบ
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
              separatorBuilder: (_, __) => const Divider(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddProductPage(onProductAdded: fetchData),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.blue),
      ),
    );
  }
}

class ApiInfo {
  final int id;
  final String name;
  final String description;
  final double price;

  ApiInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });
  ApiInfo.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      name = json['name'],
      description = json['description'],
      price = (json['price'] as num).toDouble();
}

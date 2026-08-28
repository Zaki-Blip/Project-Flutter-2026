import 'package:flutter/material.dart';
import 'package:flutter_crud/models/product.dart';
import 'package:flutter_crud/screen/add_page.dart';
import 'package:flutter_crud/screen/detail_product.dart';
import 'package:flutter_crud/screen/edit_page.dart';
import 'package:flutter_crud/screen/login_page.dart';
import 'package:flutter_crud/services/api_service.dart';
import '../widgets/product_card.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final ApiService api = ApiService();
  Future<void> hapusProduk(Product product) async {
    bool? konfirmasi = await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Konfirmasi"),
          content: Text(
            "Apakah Anda yakin ingin menghapus ${product.nama}?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Batal"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Ya"),
            ),
          ],
        );
      },
    );

    if (konfirmasi == true) {
      bool hasil = await api.deleteProduct(product.id!);

      if (!mounted) return;

      if (hasil) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data berhasil dihapus"),
          ),
        );

        setState(() {});
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Data gagal dihapus"),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Produk XII RPL 1"),
        centerTitle: true,
        backgroundColor: Color.fromARGB(255, 18, 128, 158),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: ()async{
              await api.logout();
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>const LoginPage(),
              ),
              );
            },
            ),
        ],
        
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: FutureBuilder<List<Product>>(
          future: api.getProducts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(snapshot.error.toString()),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text("Data kosong"),
              );
            }

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  product: snapshot.data![index],
                  onEdit: () async {
                    final hasil = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditPage(product: snapshot.data![index]),
                      ),
                    );

                    if (hasil == true) {
                      setState(() {});
                    }
                  },
                  onDelete: () async {
                    await hapusProduk(snapshot.data![index]);
                  },
                  onDetail: () async {
                    await Navigator.push(context,
                     MaterialPageRoute(builder: (_) =>
                      DetailProduct(product: snapshot.data![index])
                     ));
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddPage(),
            ),
          );

          if (hasil == true) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_crud/models/product.dart';
import 'package:flutter_crud/screen/add_page.dart';
import 'package:flutter_crud/screen/detail_product.dart';
import 'package:flutter_crud/screen/edit_page.dart';
import 'package:flutter_crud/screen/login_page.dart';
import 'package:flutter_crud/services/api_service.dart';
import 'package:flutter_crud/widgets/dashboard_card.dart';
import '../widgets/product_card.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final ApiService api = ApiService();
  final TextEditingController searchController = TextEditingController();

  List<Product> allProduct = [];
  List<Product> hasilSearch = [];

  Future<List<Product>>? futureProduk;

  @override
  void initState() {
    super.initState();
    futureProduk = api.getProducts();
  }

  void searchProduct(String keyword) {
    setState(() {
      hasilSearch = allProduct.where((produk) {
        return produk.nama.toLowerCase().contains(
              keyword.toLowerCase(),
            );
      }).toList();
    });
  }

  int totalStok() {
    return allProduct.fold(
      0,
      (total, item) => total + item.stok,
    );
  }

  int totalHarga() {
    return allProduct.fold(
      0,
      (total, item) => total + (item.harga * item.stok),
    );
  }

  void refreshData() {
    setState(() {
      futureProduk = api.getProducts();
    });
  }

  Future<void> hapusProduk(Product product) async {
    final bool? konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) {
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

    if (konfirmasi != true) return;

    final bool hasil = await api.deleteProduct(product.id!);

    if (!mounted) return;

    if (hasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data berhasil dihapus"),
          backgroundColor: Colors.green,
        ),
      );

      refreshData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Data gagal dihapus"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Produk XII RPL 1"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 18, 128, 158),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await api.logout();

              if (!mounted) return;

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          refreshData();

          try {
            await futureProduk;
          } catch (_) {}
        },

        child: FutureBuilder<List<Product>>(
          future: futureProduk,

          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 80,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "Terjadi kesalahan",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                          ),
                          child: Text(
                            snapshot.error.toString(),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: refreshData,
                          child: const Text("Coba Lagi"),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              allProduct = [];
              hasilSearch = [];

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.25,
                  ),
                  const Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          "Belum ada produk",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            allProduct = snapshot.data!;

            if (searchController.text.isEmpty) {
              hasilSearch = allProduct;
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(15),
              children: [
                // HEADER
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hallo Admin 👋",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "Selamat datang di aplikasi.",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // DASHBOARD
                Row(
                  children: [
                    Expanded(
                      child: DashboardCard(
                        title: "Produk",
                        value: "${allProduct.length}",
                        icon: Icons.shopping_bag,
                        color: Colors.indigo,
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: DashboardCard(
                        title: "Stok",
                        value: "${totalStok()}",
                        icon: Icons.inventory,
                        color: const Color.fromARGB(
                          255,
                          63,
                          181,
                          73,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Expanded(
                      child: DashboardCard(
                        title: "Total Harga",
                        value: "${totalHarga()}",
                        icon: Icons.payment,
                        color: const Color.fromARGB(
                          255,
                          202,
                          241,
                          27,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // SEARCH
                TextField(
                  controller: searchController,
                  onChanged: searchProduct,
                  decoration: InputDecoration(
                    hintText: "Cari Produk",
                    prefixIcon: const Icon(Icons.search),

                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              searchProduct("");
                            },
                          )
                        : null,

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // HASIL SEARCH
                if (hasilSearch.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text(
                        "Produk tidak ditemukan",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                else
                  ...hasilSearch.map(
                    (product) {
                      return ProductCard(
                        product: product,
                        onDelete: () => hapusProduk(product),
                        onEdit: () async {
                          final hasil = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditPage(
                                product: product,
                              ),
                            ),
                          );

                          if (hasil == true && mounted) {
                            refreshData();
                          }
                        },
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailProduct(
                                product: product,
                              ),
                            ),
                          );
                        }, onDetail: () {  },
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),

      // TAMBAH PRODUK
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddPage(),
            ),
          );

          if (hasil == true && mounted) {
            refreshData();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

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

  String filterHarga = "Semua";
  String sorting = "Nama A-Z";

  // AMBIL DATA PRODUK
  Future<void> loadProducts() async {
    try {
      final data = await api.getProducts();

      if (!mounted) return;

      setState(() {
        allProduct = data;
      });

      prosesData();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal mengambil data: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // REFRESH DATA
  Future<void> refreshData() async {
    await loadProducts();
  }

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // SEARCH + FILTER + SORTING
  void prosesData() {
    List<Product> data = List.from(allProduct);

    // SEARCH
    final keyword = searchController.text.toLowerCase().trim();

    if (keyword.isNotEmpty) {
      data = data.where((produk) {
        return produk.nama.toLowerCase().contains(keyword);
      }).toList();
    }

    // FILTER HARGA
    if (filterHarga == "< Rp10000000") {
      data = data.where((produk) {
        return produk.harga < 10000000;
      }).toList();
    }

    if (filterHarga == "Rp10000000-Rp30000000") {
      data = data.where((produk) {
        return produk.harga >= 10000000 &&
            produk.harga <= 30000000;
      }).toList();
    }

    if (filterHarga == "> Rp30000000") {
      data = data.where((produk) {
        return produk.harga > 30000000;
      }).toList();
    }

    // SORTING
    if (sorting == "Nama A-Z") {
      data.sort(
        (a, b) => a.nama
            .toLowerCase()
            .compareTo(b.nama.toLowerCase()),
      );
    }

    if (sorting == "Ascending") {
      data.sort(
        (a, b) => a.nama
            .toLowerCase()
            .compareTo(b.nama.toLowerCase()),
      );
    }

    if (sorting == "Descending") {
      data.sort(
        (a, b) => b.nama
            .toLowerCase()
            .compareTo(a.nama.toLowerCase()),
      );
    }

    if (sorting == "Harga Tertinggi") {
      data.sort(
        (a, b) => b.harga.compareTo(a.harga),
      );
    }

    if (sorting == "Harga Terendah") {
      data.sort(
        (a, b) => a.harga.compareTo(b.harga),
      );
    }

    if (sorting == "Stok Terbanyak") {
      data.sort(
        (a, b) => b.stok.compareTo(a.stok),
      );
    }

    if (sorting == "Stok Tersedikit") {
      data.sort(
        (a, b) => a.stok.compareTo(b.stok),
      );
    }

    if (!mounted) return;

    setState(() {
      hasilSearch = data;
    });
  }

  // SEARCH
  void searchProduct(String keyword) {
    prosesData();
  }

  // FILTER HARGA
  void pilihFilterHarga(String? pilihan) {
    if (pilihan == null) return;

    setState(() {
      filterHarga = pilihan;
    });

    prosesData();
  }

  // SORTING
  void pilihSorting(String? pilihan) {
    if (pilihan == null) return;

    setState(() {
      sorting = pilihan;
    });

    prosesData();
  }

  // TOTAL STOK
  int totalStok() {
    return allProduct.fold(
      0,
      (total, item) => total + item.stok,
    );
  }

  // TOTAL HARGA
  int totalHarga() {
    return allProduct.fold(
      0,
      (total, item) => total + (item.harga * item.stok),
    );
  }
  // FORMAT RUPIAH
  String formatRupiah(int angka) {
    String hasil = angka.toString();
    String result = '';
    int counter = 0;

    for (int i = hasil.length - 1; i >= 0; i--) {
      result = hasil[i] + result;
      counter++;

      if (counter == 3 && i != 0) {
        result = ".$result";
        counter = 0;
      }
    }

    return "Rp$result";
  }

  // HAPUS PRODUK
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

      await loadProducts();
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

  // BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Data Produk XII RPL 1"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(
          255,
          18,
          128,
          158,
        ),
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

      // TOMBOL TAMBAH
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final hasil = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddPage(),
            ),
          );

          if (hasil == true && mounted) {
            await loadProducts();
          }
        },
        child: const Icon(Icons.add),
      ),

      
      // BODY
      body: RefreshIndicator(
        onRefresh: loadProducts,
        child: ListView(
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
                    value: formatRupiah(totalHarga()),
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
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),

            const SizedBox(height: 15),

         
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: filterHarga,
                    decoration: const InputDecoration(
                      labelText: "Filter Harga",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Semua",
                        child: Text("Semua"),
                      ),
                      DropdownMenuItem(
                        value: "< Rp10000000",
                        child: Text("< 10 Juta"),
                      ),
                      DropdownMenuItem(
                        value: "Rp10000000-Rp30000000",
                        child: Text("10 - 30 Juta"),
                      ),
                      DropdownMenuItem(
                        value: "> Rp30000000",
                        child: Text("> 30 Juta"),
                      ),
                    ],
                    onChanged: pilihFilterHarga,
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: sorting,
                    decoration: const InputDecoration(
                      labelText: "Urutkan",
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: "Ascending",
                        child: Text("Nama A-Z"),
                      ),
                      DropdownMenuItem(
                        value: "Descending",
                        child: Text("Nama Z-A"),
                      ),
                      DropdownMenuItem(
                        value: "Harga Tertinggi",
                        child: Text("Harga Tertinggi"),
                      ),
                      DropdownMenuItem(
                        value: "Harga Terendah",
                        child: Text("Harga Terendah"),
                      ),
                      DropdownMenuItem(
                        value: "Stok Terbanyak",
                        child: Text("Stok Terbanyak"),
                      ),
                      DropdownMenuItem(
                        value: "Stok Tersedikit",
                        child: Text("Stok Tersedikit"),
                      ),
                    ],
                    onChanged: pilihSorting,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            const Text(
              "Daftar Produk",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),

            Text("${hasilSearch.length} Produk Ditemukan"),

            const SizedBox(height: 10),

            // DAFTAR PRODUK
            if (hasilSearch.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text(
                    "Produk Tidak Ditemukan",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),
              )
            else
              ...hasilSearch.map(
                (product) {
                  return ProductCard(
                    product: product,

                    // EDIT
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
                        await loadProducts();
                      }
                    },

                    // DELETE
                    onDelete: () {
                      hapusProduk(product);
                    },

                    // DETAIL
                    onDetail: () async {
                      final hasil = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailProduct(
                            product: product,
                          ),
                        ),
                      );

                      if (hasil == true && mounted) {
                        await loadProducts();
                      }
                    },

                    onTap: () {},
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

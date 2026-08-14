import 'package:flutter/material.dart';
import 'package:flutter_crud/models/product.dart';
import 'package:flutter_crud/services/api_service.dart';

class EditPage extends StatefulWidget {
  final Product product;
  const EditPage({super.key, required this.product});

  @override
  State<EditPage> createState() => _EditPageState();
}

class _EditPageState extends State<EditPage> {
  final _formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  final deskripsiController = TextEditingController();
  final ApiService api = ApiService();
  bool loading = false;
  @override
  void initState() {
    super.initState();
    namaController.text = widget.product.nama;
    hargaController.text = widget.product.harga.toString();
    stokController.text = widget.product.stok.toString();
    deskripsiController.text = widget.product.deskripsi;
  }

  Future<void> updateData() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      loading = true;
    });
    Product product = Product(
      id: widget.product.id,
      nama: namaController.text,
      harga: int.parse(hargaController.text),
      stok: int.parse(stokController.text),
      deskripsi: deskripsiController.text,
    );
    bool berhasil = await api.updateProduct(product);
    setState(() {
      loading = false;
    });
    if (berhasil) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("produk berhasil diupdate")),
      );
      // ignore: use_build_context_synchronously
      Navigator.pop(context, true);
    } else {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("produk gagal diupdate")),
      );
    }
  }

  Future<void> konfirmasiUpdate() async {
    bool? hasil = await showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text("Konfirmasi"),
            content: const Text("Apakah data akan beneran di update?"),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text("batal"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text("Ya"),
              )
            ],
          );
        });
    if (hasil == true) {
      updateData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text("Edit Product"),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: "Nama Produk",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.shopping_bag),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "nama wajib diisi";
                    }
                    return null;
                  },
                ), //nama
                const SizedBox(height: 20),

                TextFormField(
                  controller: hargaController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Harga Produk",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.money),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "harga wajib diisi";
                    }
                    return null;
                  },
                ), //harga
                const SizedBox(height: 20),

                TextFormField(
                  controller: stokController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "stok Produk",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.inventory),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "stok wajib diisi";
                    }
                    return null;
                  },
                ), //stok
                const SizedBox(height: 20),

                TextFormField(
                  controller: deskripsiController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: "deskripsi Produk",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description),
                  ),
                  validator: (value) {
                    if (value!.isEmpty) {
                      return "deskripsi wajib diisi";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 40),
                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                      onPressed: loading ? null : konfirmasiUpdate,
                      icon: loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.edit),
                      label: Text(
                        loading ? "Mengubah..." : "Update Produk.",
                      )),
                )
              ],
            ),
          ),
        ));
  }
}

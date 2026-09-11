import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDetail;

  const ProductCard({
    super.key,
    required this.product,
    required this.onEdit,
    required this.onDelete,
    required this.onDetail, required Null Function() onTap,
  });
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

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onDetail,
      child: Card(
        margin: const EdgeInsets.all(10),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: product.gambar == null || product.gambar!.isEmpty
                      ? Image.asset(
                          "asset/image.jpg",
                          height: 120,
                          width: 120,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                        "http://127.0.0.1:8000/storage/products/${product.gambar}",
                        height: 200,
                        width: 200,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            "asset/image.jpg",
                            height: 200,
                            width: 200,
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                ),
              ),
              const SizedBox(height: 10),

              Text(
                product.nama,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Harga : ${formatRupiah(product.harga)}",
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 10),

              Text(
                "Stok : ${product.stok}",
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 10),

              Text(
                product.deskripsi,
                style: const TextStyle(fontSize: 18),
              ),

              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit),
                      label: const Text("Edit"),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onDelete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.delete),
                      label: const Text("Delete"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
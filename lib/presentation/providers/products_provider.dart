import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/product_model.dart';
import 'auth_provider.dart';

final productsProvider = StateNotifierProvider<ProductsNotifier, AsyncValue<List<Product>>>((ref) {
  return ProductsNotifier(ref);
});

class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final Ref ref;

  ProductsNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      final client = ref.read(supabaseProvider);
      final response = await client
          .from('products')
          .select()
          .eq('activo', true)
          .order('nombre');

      final products = (response as List)
          .map((json) => Product.fromJson(json))
          .toList();

      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> createProduct({
    required String nombre,
    required String sku,
    required double precio,
  }) async {
    try {
      final client = ref.read(supabaseProvider);
      final id = const Uuid().v4();

      await client.from('products').insert({
        'id': id,
        'nombre': nombre,
        'sku': sku,
        'precio': precio,
        'activo': true,
        'fecha_creacion': DateTime.now().toIso8601String(),
      });

      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      final client = ref.read(supabaseProvider);
      await client
          .from('products')
          .update({
            'nombre': product.nombre,
            'sku': product.sku,
            'precio': product.precio,
          })
          .eq('id', product.id);

      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleActive(Product product) async {
    try {
      final client = ref.read(supabaseProvider);
      await client
          .from('products')
          .update({'activo': !product.activo})
          .eq('id', product.id);

      await loadProducts();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final productSearchProvider = Provider.family<List<Product>, String>((ref, query) {
  final products = ref.watch(productsProvider);
  return products.when(
    data: (list) {
      if (query.isEmpty) return list;
      final q = query.toLowerCase();
      return list.where((p) =>
        p.nombre.toLowerCase().contains(q) ||
        p.sku.toLowerCase().contains(q)
      ).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/client_model.dart';
import 'auth_provider.dart';

final clientsProvider = StateNotifierProvider<ClientsNotifier, AsyncValue<List<Client>>>((ref) {
  return ClientsNotifier(ref);
});

class ClientsNotifier extends StateNotifier<AsyncValue<List<Client>>> {
  final Ref ref;

  ClientsNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadClients();
  }

  Future<void> loadClients() async {
    state = const AsyncValue.loading();
    try {
      final client = ref.read(supabaseProvider);
      final response = await client
          .from('clients')
          .select()
          .eq('activo', true)
          .order('nombre');

      final clients = (response as List)
          .map((json) => Client.fromJson(json))
          .toList();

      state = AsyncValue.data(clients);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> createClient({
    required String nombre,
    required String direccion,
    required String telefono,
  }) async {
    try {
      final client = ref.read(supabaseProvider);
      final id = const Uuid().v4();

      await client.from('clients').insert({
        'id': id,
        'nombre': nombre,
        'direccion': direccion,
        'telefono': telefono,
        'activo': true,
      });

      await loadClients();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateClient(Client client) async {
    try {
      final clientDB = ref.read(supabaseProvider);
      await clientDB
          .from('clients')
          .update({
            'nombre': client.nombre,
            'direccion': client.direccion,
            'telefono': client.telefono,
          })
          .eq('id', client.id);

      await loadClients();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> toggleActive(Client client) async {
    try {
      final clientDB = ref.read(supabaseProvider);
      await clientDB
          .from('clients')
          .update({'activo': !client.activo})
          .eq('id', client.id);

      await loadClients();
      return true;
    } catch (e) {
      return false;
    }
  }
}

final clientSearchProvider = Provider.family<List<Client>, String>((ref, query) {
  final clients = ref.watch(clientsProvider);
  return clients.when(
    data: (list) {
      if (query.isEmpty) return list;
      final q = query.toLowerCase();
      return list.where((c) =>
        c.nombre.toLowerCase().contains(q) ||
        c.telefono.contains(q)
      ).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
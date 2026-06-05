import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';
import '../../data/models/user_model.dart';

final supabaseProvider = Provider<SupabaseClient>((ref) {
  return SupabaseConfig.client;
});

final authStateProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<User?> {
  final Ref ref;

  AuthNotifier(this.ref) : super(null) {
    _init();
  }

  void _init() {
    final session = SupabaseConfig.client.auth.currentSession;
    if (session != null) {
      _loadUser(session.user.id);
    }

    SupabaseConfig.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn && event.session != null) {
        _loadUser(event.session!.user.id);
      } else if (event.event == AuthChangeEvent.signedOut) {
        state = null;
      }
    });
  }

  Future<void> _loadUser(String userId) async {
    final client = ref.read(supabaseProvider);
    final response = await client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response != null) {
      state = User.fromJson(response);
    }
  }

  Future<bool> signIn(String email, String password) async {
    try {
      final response = await SupabaseConfig.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _loadUser(response.user!.id);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> signOut() async {
    await SupabaseConfig.client.auth.signOut();
    state = null;
  }

  bool get isAuthenticated => state != null;
  bool get isAdmin => state?.isAdmin ?? false;
  bool get isSeller => state?.isSeller ?? false;
}

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider) != null;
});
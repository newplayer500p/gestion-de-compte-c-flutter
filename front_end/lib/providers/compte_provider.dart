// lib/providers/compte_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../service/compte_service.dart';

final compteProvider =
    StateNotifierProvider<CompteNotifier, Map<String, dynamic>?>(
      (ref) => CompteNotifier(),
    );

class CompteNotifier extends StateNotifier<Map<String, dynamic>?> {
  CompteNotifier() : super(null);

  Future<void> load(String accountNumber) async {
    try {
      final res = await CompteService.instance.getAccountDetails(accountNumber);
      state = res;
    } catch (e) {
      state = null;
    }
  }

  void clear() => state = null;
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

final storeProvider =
    ChangeNotifierProvider<Store>((ref) => throw UnimplementedError());

String newId() => DateTime.now().microsecondsSinceEpoch.toString();

/// Device storage for this first version. Replace with Drift next.
class Store extends ChangeNotifier {
  Store(this._prefs) {
    final raw = _prefs.getString('data');
    if (raw != null) {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      accounts = [for (final a in j['accounts']) Account.fromJson(a)];
      txs = [for (final t in j['txs']) Tx.fromJson(t)];
    }
    palette = _prefs.getInt('palette') ?? 0;
  }

  final SharedPreferences _prefs;
  List<Account> accounts = [];
  List<Tx> txs = [];
  int palette = 0;

  Future<void> addAccount(Account a) => _save([...accounts, a], txs);
  Future<void> addTx(Tx t) => _save(accounts,
      [...txs, t]..sort((a, b) => b.date.compareTo(a.date)));
  Future<void> deleteTx(String id) =>
      _save(accounts, txs.where((t) => t.id != id).toList());

  Future<void> setPalette(int value) async {
    palette = value;
    notifyListeners();
    await _prefs.setInt('palette', value);
  }

  Future<void> _save(List<Account> a, List<Tx> t) async {
    final ok = await _prefs.setString('data', jsonEncode({
      'accounts': [for (final x in a) x.toJson()],
      'txs': [for (final x in t) x.toJson()],
    }));
    if (!ok) throw StateError('Could not save');
    accounts = a;
    txs = t;
    notifyListeners();
  }
}

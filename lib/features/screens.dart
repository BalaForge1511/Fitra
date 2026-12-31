import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models.dart';
import '../core/money.dart';
import '../core/store.dart';
import '../core/theme.dart';
import 'forms.dart';

const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    final now = DateTime.now();
    final available = s.accounts
        .where((a) => a.type != AccountType.creditCard)
        .fold(0, (sum, a) => sum + balanceOf(a, s.txs));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('Available balance', style: Theme.of(context).textTheme.titleMedium),
      Text(formatInr(available),
          style: Theme.of(context).textTheme.displaySmall?.merge(tabular)),
      const SizedBox(height: 16),
      for (final type in [TxType.income, TxType.expense])
        Card(child: ListTile(
          title: Text(type == TxType.income
              ? 'Income this month' : 'Expenses this month'),
          trailing: Text(formatInr(monthTotal(s.txs, type, now)), style: tabular),
        )),
      const SizedBox(height: 16),
      Text('Accounts', style: Theme.of(context).textTheme.titleMedium),
      if (s.accounts.isEmpty)
        const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Add an account to start recording money.')),
      for (final a in s.accounts)
        Card(child: ListTile(
          title: Text(a.name),
          subtitle: Text(a.type == AccountType.creditCard
              ? 'Credit card (negative means you owe)' : a.type.name),
          trailing: Text(formatInr(balanceOf(a, s.txs)), style: tabular),
        )),
      const SizedBox(height: 8),
      OutlinedButton(
          onPressed: () => showDialog<void>(
              context: context, builder: (_) => const AccountForm()),
          child: const Text('Add account')),
      const SizedBox(height: 80),
    ]);
  }
}

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});
  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsState();
}

class _TransactionsState extends ConsumerState<TransactionsScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(storeProvider);
    final p = palettes[s.palette];
    final list = s.txs
        .where((t) => '${t.category} ${t.note} ${t.method}'
            .toLowerCase()
            .contains(query.toLowerCase()))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
            decoration: const InputDecoration(labelText: 'Search transactions'),
            onChanged: (v) => setState(() => query = v)),
      ),
      Expanded(
        child: list.isEmpty
            ? const Center(child: Text('No transactions to show.'))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: list.length,
                itemBuilder: (context, i) {
                  final t = list[i];
                  final sign = switch (t.type) {
                    TxType.income => '+', TxType.expense => '−', TxType.transfer => '⇄ '
                  };
                  return ListTile(
                    title: Text(t.category),
                    subtitle: Text('${t.date.day}/${t.date.month}/${t.date.year}'
                        ', ${t.method} ${t.note}'),
                    trailing: Text('$sign${formatInr(t.amount)}',
                        style: tabular.copyWith(color: switch (t.type) {
                          TxType.income => p.income,
                          TxType.expense => p.expense,
                          TxType.transfer => null,
                        })),
                    onLongPress: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Delete transaction?'),
                          content: const Text('Account balances will change.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false),
                                child: const Text('Cancel')),
                            FilledButton(onPressed: () => Navigator.pop(c, true),
                                child: const Text('Delete')),
                          ],
                        ),
                      );
                      if (ok == true) await s.deleteTx(t.id);
                    },
                  );
                }),
      ),
    ]);
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(storeProvider);
    return ListView(children: [
      const ListTile(title: Text('Theme')),
      for (var i = 0; i < palettes.length; i++)
        ListTile(
          leading: CircleAvatar(backgroundColor: palettes[i].primary),
          title: Text(palettes[i].name),
          trailing: s.palette == i ? const Icon(Icons.check) : null,
          onTap: () => s.setPalette(i),
        ),
    ]);
  }
}

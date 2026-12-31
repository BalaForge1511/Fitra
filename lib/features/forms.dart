import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/models.dart';
import '../core/money.dart';
import '../core/store.dart';

Widget pick<T>(String label, T value, Map<T, String> items, ValueChanged<T> onPick) =>
    Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            isDense: true,
            isExpanded: true,
            value: value,
            items: [
              for (final e in items.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value))
            ],
            onChanged: (v) {
              if (v != null) onPick(v);
            },
          ),
        ),
      ),
    );

class AccountForm extends ConsumerStatefulWidget {
  const AccountForm({super.key});
  @override
  ConsumerState<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<AccountForm> {
  final name = TextEditingController();
  final opening = TextEditingController(text: '0');
  AccountType type = AccountType.bank;
  String? error;
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    opening.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final paise = parsePaise(opening.text);
    if (name.text.trim().isEmpty || paise == null) {
      setState(() => error = 'Enter a name and a valid amount.');
      return;
    }
    setState(() => saving = true);
    await ref.read(storeProvider).addAccount(Account(newId(), name.text.trim(),
        type, type == AccountType.creditCard ? -paise : paise));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add account'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: name,
                decoration: const InputDecoration(labelText: 'Name')),
            pick('Type', type, {for (final t in AccountType.values) t: t.name},
                (v) => setState(() => type = v)),
            const SizedBox(height: 12),
            TextField(controller: opening,
                decoration: InputDecoration(
                    labelText: type == AccountType.creditCard
                        ? 'Amount you owe now' : 'Opening balance',
                    errorText: error)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: saving ? null : save,
              child: const Text('Save')),
        ],
      );
}

class TxForm extends ConsumerStatefulWidget {
  const TxForm({super.key});
  @override
  ConsumerState<TxForm> createState() => _TxFormState();
}

class _TxFormState extends ConsumerState<TxForm> {
  final amount = TextEditingController();
  final note = TextEditingController();
  TxType type = TxType.expense;
  String? from, to, category, error;
  String method = 'UPI';
  DateTime date = DateTime.now();
  bool saving = false;

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(storeProvider);
    final accounts = {for (final a in s.accounts) a.id: a.name};
    if (accounts.isEmpty) {
      return const AlertDialog(content: Text('Add an account first.'));
    }
    final isTransfer = type == TxType.transfer;
    final categories =
        type == TxType.income ? incomeCategories : expenseCategories;
    final source = from ?? accounts.keys.first;
    final cat = categories.contains(category) ? category! : categories.first;
    final target = to ?? accounts.keys.last;

    Future<void> save() async {
      final paise = parsePaise(amount.text);
      if (paise == null || paise == 0) {
        setState(() => error = 'Enter an amount above zero.');
        return;
      }
      if (isTransfer && source == target) {
        setState(() => error = 'Choose two different accounts.');
        return;
      }
      setState(() => saving = true);
      await s.addTx(Tx(id: newId(), type: type, amount: paise,
          accountId: source, toAccountId: isTransfer ? target : null,
          category: isTransfer ? 'Transfer' : cat, method: method,
          date: date, note: note.text.trim()));
      if (context.mounted) Navigator.pop(context);
    }

    return AlertDialog(
      title: const Text('Add transaction'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            pick('Type', type, const {TxType.expense: 'Expense',
              TxType.income: 'Income', TxType.transfer: 'Transfer'},
                (v) => setState(() => type = v)),
            const SizedBox(height: 12),
            TextField(controller: amount, autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                    labelText: 'Amount (₹)', errorText: error)),
            pick(isTransfer ? 'From' : 'Account', source, accounts,
                (v) => setState(() => from = v)),
            if (isTransfer)
              pick('To', target, accounts, (v) => setState(() => to = v))
            else
              pick('Category', cat, {for (final c in categories) c: c},
                  (v) => setState(() => category = v)),
            pick('Payment method', method, {for (final m in methods) m: m},
                (v) => setState(() => method = v)),
            TextButton(
              onPressed: () async {
                final d = await showDatePicker(context: context,
                    initialDate: date, firstDate: DateTime(2000),
                    lastDate: DateTime.now());
                if (d != null) setState(() => date = d);
              },
              child: Text('Date: ${date.day}/${date.month}/${date.year}'),
            ),
            TextField(controller: note,
                decoration: const InputDecoration(labelText: 'Note')),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: saving ? null : save, child: const Text('Save')),
      ],
    );
  }
}

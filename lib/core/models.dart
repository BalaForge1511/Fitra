enum AccountType { cash, bank, wallet, creditCard }

enum TxType { expense, income, transfer }

const methods = ['Cash', 'UPI', 'Bank Transfer', 'Debit Card', 'Credit Card', 'Other'];
const expenseCategories = ['Food', 'Groceries', 'Transportation', 'Petrol', 'Education',
  'Shopping', 'Entertainment', 'Healthcare', 'Electricity', 'Internet', 'Rent',
  'Insurance', 'EMI', 'Personal Care', 'Other Expenses'];
const incomeCategories = ['Salary', 'Freelance', 'Business', 'Part-time Work',
  'Allowance', 'Gifts', 'Interest', 'Other Income'];

class Account {
  const Account(this.id, this.name, this.type, this.opening);
  final String id, name;
  final AccountType type;
  final int opening; // negative for money owed on a card

  Map<String, Object?> toJson() =>
      {'id': id, 'name': name, 'type': type.name, 'opening': opening};
  factory Account.fromJson(Map<String, dynamic> j) => Account(
      j['id'], j['name'], AccountType.values.byName(j['type']), j['opening']);
}

class Tx {
  const Tx({required this.id, required this.type, required this.amount,
    required this.accountId, this.toAccountId, required this.category,
    required this.method, required this.date, this.note = ''});
  final String id, accountId, category, method, note;
  final String? toAccountId;
  final TxType type;
  final int amount;
  final DateTime date;

  Map<String, Object?> toJson() => {'id': id, 'type': type.name, 'amount': amount,
    'accountId': accountId, 'toAccountId': toAccountId, 'category': category,
    'method': method, 'date': date.toIso8601String(), 'note': note};
  factory Tx.fromJson(Map<String, dynamic> j) => Tx(id: j['id'],
      type: TxType.values.byName(j['type']), amount: j['amount'],
      accountId: j['accountId'], toAccountId: j['toAccountId'],
      category: j['category'], method: j['method'],
      date: DateTime.parse(j['date']), note: j['note']);
}

int balanceOf(Account a, List<Tx> txs) {
  var total = a.opening;
  for (final t in txs) {
    if (t.accountId == a.id) {
      total += t.type == TxType.income ? t.amount : -t.amount;
    }
    if (t.type == TxType.transfer && t.toAccountId == a.id) total += t.amount;
  }
  return total;
}

/// Transfers are never income or expense.
int monthTotal(List<Tx> txs, TxType type, DateTime now) => txs
    .where((t) => t.type == type &&
        t.date.year == now.year && t.date.month == now.month)
    .fold(0, (sum, t) => sum + t.amount);

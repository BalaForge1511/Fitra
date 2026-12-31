import 'package:finance_app/core/models.dart';
import 'package:finance_app/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses and formats paise exactly', () {
    expect(parsePaise('1,23,456.7'), 12345670);
    expect(parsePaise('1.234'), isNull);
    expect(parsePaise('-5'), isNull);
    expect(formatInr(12345678), '₹1,23,456.78');
  });

  test('transfers move money without becoming income or expense', () {
    const a = Account('a', 'Bank', AccountType.bank, 10000);
    const b = Account('b', 'Cash', AccountType.cash, 0);
    final now = DateTime(2026, 12, 31);
    final txs = [Tx(id: '1', type: TxType.transfer, amount: 2500,
        accountId: 'a', toAccountId: 'b', category: 'Transfer',
        method: 'UPI', date: now)];
    expect(balanceOf(a, txs), 7500);
    expect(balanceOf(b, txs), 2500);
    expect(monthTotal(txs, TxType.income, now), 0);
    expect(monthTotal(txs, TxType.expense, now), 0);
  });
}

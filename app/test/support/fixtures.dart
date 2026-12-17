import 'package:djournal/core/database/app_database.dart';
import 'package:djournal/core/format.dart';

/// Baris dummy untuk tes domain: tanpa database.
final _at = DateTime.utc(2026);
var _no = 0;

Wallet fxWallet(
  String id,
  String name, {
  String type = 'cash',
  int opening = 0,
  String? color,
  bool archived = false,
}) => Wallet(
  id: id,
  createdAt: _at,
  updatedAt: _at,
  isDirty: false,
  name: name,
  type: type,
  openingBalance: opening,
  color: color,
  sortOrder: 0,
  isArchived: archived,
);

Category fxCategory(
  String id,
  String name, {
  String kind = 'expense',
  String? systemKey,
  String? parent,
}) => Category(
  id: id,
  createdAt: _at,
  updatedAt: _at,
  isDirty: false,
  name: name,
  kind: kind,
  color: '#1F5F4E',
  systemKey: systemKey,
  parentId: parent,
  sortOrder: 0,
  isArchived: false,
);

MoneyTx fxTx(
  String type,
  int amount,
  String date, {
  String wallet = 'cash',
  String? to,
  String? category,
  String? note,
}) => MoneyTx(
  id: 'tx${_no++}',
  createdAt: _at,
  updatedAt: _at,
  isDirty: false,
  type: type,
  amount: amount,
  walletId: wallet,
  toWalletId: to,
  categoryId: category,
  note: note,
  occurredAt: parseLocalDate(date).add(const Duration(hours: 9)),
  localDate: date,
);

JournalEntry fxEntry(
  String date, {
  String? title,
  String? body,
  String? tags,
}) => JournalEntry(
  id: 'e${_no++}',
  createdAt: _at,
  updatedAt: _at,
  isDirty: false,
  entryDate: date,
  title: title,
  body: body,
  tags: tags,
);

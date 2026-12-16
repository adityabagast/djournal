import 'dart:convert';

import 'app_database.dart';

// Konversi baris database <-> JSON. Dipakai sync (bentuknya sama dengan
// fungsi SQL sync_push/sync_pull) dan file backup.
//
// [dirty] menentukan is_dirty baris hasil konversi: false untuk data dari
// server, true untuk data impor yang masih harus dikirim ke server.

String _ts(DateTime dt) => dt.toUtc().toIso8601String();
DateTime _parseTs(Object? v) => DateTime.parse(v as String).toUtc();
DateTime? _parseTsOrNull(Object? v) => v == null ? null : _parseTs(v);

Map<String, dynamic> _base(String id, DateTime c, DateTime u, DateTime? d) => {
  'id': id,
  'createdAt': _ts(c),
  'updatedAt': _ts(u),
  'deletedAt': d == null ? null : _ts(d),
};

Map<String, dynamic> walletToJson(Wallet w) => {
  ..._base(w.id, w.createdAt, w.updatedAt, w.deletedAt),
  'name': w.name,
  'type': w.type,
  'openingBalance': w.openingBalance,
  'color': w.color,
  'sortOrder': w.sortOrder,
  'isArchived': w.isArchived,
};

Wallet walletFromJson(Map<String, dynamic> j, {bool dirty = false}) => Wallet(
  id: j['id'] as String,
  createdAt: _parseTs(j['createdAt']),
  updatedAt: _parseTs(j['updatedAt']),
  deletedAt: _parseTsOrNull(j['deletedAt']),
  isDirty: dirty,
  name: j['name'] as String,
  type: j['type'] as String,
  openingBalance: (j['openingBalance'] as num).toInt(),
  color: j['color'] as String?,
  sortOrder: (j['sortOrder'] as num).toInt(),
  isArchived: j['isArchived'] as bool,
);

Map<String, dynamic> categoryToJson(Category c) => {
  ..._base(c.id, c.createdAt, c.updatedAt, c.deletedAt),
  'name': c.name,
  'kind': c.kind,
  'color': c.color,
  'icon': c.icon,
  'sortOrder': c.sortOrder,
  'systemKey': c.systemKey,
  'isArchived': c.isArchived,
  'parentId': c.parentId,
};

Category categoryFromJson(Map<String, dynamic> j, {bool dirty = false}) =>
    Category(
      id: j['id'] as String,
      createdAt: _parseTs(j['createdAt']),
      updatedAt: _parseTs(j['updatedAt']),
      deletedAt: _parseTsOrNull(j['deletedAt']),
      isDirty: dirty,
      name: j['name'] as String,
      kind: j['kind'] as String,
      color: j['color'] as String,
      icon: j['icon'] as String?,
      sortOrder: (j['sortOrder'] as num).toInt(),
      systemKey: j['systemKey'] as String?,
      isArchived: j['isArchived'] as bool,
      // Backup/server lama belum punya kolom ini.
      parentId: j['parentId'] as String?,
    );

Map<String, dynamic> transactionToJson(MoneyTx t) => {
  ..._base(t.id, t.createdAt, t.updatedAt, t.deletedAt),
  'type': t.type,
  'amount': t.amount,
  'walletId': t.walletId,
  'toWalletId': t.toWalletId,
  'categoryId': t.categoryId,
  'note': t.note,
  'occurredAt': _ts(t.occurredAt),
  'localDate': t.localDate,
};

MoneyTx transactionFromJson(Map<String, dynamic> j, {bool dirty = false}) =>
    MoneyTx(
      id: j['id'] as String,
      createdAt: _parseTs(j['createdAt']),
      updatedAt: _parseTs(j['updatedAt']),
      deletedAt: _parseTsOrNull(j['deletedAt']),
      isDirty: dirty,
      type: j['type'] as String,
      amount: (j['amount'] as num).toInt(),
      walletId: j['walletId'] as String,
      toWalletId: j['toWalletId'] as String?,
      categoryId: j['categoryId'] as String?,
      note: j['note'] as String?,
      occurredAt: _parseTs(j['occurredAt']),
      localDate: j['localDate'] as String,
    );

Map<String, dynamic> budgetToJson(Budget b) => {
  ..._base(b.id, b.createdAt, b.updatedAt, b.deletedAt),
  'categoryId': b.categoryId,
  'amount': b.amount,
  'startMonth': b.startMonth,
};

Budget budgetFromJson(Map<String, dynamic> j, {bool dirty = false}) => Budget(
  id: j['id'] as String,
  createdAt: _parseTs(j['createdAt']),
  updatedAt: _parseTs(j['updatedAt']),
  deletedAt: _parseTsOrNull(j['deletedAt']),
  isDirty: dirty,
  categoryId: j['categoryId'] as String,
  amount: (j['amount'] as num).toInt(),
  startMonth: j['startMonth'] as String,
);

Map<String, dynamic> entryToJson(JournalEntry e) => {
  ..._base(e.id, e.createdAt, e.updatedAt, e.deletedAt),
  'entryDate': e.entryDate,
  'entryTime': e.entryTime,
  'mood': e.mood,
  'title': e.title,
  'body': e.body,
  // Lokal disimpan sebagai string JSON, di API sebagai array.
  'tags': e.tags == null ? <String>[] : _decodeTags(e.tags!),
  'audioPath': e.audioPath,
  'audioDurationMs': e.audioDurationMs,
  'audioTranscript': e.audioTranscript,
};

JournalEntry entryFromJson(Map<String, dynamic> j, {bool dirty = false}) {
  final tags = ((j['tags'] as List?) ?? const []).cast<String>();
  return JournalEntry(
    id: j['id'] as String,
    createdAt: _parseTs(j['createdAt']),
    updatedAt: _parseTs(j['updatedAt']),
    deletedAt: _parseTsOrNull(j['deletedAt']),
    isDirty: dirty,
    entryDate: j['entryDate'] as String,
    entryTime: j['entryTime'] as String?,
    mood: (j['mood'] as num?)?.toInt(),
    title: j['title'] as String?,
    body: j['body'] as String?,
    tags: tags.isEmpty ? null : _encodeTags(tags),
    audioPath: j['audioPath'] as String?,
    audioDurationMs: (j['audioDurationMs'] as num?)?.toInt(),
    audioTranscript: j['audioTranscript'] as String?,
  );
}

List<String> _decodeTags(String json) =>
    (jsonDecode(json) as List).cast<String>();
String _encodeTags(List<String> tags) => jsonEncode(tags);

Map<String, dynamic> wishlistToJson(Wishlist w) => {
  ..._base(w.id, w.createdAt, w.updatedAt, w.deletedAt),
  'title': w.title,
  'targetAmount': w.targetAmount,
  'savedAmount': w.savedAmount,
  'targetMonths': w.targetMonths,
  'targetDate': w.targetDate,
  'walletId': w.walletId,
  'notes': w.notes,
  'isFulfilled': w.isFulfilled,
};

Wishlist wishlistFromJson(Map<String, dynamic> j, {bool dirty = false}) =>
    Wishlist(
      id: j['id'] as String,
      createdAt: _parseTs(j['createdAt']),
      updatedAt: _parseTs(j['updatedAt']),
      deletedAt: _parseTsOrNull(j['deletedAt']),
      isDirty: dirty,
      title: j['title'] as String,
      targetAmount: (j['targetAmount'] as num).toInt(),
      savedAmount: (j['savedAmount'] as num).toInt(),
      targetMonths: (j['targetMonths'] as num).toInt(),
      targetDate: j['targetDate'] as String?,
      walletId: j['walletId'] as String?,
      notes: j['notes'] as String?,
      isFulfilled: j['isFulfilled'] as bool,
    );

Map<String, dynamic> planToJson(DailyPlan p) => {
  ..._base(p.id, p.createdAt, p.updatedAt, p.deletedAt),
  'title': p.title,
  'planDate': p.planDate,
  'doneAt': p.doneAt == null ? null : _ts(p.doneAt!),
};

DailyPlan planFromJson(Map<String, dynamic> j, {bool dirty = false}) =>
    DailyPlan(
      id: j['id'] as String,
      createdAt: _parseTs(j['createdAt']),
      updatedAt: _parseTs(j['updatedAt']),
      deletedAt: _parseTsOrNull(j['deletedAt']),
      isDirty: dirty,
      title: j['title'] as String,
      planDate: j['planDate'] as String,
      doneAt: _parseTsOrNull(j['doneAt']),
    );

Map<String, dynamic> billToJson(Bill b) => {
  ..._base(b.id, b.createdAt, b.updatedAt, b.deletedAt),
  'title': b.title,
  'amount': b.amount,
  'dueDate': b.dueDate,
  'repeatInterval': b.repeatInterval,
  'walletId': b.walletId,
  'categoryId': b.categoryId,
  'isPaid': b.isPaid,
  'paidAt': b.paidAt == null ? null : _ts(b.paidAt!),
};

Bill billFromJson(Map<String, dynamic> j, {bool dirty = false}) => Bill(
  id: j['id'] as String,
  createdAt: _parseTs(j['createdAt']),
  updatedAt: _parseTs(j['updatedAt']),
  deletedAt: _parseTsOrNull(j['deletedAt']),
  isDirty: dirty,
  title: j['title'] as String,
  amount: (j['amount'] as num).toInt(),
  dueDate: j['dueDate'] as String,
  repeatInterval: j['repeatInterval'] as String?,
  walletId: j['walletId'] as String?,
  categoryId: j['categoryId'] as String?,
  isPaid: j['isPaid'] as bool,
  paidAt: _parseTsOrNull(j['paidAt']),
);

Map<String, dynamic> attachmentToJson(Attachment a) => {
  ..._base(a.id, a.createdAt, a.updatedAt, a.deletedAt),
  'entryId': a.entryId,
  'transactionId': a.transactionId,
  'localPath': a.localPath,
  'remoteKey': a.remoteKey,
  'mimeType': a.mimeType,
  'sizeBytes': a.sizeBytes,
  'width': a.width,
  'height': a.height,
};

Attachment attachmentFromJson(Map<String, dynamic> j, {bool dirty = false}) =>
    Attachment(
      id: j['id'] as String,
      createdAt: _parseTs(j['createdAt']),
      updatedAt: _parseTs(j['updatedAt']),
      deletedAt: _parseTsOrNull(j['deletedAt']),
      isDirty: dirty,
      entryId: j['entryId'] as String?,
      transactionId: j['transactionId'] as String?,
      localPath: j['localPath'] as String?,
      remoteKey: j['remoteKey'] as String?,
      mimeType: j['mimeType'] as String,
      sizeBytes: (j['sizeBytes'] as num).toInt(),
      width: (j['width'] as num?)?.toInt(),
      height: (j['height'] as num?)?.toInt(),
    );

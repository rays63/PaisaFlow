/// Telling the app which column is which, for a bank it has never seen.
///
/// Paisa Flow recognises the statements it has been shown. A bank it
/// hasn't — or a sheet somebody keeps by hand — used to be a code change.
/// With a mapping it is a one-minute job the user does once: point at the
/// date column, the description, and the money. The mapping is kept under
/// a name and offered again the next time a file with the same header
/// arrives, so the second statement just imports.
library;

/// What a column holds. [ignore] is every other column in the file.
enum ColumnRole {
  date,
  description,

  /// Money out and money in, in two columns.
  debit,
  credit,

  /// Money out and in in one column, told apart by the sign.
  amount,
  balance,
  reference,
  ignore,
}

class ColumnMap {
  const ColumnMap({
    required this.id,
    required this.name,
    required this.signature,
    required this.headerRow,
    required this.date,
    this.description,
    this.debit,
    this.credit,
    this.amount,
    this.outIsNegative = true,
    this.balance,
    this.reference,
  });

  final String id;

  /// What the user called it: "Machhapuchchhre", "Shop ledger".
  final String name;

  /// Fingerprint of the header row, so the same layout is recognised next
  /// time. See [signatureOf].
  final String signature;

  /// Row the headings are on. -1 when the file has no heading row and the
  /// data starts at the top.
  final int headerRow;

  final int date;
  final int? description;
  final int? debit;
  final int? credit;

  /// One signed column instead of [debit] and [credit].
  final int? amount;

  /// In [amount], whether a negative number means money out. Some banks
  /// write withdrawals as positive and deposits as negative.
  final bool outIsNegative;

  final int? balance;
  final int? reference;

  /// The first row that holds data rather than headings.
  int get firstDataRow => headerRow + 1;

  /// A mapping has to say where the date is and where the money is.
  bool get usable =>
      date >= 0 && (amount != null || debit != null || credit != null);

  /// What [role] is currently pointed at, or null.
  int? columnFor(ColumnRole role) => switch (role) {
    ColumnRole.date => date,
    ColumnRole.description => description,
    ColumnRole.debit => debit,
    ColumnRole.credit => credit,
    ColumnRole.amount => amount,
    ColumnRole.balance => balance,
    ColumnRole.reference => reference,
    ColumnRole.ignore => null,
  };

  /// What [column] is being used for.
  ColumnRole roleOf(int column) {
    for (final role in ColumnRole.values) {
      if (role != ColumnRole.ignore && columnFor(role) == column) return role;
    }
    return ColumnRole.ignore;
  }

  /// Points [role] at [column], clearing whatever else pointed there and
  /// keeping the two ways of saying an amount apart: choosing a single
  /// amount column drops debit and credit, and the other way round.
  ColumnMap assign(ColumnRole role, int? column) {
    final cleared = column == null
        ? this
        : ColumnMap(
            id: id,
            name: name,
            signature: signature,
            headerRow: headerRow,
            date: date == column ? -1 : date,
            description: description == column ? null : description,
            debit: debit == column ? null : debit,
            credit: credit == column ? null : credit,
            amount: amount == column ? null : amount,
            outIsNegative: outIsNegative,
            balance: balance == column ? null : balance,
            reference: reference == column ? null : reference,
          );
    // Money is said one way or the other, never both: a single signed
    // column, or a pair of them.
    final pair = role == ColumnRole.debit || role == ColumnRole.credit;
    final single = role == ColumnRole.amount;
    final chose = column != null;
    return ColumnMap(
      id: cleared.id,
      name: cleared.name,
      signature: cleared.signature,
      headerRow: cleared.headerRow,
      date: role == ColumnRole.date ? (column ?? -1) : cleared.date,
      description: role == ColumnRole.description
          ? column
          : cleared.description,
      debit: role == ColumnRole.debit
          ? column
          : (single && chose ? null : cleared.debit),
      credit: role == ColumnRole.credit
          ? column
          : (single && chose ? null : cleared.credit),
      amount: single ? column : (pair && chose ? null : cleared.amount),
      outIsNegative: cleared.outIsNegative,
      balance: role == ColumnRole.balance ? column : cleared.balance,
      reference: role == ColumnRole.reference ? column : cleared.reference,
    );
  }

  ColumnMap copyWith({
    String? name,
    int? headerRow,
    bool? outIsNegative,
    String? signature,
  }) => ColumnMap(
    id: id,
    name: name ?? this.name,
    signature: signature ?? this.signature,
    headerRow: headerRow ?? this.headerRow,
    date: date,
    description: description,
    debit: debit,
    credit: credit,
    amount: amount,
    outIsNegative: outIsNegative ?? this.outIsNegative,
    balance: balance,
    reference: reference,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'signature': signature,
    'headerRow': headerRow,
    'date': date,
    'description': ?description,
    'debit': ?debit,
    'credit': ?credit,
    'amount': ?amount,
    if (!outIsNegative) 'outIsNegative': false,
    'balance': ?balance,
    'reference': ?reference,
  };

  factory ColumnMap.fromJson(Map<String, Object?> json) => ColumnMap(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    signature: json['signature'] as String? ?? '',
    headerRow: (json['headerRow'] as num?)?.toInt() ?? 0,
    date: (json['date'] as num?)?.toInt() ?? -1,
    description: (json['description'] as num?)?.toInt(),
    debit: (json['debit'] as num?)?.toInt(),
    credit: (json['credit'] as num?)?.toInt(),
    amount: (json['amount'] as num?)?.toInt(),
    outIsNegative: json['outIsNegative'] as bool? ?? true,
    balance: (json['balance'] as num?)?.toInt(),
    reference: (json['reference'] as num?)?.toInt(),
  );
}

/// A fingerprint of the heading row, so a second statement from the same
/// bank is recognised without asking again. Only the letters count, so
/// "Txn Date" and "TXN DATE " are the same heading.
String signatureOf(List<List<String>> rows, int headerRow) {
  if (headerRow < 0 || headerRow >= rows.length) {
    // No headings to go on; the shape of the file is all there is.
    final width = rows.isEmpty
        ? 0
        : rows.map((row) => row.length).reduce((a, b) => a > b ? a : b);
    return 'cols:$width';
  }
  final cells = rows[headerRow].map(
    (cell) => cell.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), ''),
  );
  return cells.join('|');
}

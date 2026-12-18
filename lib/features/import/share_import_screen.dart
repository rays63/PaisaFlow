import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/format.dart';
import '../../core/shared_statements.dart';
import '../../data/app_store.dart';
import '../../data/import_parser.dart';
import '../../data/models.dart';
import '../../l10n/l10n.dart';
import '../../theme/tokens.dart';
import '../../widgets/account_type.dart';
import '../../widgets/pf.dart';
import '../../widgets/store_sheets.dart';
import '../books/book_form_screen.dart';
import 'import_preview_screen.dart';
import 'statement_password.dart';

/// A statement shared into the app from somewhere else — an email, Files,
/// a bank's own app — on its way to the usual Review import screen.
///
/// The one thing the share sheet can't say is which account the statement
/// belongs to, so that is all this screen asks. It reads each file, says
/// which bank or wallet it thinks the file came from, pre-selects the
/// account it has sent that statement to before, and gets out of the way.
class ShareImportScreen extends StatefulWidget {
  const ShareImportScreen({super.key, required this.files});

  /// What the share sheet handed over, already copied into the app's own
  /// storage.
  final List<SharedStatement> files;

  @override
  State<ShareImportScreen> createState() => _ShareImportScreenState();
}

/// `0415750935010001` → `••0001`. The last four digits are enough to
/// recognise an account by, and all a line of text has room for.
String _maskedAccount(String account) => account.length <= 4
    ? account
    : '••${account.substring(account.length - 4)}';

/// File types the importer can read. A share sheet is free to ignore the
/// filter it was given, so the extension is checked again here.
const _readable = {'pdf', 'xls', 'xlsx', 'csv', 'tsv'};

/// One shared file, read and waiting for an account.
class _Share {
  _Share({required this.file, required this.statement, this.bookId});

  final SharedStatement file;
  ParsedStatement statement;

  /// The account the user has settled on, or that was matched for them.
  String? bookId;

  /// Send statements like this one straight to [bookId] next time.
  bool remember = true;
}

class _ShareImportScreenState extends State<ShareImportScreen> {
  bool reading = true;
  bool saving = false;

  /// Files that were read, each waiting for an account.
  final List<_Share> shares = [];

  /// Files that couldn't be used, one message each.
  final List<String> problems = [];

  @override
  void initState() {
    super.initState();
    // After the first frame so a password prompt has a screen to sit on.
    WidgetsBinding.instance.addPostFrameCallback((_) => _readAll());
  }

  @override
  void dispose() {
    // Whatever happened, the app's copies are nobody's business now.
    for (final file in widget.files) {
      file.discard();
    }
    super.dispose();
  }

  Future<void> _readAll() async {
    final store = AppScope.read(context);
    final l = context.l10n;
    for (final file in widget.files) {
      if (!mounted) return;
      if (!_readable.contains(file.extension)) {
        problems.add(
          l.importWrongFileType(
            file.name,
            _readable.map((ext) => '.$ext').join(', '),
          ),
        );
        continue;
      }
      final bytes = await file.read();
      if (!mounted) return;
      if (bytes == null || bytes.isEmpty) {
        problems.add(l.importFileUnreadable(file.name));
        continue;
      }
      try {
        final statement = await _read(file, bytes, store);
        if (!mounted) return;
        if (statement == null) {
          problems.add(l.importPasswordSkipped(file.name));
        } else if (statement.rows.isEmpty) {
          problems.add(
            file.isPdf
                ? l.importNoEntriesPdf(file.name)
                : l.importNoEntriesXls(file.name),
          );
        } else {
          shares.add(
            _Share(
              file: file,
              statement: statement,
              bookId: store.statementAccountFor(statement),
            ),
          );
        }
      } on SummaryReportException {
        problems.add(l.importSummaryReport(file.name));
      } catch (exception) {
        problems.add(l.importReadError(file.name, exception.toString()));
      }
    }
    if (mounted) setState(() => reading = false);
  }

  /// Reads one file, asking for its password while it is locked. Null when
  /// the user backs out of the password prompt, which skips that file.
  ///
  /// The rows start out belonging to no account: which account they go to
  /// is the question this screen exists to ask.
  Future<ParsedStatement?> _read(
    SharedStatement file,
    List<int> bytes,
    AppStore store,
  ) async {
    String? password;
    while (true) {
      // Let the progress indicator paint before the synchronous parse.
      await Future<void>.delayed(const Duration(milliseconds: 16));
      try {
        if (file.isPdf) {
          return ImportParser.readPdf(
            fileName: file.name,
            bookId: '',
            bytes: bytes,
            password: password,
          );
        }
        final statement = ImportParser.readXls(
          fileName: file.name,
          bookId: '',
          bytes: bytes,
        );
        // A layout nothing recognises, but one the user has taught the
        // importer before. Teaching a new one stays on the Import screen:
        // it is a sit-down job, not something to meet mid-share.
        if (statement.rows.isEmpty) {
          final rows = ImportParser.readTable(bytes);
          final known = rows == null ? null : store.columnMapFit(rows);
          if (rows != null && known != null) {
            final mapped = ImportParser.readMapped(
              fileName: file.name,
              bookId: '',
              rows: rows,
              map: known,
            );
            if (mapped.rows.isNotEmpty) return mapped;
          }
        }
        return statement;
      } on PdfPasswordException catch (locked) {
        if (!mounted) return null;
        password = await askStatementPassword(
          context,
          fileName: file.name,
          wrongPassword: locked.wrongPassword,
        );
        if (password == null || !mounted) return null;
      }
    }
  }

  Future<void> _pickAccount(_Share share) async {
    final store = AppScope.read(context);
    final picked = await pickBook(
      context,
      selected: share.bookId ?? store.booksByRecent.firstOrNull?.id ?? '',
    );
    if (picked != null && mounted) setState(() => share.bookId = picked);
  }

  Future<void> _newAccount(_Share share) async {
    final id = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const BookFormScreen(popWithId: true)),
    );
    if (id != null && mounted) setState(() => share.bookId = id);
  }

  /// Sends every file to the account it was given, one account at a time.
  Future<void> _review() async {
    if (saving || shares.any((share) => share.bookId == null)) return;
    setState(() => saving = true);
    final store = AppScope.read(context);
    final navigator = Navigator.of(context);
    try {
      for (final share in shares) {
        if (!await _confirmAccount(share, store)) {
          if (mounted) setState(() => saving = false);
          return;
        }
      }
      // Files sharing an account are reviewed together, so a day both
      // statements cover is only imported once.
      final byAccount = <String, List<ParsedStatement>>{};
      for (final share in shares) {
        final bookId = share.bookId!;
        if (share.remember) {
          await store.rememberStatementAccount(share.statement, bookId);
        }
        byAccount
            .putIfAbsent(bookId, () => [])
            .add(share.statement.inBook(bookId));
      }
      if (!mounted) return;
      final queue = [
        for (final MapEntry(key: bookId, value: statements)
            in byAccount.entries)
          (bookId: bookId, batch: store.previewBatch(bookId, statements)),
      ];
      final first = queue.first;
      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (_) => ImportPreviewScreen(
            bookId: first.bookId,
            batch: first.batch,
            problems: problems,
            queued: queue.skip(1).toList(),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  /// Checks a statement that plainly names one bank isn't about to land in
  /// another account. Never blocks — it only makes the likely mistake hard
  /// to make by accident. False when the user backs out.
  Future<bool> _confirmAccount(_Share share, AppStore store) async {
    final source = share.statement.source;
    final suggested = store.statementAccountFor(share.statement);
    if (source == null || suggested == null || suggested == share.bookId) {
      return true;
    }
    final chosen = store.bookById(share.bookId!);
    final expected = store.bookById(suggested);
    if (chosen == null || expected == null) return true;
    final l = context.l10n;
    final c = context.pf;
    final answer = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          l.shareWrongAccountTitle(source),
          style: pfText(19, weight: w900),
        ),
        content: Text(
          l.shareWrongAccountBody(
            chosen.name,
            share.statement.rows.length,
            expected.name,
          ),
          style: pfText(14, weight: w700, color: c.sub, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, share.bookId),
            child: Text(
              l.shareKeepAccount(chosen.name),
              style: pfText(14, color: c.sub),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, suggested),
            child: Text(
              l.shareUseAccount(expected.name),
              style: pfText(14, color: c.cashIn),
            ),
          ),
        ],
      ),
    );
    if (answer == null || !mounted) return false;
    share.bookId = answer;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.watch(context);
    final l = context.l10n;
    final ready = shares.isNotEmpty && shares.every((s) => s.bookId != null);
    final waiting = shares.firstWhere(
      (s) => s.bookId == null,
      orElse: () => shares.isEmpty ? _missing : shares.first,
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: pagePadding,
              child: PfHeader(
                title: reading || shares.length < 2
                    ? l.shareImportTitle
                    : l.shareImportTitleMany(shares.length),
                subtitle: l.shareImportSubtitle,
                close: true,
              ),
            ),
            Expanded(
              child: reading
                  ? const _Reading()
                  : shares.isEmpty
                  ? _CannotImport(problems: problems)
                  : _body(store),
            ),
            if (!reading && shares.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: [
                    if (!ready)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          l.sharePickAccountFor(waiting.file.name),
                          textAlign: TextAlign.center,
                          style: pfText(
                            12.5,
                            weight: w800,
                            color: context.pf.gold,
                          ),
                        ),
                      ),
                    PfButton(
                      label: shares.length == 1
                          ? l.importReviewTitle
                          : l.shareReviewMany(shares.length),
                      trailingIcon: LucideIcons.arrowRight,
                      onPressed: ready && !saving ? _review : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppStore store) {
    final single = shares.length == 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      children: [
        for (final share in shares) ...[
          _FileCard(
            share: share,
            store: store,
            // One file gets the accounts laid out in full: it is the
            // common share, and one tap beats opening a sheet to choose.
            inline: single,
            onPick: () => _pickAccount(share),
            onNew: () => _newAccount(share),
            onChoose: (id) => setState(() => share.bookId = id),
            onRemember: (value) => setState(() => share.remember = value),
          ),
          const SizedBox(height: 14),
        ],
        if (problems.isNotEmpty) ...[
          PfErrorBanner(problems.join('\n')),
          const SizedBox(height: 14),
        ],
        if (!single) _Tip(LucideIcons.info, context.l10n.shareEachInTurn),
      ],
    );
  }
}

/// Stands in while nothing has been read, so the button area can ask for
/// an account without a special case for "there are no files".
final _missing = _Share(
  file: const SharedStatement(name: '', path: ''),
  statement: const ParsedStatement(
    fileName: '',
    format: '',
    rows: [],
    ignored: [],
  ),
);

class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(color: c.pri, strokeWidth: 3),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.shareReading,
            style: pfText(14, weight: w800, color: c.sub),
          ),
        ],
      ),
    );
  }
}

/// One shared file: what it is, where it came from, and where it is going.
class _FileCard extends StatelessWidget {
  const _FileCard({
    required this.share,
    required this.store,
    required this.inline,
    required this.onPick,
    required this.onNew,
    required this.onChoose,
    required this.onRemember,
  });

  final _Share share;
  final AppStore store;
  final bool inline;
  final VoidCallback onPick;
  final VoidCallback onNew;
  final ValueChanged<String> onChoose;
  final ValueChanged<bool> onRemember;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final statement = share.statement;
    final pdf = share.file.isPdf;
    final chosen = share.bookId == null ? null : store.bookById(share.bookId!);
    final matched = store.remembersStatement(statement);
    return PfCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PfIconTile(
                icon: pdf ? LucideIcons.fileText : LucideIcons.fileSpreadsheet,
                background: pdf ? c.outSoft : c.soft,
                foreground: pdf ? c.cashOut : c.cashIn,
                size: 46,
                radius: 15,
                iconSize: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      share.file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: pfText(15, weight: w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.shareFileLines(statement.format, statement.rows.length),
                      style: pfText(12, weight: w700, color: c.sub),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Detected(statement: statement, matched: matched),
          const SizedBox(height: 12),
          if (inline)
            _AccountList(
              store: store,
              selected: share.bookId,
              onChoose: onChoose,
            )
          else
            PfSmallButton(
              label: chosen == null
                  ? l.sharePickAccount
                  : l.shareIntoAccount(chosen.name),
              icon: chosen == null
                  ? LucideIcons.circleAlert
                  : accountTypeIcon(chosen.accountType),
              onPressed: onPick,
            ),
          const SizedBox(height: 10),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onNew,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(LucideIcons.plus, size: 17, color: c.sub),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.shareNewAccount,
                      style: pfText(13, weight: w900, color: c.sub),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (statement.accountKey != null) ...[
            const SizedBox(height: 2),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onRemember(!share.remember),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: share.remember,
                      onChanged: (value) => onRemember(value ?? false),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        statement.account == null
                            ? l.shareRememberSource(statement.source!)
                            : l.shareRemember(
                                statement.source!,
                                _maskedAccount(statement.account!),
                              ),
                        style: pfText(
                          12.5,
                          weight: w800,
                          color: c.sub,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// What the file says it is: a bank and account it recognises, a bank it
/// recognises on its own, or nothing it can tell.
class _Detected extends StatelessWidget {
  const _Detected({required this.statement, required this.matched});

  final ParsedStatement statement;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    final source = statement.source;
    final (icon, label, background, foreground) = switch (source) {
      null => (
        LucideIcons.circleHelp,
        l.shareUnknownSource,
        c.goldSoft,
        c.gold,
      ),
      _ when matched => (
        LucideIcons.history,
        l.shareKnownSource(_named(source, statement.account)),
        c.soft,
        c.cashIn,
      ),
      _ => (
        LucideIcons.sparkles,
        l.shareLooksLike(_named(source, statement.account)),
        c.soft,
        c.cashIn,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              style: pfText(12, weight: w900, color: foreground),
            ),
          ),
        ],
      ),
    );
  }

  /// `NIC Asia · ••4521`, or just the bank when the statement doesn't
  /// print a number anywhere the parser can read it.
  static String _named(String source, String? account) =>
      account == null ? source : '$source · ${_maskedAccount(account)}';
}

/// The accounts, laid out in full, for the one-file share.
class _AccountList extends StatelessWidget {
  const _AccountList({
    required this.store,
    required this.selected,
    required this.onChoose,
  });

  final AppStore store;
  final String? selected;
  final ValueChanged<String> onChoose;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final books = store.booksByRecent;
    return RadioGroup<String>(
      groupValue: selected,
      onChanged: (value) {
        if (value != null) onChoose(value);
      },
      child: Column(
        children: [
          for (final book in books)
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChoose(book.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: book.id == selected ? c.soft : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    PfIconTile(
                      icon: accountTypeIcon(book.accountType),
                      background: Color(book.colorValue),
                      foreground: Colors.white,
                      size: 34,
                      radius: 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            book.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pfText(14.5, weight: w800),
                          ),
                          Text(
                            '${accountTypeLabel(context.l10n, book.accountType)}'
                            ' · ${money(store.balanceFor(book.id), book.currency)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: pfText(12, weight: w700, color: c.sub),
                          ),
                        ],
                      ),
                    ),
                    Radio<String>(
                      value: book.id,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nothing in the share could be imported.
class _CannotImport extends StatelessWidget {
  const _CannotImport({required this.problems});

  final List<String> problems;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      children: [
        PfCard(
          radius: 24,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PfIconTile(
                icon: LucideIcons.fileX,
                background: c.card2,
                foreground: c.sub,
                size: 56,
                radius: 18,
                iconSize: 28,
              ),
              const SizedBox(height: 12),
              Text(l.shareCannotTitle, style: pfText(19, weight: w900)),
              const SizedBox(height: 6),
              Text(
                problems.isEmpty ? l.shareCannotBody : problems.join('\n'),
                style: pfText(14, weight: w700, color: c.sub, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            color: c.card2,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PfSectionLabel(l.shareWorksWith),
              const SizedBox(height: 10),
              _Tip(LucideIcons.fileText, l.importPdfBody),
              const SizedBox(height: 10),
              _Tip(LucideIcons.fileSpreadsheet, l.importXlsBody),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PfButton(
          label: l.close,
          style: PfButtonStyle.soft,
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.pf;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: c.ink),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: pfText(13.5, weight: w700, color: c.sub, height: 1.4),
          ),
        ),
      ],
    );
  }
}

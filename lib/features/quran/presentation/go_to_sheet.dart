import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/screen_header.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/formatting/digits.dart';
import '../domain/mushaf_pages.dart';
import '../domain/surah_meta.dart';

/// «انتقال»: سورة، جزء، صفحة، أو آية معيّنة. يُرجع الموضع المختار.
Future<AyahRef?> showGoToSheet(
  BuildContext context, {
  required int currentPage,
}) {
  return showModalBottomSheet<AyahRef>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .8,
      maxChildSize: .95,
      minChildSize: .5,
      builder: (_, controller) =>
          _GoToSheet(controller: controller, currentPage: currentPage),
    ),
  );
}

class _GoToSheet extends StatelessWidget {
  const _GoToSheet({required this.controller, required this.currentPage});

  final ScrollController controller;
  final int currentPage;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'سورة'),
              Tab(text: 'جزء'),
              Tab(text: 'صفحة'),
              Tab(text: 'آية'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView.builder(
                  controller: controller,
                  itemCount: kSurahs.length,
                  itemBuilder: (context, i) {
                    final s = kSurahs[i];
                    return ListTile(
                      leading: NumberBadge(digits(s.number)),
                      title: Text('سورة ${s.name}'),
                      subtitle: Text(
                        '${s.typeLabel} • ${digits(s.ayahCount)} آية • صفحة ${digits(s.startPage)}',
                      ),
                      onTap: () =>
                          Navigator.of(context).pop(AyahRef(s.number, 1)),
                    );
                  },
                ),
                ListView.builder(
                  itemCount: kJuzStarts.length,
                  itemBuilder: (context, i) {
                    final j = kJuzStarts[i];
                    return ListTile(
                      leading: NumberBadge(digits(j.juz), gold: true),
                      title: Text('الجزء ${digits(j.juz)}'),
                      subtitle: Text(
                        'سورة ${surahByNumber(j.surah).name} — الآية ${digits(j.ayah)}',
                      ),
                      onTap: () =>
                          Navigator.of(context).pop(AyahRef(j.surah, j.ayah)),
                    );
                  },
                ),
                _NumberEntry(
                  label: 'رقم الصفحة (من 1 إلى 604)',
                  max: kTotalPages,
                  initial: currentPage,
                  onSubmit: (n) =>
                      Navigator.of(context).pop(firstAyahOfPage(n)),
                ),
                const _AyahEntry(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NumberEntry extends StatefulWidget {
  const _NumberEntry({
    required this.label,
    required this.max,
    required this.initial,
    required this.onSubmit,
  });

  final String label;
  final int max;
  final int initial;
  final void Function(int) onSubmit;

  @override
  State<_NumberEntry> createState() => _NumberEntryState();
}

class _NumberEntryState extends State<_NumberEntry> {
  late final _c = TextEditingController(text: '${widget.initial}');
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go() {
    final n = int.tryParse(_c.text.trim());
    if (n == null || n < 1 || n > widget.max) {
      setState(() => _error = 'أدخل رقمًا من 1 إلى ${widget.max}');
      return;
    }
    widget.onSubmit(n);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            controller: _c,
            autofocus: false,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: widget.label,
              errorText: _error,
            ),
            onSubmitted: (_) => _go(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _go, child: const Text('انتقال')),
          ),
        ],
      ),
    );
  }
}

class _AyahEntry extends StatefulWidget {
  const _AyahEntry();

  @override
  State<_AyahEntry> createState() => _AyahEntryState();
}

class _AyahEntryState extends State<_AyahEntry> {
  int _surah = 2;
  final _c = TextEditingController(text: '255');
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _go() {
    final max = surahByNumber(_surah).ayahCount;
    final n = int.tryParse(_c.text.trim());
    if (n == null || n < 1 || n > max) {
      setState(() => _error = 'في هذه السورة ${digits(max)} آية');
      return;
    }
    Navigator.of(context).pop(AyahRef(_surah, n));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          DropdownButtonFormField<int>(
            initialValue: _surah,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'السورة'),
            items: [
              for (final s in kSurahs)
                DropdownMenuItem(
                  value: s.number,
                  child: Text('${digits(s.number)}. ${s.name}'),
                ),
            ],
            onChanged: (v) => setState(() {
              _surah = v ?? _surah;
              _error = null;
            }),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _c,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText:
                  'رقم الآية (من 1 إلى ${surahByNumber(_surah).ayahCount})',
              errorText: _error,
            ),
            onSubmitted: (_) => _go(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _go, child: const Text('انتقال')),
          ),
          const SizedBox(height: 8),
          Text('يُفتح المصحف على صفحة الآية.', style: context.text.caption),
        ],
      ),
    );
  }
}

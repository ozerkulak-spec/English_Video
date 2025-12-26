import 'dart:async';

import 'package:flutter/material.dart';

import 'admin_settings_service.dart';
import 'content_store.dart';
import 'text_normalizer.dart';
import 'user_sentence_item.dart';

class AdminScreen extends StatefulWidget {
  static const Color _bg = Color(0xFF0E0E0E);
  static const Color _primaryText = Color(0xFFFFFFFF);
  static const Color _secondaryText = Color(0xFF9E9E9E);
  static const Color _accent = Color(0xFFF5C542);
  static const Color _surface = Color(0xFF161616);
  static const Color _surface2 = Color(0xFF1C1C1C);

  final ContentStore store;

  const AdminScreen({
    super.key,
    required this.store,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminScreen._bg,
      appBar: AppBar(
        title: const Text('Admin', style: TextStyle(fontWeight: FontWeight.w600)),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AdminScreen._accent,
          labelColor: AdminScreen._accent,
          unselectedLabelColor: AdminScreen._secondaryText,
          tabs: const [
            Tab(text: 'Content'),
            Tab(text: 'Avatar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _ContentTab(store: widget.store),
          _AvatarTab(),
        ],
      ),
    );
  }
}

class _ContentTab extends StatefulWidget {
  final ContentStore store;

  const _ContentTab({required this.store});

  @override
  State<_ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<_ContentTab> {
  String _category = 'general';
  String _level = 'basic';
  String _profession = 'doctor';

  bool _loading = true;
  String? _error;
  List<ContentEntry> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final entries = await widget.store.getMergedEntries(
        category: _category,
        level: _category == 'general' ? _level : null,
        profession: _category == 'professional' ? _profession : null,
      );
      if (!mounted) return;
      setState(() {
        _items = entries;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load content.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminScreen._bg,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AdminScreen._accent,
        foregroundColor: Colors.black,
        onPressed: () async {
          final saved = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            backgroundColor: AdminScreen._bg,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
            ),
            builder: (_) => _SentenceEditorSheet(
              store: widget.store,
              initialCategory: _category,
              initialLevel: _level,
              initialProfession: _profession,
            ),
          );
          if (saved == true) {
            await _load();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _filters(),
              const SizedBox(height: 12),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : (_error != null)
                        ? Center(child: Text(_error!))
                        : _list(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filters() {
    return Container(
      decoration: BoxDecoration(
        color: AdminScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AdminScreen._surface2),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Category',
                  style: TextStyle(
                    color: AdminScreen._secondaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DropdownButton<String>(
                dropdownColor: AdminScreen._surface,
                value: _category,
                items: const [
                  DropdownMenuItem(value: 'general', child: Text('general')),
                  DropdownMenuItem(value: 'professional', child: Text('professional')),
                ],
                onChanged: (v) async {
                  if (v == null) return;
                  setState(() {
                    _category = v;
                  });
                  await _load();
                },
              ),
            ],
          ),
          if (_category == 'general')
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Level',
                    style: TextStyle(
                      color: AdminScreen._secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  dropdownColor: AdminScreen._surface,
                  value: _level,
                  items: const [
                    DropdownMenuItem(value: 'basic', child: Text('basic')),
                    DropdownMenuItem(value: 'intermediate', child: Text('intermediate')),
                    DropdownMenuItem(value: 'hard', child: Text('hard')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() {
                      _level = v;
                    });
                    await _load();
                  },
                ),
              ],
            ),
          if (_category == 'professional')
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Profession',
                    style: TextStyle(
                      color: AdminScreen._secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DropdownButton<String>(
                  dropdownColor: AdminScreen._surface,
                  value: _profession,
                  items: const [
                    DropdownMenuItem(value: 'doctor', child: Text('doctor')),
                    DropdownMenuItem(value: 'lawyer', child: Text('lawyer')),
                    DropdownMenuItem(value: 'engineer', child: Text('engineer')),
                    DropdownMenuItem(value: 'psychologist', child: Text('psychologist')),
                    DropdownMenuItem(value: 'developer', child: Text('developer')),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() {
                      _profession = v;
                    });
                    await _load();
                  },
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _list() {
    return ListView.separated(
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final entry = _items[i];
        final item = entry.item;

        final badge = item.category == 'general'
            ? 'general • ${item.level}'
            : 'professional • ${item.profession ?? ''}';

        return Container(
          decoration: BoxDecoration(
            color: AdminScreen._surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdminScreen._surface2),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AdminScreen._surface2,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AdminScreen._surface2),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: AdminScreen._secondaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: entry.isUser ? 'Edit' : 'Default content',
                    onPressed: entry.isUser
                        ? () async {
                            final existing = await widget.store.getUserItemById(entry.userId!);
                            if (!context.mounted) return;
                            if (existing == null) return;
                            final saved = await showModalBottomSheet<bool>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: AdminScreen._bg,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                              ),
                              builder: (_) => _SentenceEditorSheet(store: widget.store, existing: existing),
                            );
                            if (saved == true) {
                              await _load();
                            }
                          }
                        : null,
                    icon: Icon(entry.isUser ? Icons.edit : Icons.lock_outline, color: AdminScreen._secondaryText),
                  ),
                  IconButton(
                    tooltip: entry.isUser ? 'Delete' : 'Default content',
                    onPressed: entry.isUser
                        ? () async {
                            final id = entry.userId;
                            if (id == null) return;
                            await widget.store.deleteUserItem(id);
                            await _load();
                          }
                        : null,
                    icon: Icon(Icons.delete_outline, color: entry.isUser ? AdminScreen._secondaryText : AdminScreen._surface2),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item.textEn,
                style: const TextStyle(
                  color: AdminScreen._primaryText,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SentenceEditorSheet extends StatefulWidget {
  final ContentStore store;
  final UserSentenceItem? existing;

  final String? initialCategory;
  final String? initialLevel;
  final String? initialProfession;

  const _SentenceEditorSheet({
    required this.store,
    this.existing,
    this.initialCategory,
    this.initialLevel,
    this.initialProfession,
  });

  @override
  State<_SentenceEditorSheet> createState() => _SentenceEditorSheetState();
}

class _SentenceEditorSheetState extends State<_SentenceEditorSheet> {
  String _category = 'general';
  String _level = 'basic';
  String _profession = 'doctor';

  final TextEditingController _textEn = TextEditingController();
  final TextEditingController _acceptedEn = TextEditingController();
  final TextEditingController _acceptedTr = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    final existing = widget.existing;
    if (existing != null) {
      _category = existing.category;
      _level = existing.level;
      _profession = existing.profession ?? 'doctor';
      _textEn.text = existing.textEn;
      _acceptedEn.text = existing.acceptedEn.join('\n');
      _acceptedTr.text = existing.acceptedTr.join('\n');
      return;
    }

    if (widget.initialCategory != null) _category = widget.initialCategory!;
    if (widget.initialLevel != null) _level = widget.initialLevel!;
    if (widget.initialProfession != null) _profession = widget.initialProfession!;
  }

  @override
  void dispose() {
    _textEn.dispose();
    _acceptedEn.dispose();
    _acceptedTr.dispose();
    super.dispose();
  }

  int _defaultListenLimit() {
    if (_category == 'professional') return 5;
    switch (_level) {
      case 'basic':
        return 5;
      case 'intermediate':
        return 3;
      case 'hard':
        return 1;
    }
    return 3;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sentence',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 12),
              _row(
                label: 'Category',
                child: DropdownButton<String>(
                  dropdownColor: AdminScreen._surface,
                  value: _category,
                  items: const [
                    DropdownMenuItem(value: 'general', child: Text('general')),
                    DropdownMenuItem(value: 'professional', child: Text('professional')),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _category = v;
                    });
                  },
                ),
              ),
              if (_category == 'general')
                _row(
                  label: 'Level',
                  child: DropdownButton<String>(
                    dropdownColor: AdminScreen._surface,
                    value: _level,
                    items: const [
                      DropdownMenuItem(value: 'basic', child: Text('basic')),
                      DropdownMenuItem(value: 'intermediate', child: Text('intermediate')),
                      DropdownMenuItem(value: 'hard', child: Text('hard')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _level = v;
                      });
                    },
                  ),
                ),
              if (_category == 'professional')
                _row(
                  label: 'Profession',
                  child: DropdownButton<String>(
                    dropdownColor: AdminScreen._surface,
                    value: _profession,
                    items: const [
                      DropdownMenuItem(value: 'doctor', child: Text('doctor')),
                      DropdownMenuItem(value: 'lawyer', child: Text('lawyer')),
                      DropdownMenuItem(value: 'engineer', child: Text('engineer')),
                      DropdownMenuItem(value: 'psychologist', child: Text('psychologist')),
                      DropdownMenuItem(value: 'developer', child: Text('developer')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _profession = v;
                      });
                    },
                  ),
                ),
              const SizedBox(height: 12),
              TextField(
                controller: _textEn,
                style: const TextStyle(fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: 'text_en (required)',
                  filled: true,
                  fillColor: AdminScreen._surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AdminScreen._surface2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _acceptedEn,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: 'accepted_en (one per line)',
                  filled: true,
                  fillColor: AdminScreen._surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AdminScreen._surface2),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _acceptedTr,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: 'accepted_tr (one per line)',
                  filled: true,
                  fillColor: AdminScreen._surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AdminScreen._surface2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminScreen._accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ).copyWith(
                    overlayColor: const WidgetStatePropertyAll(Colors.black12),
                  ),
                  onPressed: _saving
                      ? null
                      : () async {
                          final text = _textEn.text.trim();
                          if (text.isEmpty) return;

                          setState(() {
                            _saving = true;
                          });

                          final en = TextNormalizer.normalizeLines(_acceptedEn.text);
                          final tr = TextNormalizer.normalizeLines(_acceptedTr.text);
                          final category = _category;
                          final level = category == 'general' ? _level : 'basic';
                          final profession = category == 'professional' ? _profession : null;

                          final id = widget.existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString();

                          final item = UserSentenceItem(
                            id: id,
                            category: category,
                            level: level,
                            profession: profession,
                            textEn: text,
                            acceptedEn: en,
                            acceptedTr: tr,
                            listenLimit: _defaultListenLimit(),
                          );

                          await widget.store.upsertUserItem(item);

                          if (!mounted) return;
                          Navigator.of(context).pop(true);
                        },
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                        )
                      : const Text('Save', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AdminScreen._secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AvatarTab extends StatefulWidget {
  @override
  State<_AvatarTab> createState() => _AvatarTabState();
}

class _AvatarTabState extends State<_AvatarTab> {
  String _selected = 'default';
  bool _talking = false;
  Timer? _timer;
  bool _toggle = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final set = await AdminSettingsService.getAvatarSet();
    if (!mounted) return;
    setState(() {
      _selected = set;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _assetForIdle() => 'assets/avatars/${_selected}_idle.png';
  String _assetForTalk1() => 'assets/avatars/${_selected}_talk_1.png';
  String _assetForTalk2() => 'assets/avatars/${_selected}_talk_2.png';

  String _assetForPreview() {
    if (!_talking) return _assetForIdle();
    return _toggle ? _assetForTalk1() : _assetForTalk2();
  }

  Future<void> _previewTalk() async {
    _timer?.cancel();
    setState(() {
      _talking = true;
      _toggle = true;
    });

    _timer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!mounted) return;
      setState(() {
        _toggle = !_toggle;
      });
    });

    await Future<void>.delayed(const Duration(seconds: 2));
    _timer?.cancel();
    if (!mounted) return;
    setState(() {
      _talking = false;
      _toggle = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminScreen._bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              Center(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: AdminScreen._surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AdminScreen._surface2),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Image.asset(
                    _assetForPreview(),
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Icon(Icons.person, size: 88, color: AdminScreen._secondaryText),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: AdminScreen._surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AdminScreen._surface2),
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Avatar set',
                        style: TextStyle(
                          color: AdminScreen._secondaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    DropdownButton<String>(
                      dropdownColor: AdminScreen._surface,
                      value: _selected,
                      items: AdminSettingsService.avatarSets
                          .map((s) => DropdownMenuItem<String>(value: s, child: Text(s)))
                          .toList(growable: false),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _selected = v;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminScreen._accent,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ).copyWith(
                    overlayColor: const WidgetStatePropertyAll(Colors.black12),
                  ),
                  onPressed: () async {
                    await AdminSettingsService.setAvatarSet(_selected);
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved')),
                    );
                  },
                  child: const Text('Save avatar', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminScreen._surface,
                    foregroundColor: AdminScreen._primaryText,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ).copyWith(
                    overlayColor: const WidgetStatePropertyAll(Colors.white10),
                  ),
                  onPressed: _previewTalk,
                  child: const Text('Preview talk (2s)', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

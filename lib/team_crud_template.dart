import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

// -----------------------------------------------------------------------------
// STEP 3 — CUSTOMIZATION ZONE
// Change these six values to match your team's app idea and identity.
// -----------------------------------------------------------------------------
const String appTitle = 'HabitHero';
const String itemNoun = 'habit';
const String inputHintText = 'Example: Read for 15 minutes';
const IconData itemIcon = Icons.check_circle_outline_rounded;
const Color themeColor = Color(0xFF6750A4);
const List<String> itemCategories = <String>[
  'Wellness',
  'Learning',
  'Personal',
];

const String _userStorageKey = 'habithero_user_name';
const String _itemsStorageKey = 'habithero_items_v1';
const String _allCategoriesLabel = 'All';

/// Root application. The gate remembers the signed-in display name locally.
class TeamCrudApp extends StatelessWidget {
  const TeamCrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: themeColor),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        appBarTheme: const AppBarTheme(centerTitle: false),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFE5E1EC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: themeColor, width: 1.6),
          ),
        ),
      ),
      home: const WelcomeGate(),
    );
  }
}

// -----------------------------------------------------------------------------
// TIER 1 — WELCOME / LOGIN GATE
// This lightweight gate asks for a display name and remembers it on the device.
// -----------------------------------------------------------------------------
class WelcomeGate extends StatefulWidget {
  const WelcomeGate({super.key});

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> {
  String? _userName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _userName = preferences.getString(_userStorageKey);
      _isLoading = false;
    });
  }

  Future<void> _signIn(String name) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_userStorageKey, name);
    if (!mounted) return;
    setState(() => _userName = name);
  }

  Future<void> _signOut() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_userStorageKey);
    if (!mounted) return;
    setState(() => _userName = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_userName == null) {
      return WelcomeScreen(onContinue: _signIn);
    }

    return DashboardScreen(
      userName: _userName!,
      onSignOut: _signOut,
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({required this.onContinue, super.key});

  final ValueChanged<String> onContinue;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _continue() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name first.')),
      );
      return;
    }
    widget.onContinue(name);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(itemIcon, size: 42, color: colorScheme.primary),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Welcome to $appTitle',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Small steps make a big difference. Sign in with your name to organize your $itemNoun list.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _continue(),
                    decoration: const InputDecoration(
                      labelText: 'Your name',
                      hintText: 'Enter your name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _continue,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Continue'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Your name and list are saved locally on this device.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// TIER 2 — DASHBOARD WITH DYNAMIC CRUD
// Create, read, update, and delete records. SharedPreferences keeps them saved.
// -----------------------------------------------------------------------------
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.userName,
    required this.onSignOut,
    super.key,
  });

  final String userName;
  final VoidCallback onSignOut;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<HabitEntry> _items = <HabitEntry>[];
  bool _isLoading = true;
  String _selectedCategory = _allCategoriesLabel;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    final preferences = await SharedPreferences.getInstance();
    final savedData = preferences.getString(_itemsStorageKey);
    final restoredItems = <HabitEntry>[];

    if (savedData != null && savedData.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedData);
        if (decoded is List) {
          for (final record in decoded) {
            if (record is Map<String, dynamic>) {
              restoredItems.add(HabitEntry.fromJson(record));
            } else if (record is Map) {
              restoredItems.add(
                HabitEntry.fromJson(Map<String, dynamic>.from(record)),
              );
            }
          }
        }
      } on FormatException {
        // Ignore corrupted local data and let the user start with an empty list.
      } catch (_) {
        // Keep the app usable even if an old saved record has an invalid shape.
      }
    }

    if (!mounted) return;
    setState(() {
      _items
        ..clear()
        ..addAll(restoredItems);
      _isLoading = false;
    });
  }

  Future<void> _saveItems() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((entry) => entry.toJson()).toList());
    await preferences.setString(_itemsStorageKey, encoded);
  }

  List<HabitEntry> get _visibleItems {
    if (_selectedCategory == _allCategoriesLabel) return _items;
    return _items
        .where((entry) => entry.category == _selectedCategory)
        .toList();
  }

  void _openEditor({HabitEntry? entry}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return ItemEditorSheet(
          existingEntry: entry,
          onSave: (title, category) {
            setState(() {
              if (entry == null) {
                _items.insert(
                  0,
                  HabitEntry(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title,
                    category: category,
                    createdAt: DateTime.now(),
                  ),
                );
              } else {
                final index = _items.indexWhere((item) => item.id == entry.id);
                if (index != -1) {
                  _items[index] = entry.copyWith(
                    title: title,
                    category: category,
                  );
                }
              }
            });
            unawaited(_saveItems());
          },
        );
      },
    );
  }

  Future<void> _deleteEntry(HabitEntry entry) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete this $itemNoun?'),
        content: const Text('This item will be removed from your saved list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !mounted) return;
    setState(() => _items.removeWhere((item) => item.id == entry.id));
    unawaited(_saveItems());
    _showMessage('$_titleCaseItem removed.');
  }

  String get _titleCaseItem =>
      itemNoun.isEmpty ? 'Item' : '${itemNoun[0].toUpperCase()}${itemNoun.substring(1)}';

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleItems = _visibleItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(appTitle, style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: Text('Add $itemNoun'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${widget.userName} 👋',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Keep showing up. Your progress starts with one small step.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _SummaryPill(
                        icon: Icons.checklist_rounded,
                        label: '${_items.length} ${_items.length == 1 ? itemNoun : '${itemNoun}s'}',
                      ),
                      const SizedBox(width: 8),
                      _SummaryPill(
                        icon: Icons.today_rounded,
                        label: DateFormat('d MMM yyyy').format(DateTime.now()),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildCategoryChip(_allCategoriesLabel),
                  const SizedBox(width: 8),
                  ...itemCategories.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildCategoryChip(category),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : visibleItems.isEmpty
                      ? _EmptyState(
                          hasAnyItems: _items.isNotEmpty,
                          selectedCategory: _selectedCategory,
                          onAdd: () => _openEditor(),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: visibleItems.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final entry = visibleItems[index];
                            return _HabitCard(
                              entry: entry,
                              onEdit: () => _openEditor(entry: entry),
                              onDelete: () => _deleteEntry(entry),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return ChoiceChip(
      label: Text(category),
      selected: isSelected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _selectedCategory = category),
      avatar: isSelected ? const Icon(Icons.check_rounded, size: 17) : null,
    );
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withOpacity(0.65),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colorScheme.onSecondaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  const _HabitCard({
    required this.entry,
    required this.onEdit,
    required this.onDelete,
  });

  final HabitEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFEAE7F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(itemIcon, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _CategoryBadge(label: entry.category),
                      Text(
                        DateFormat('d MMM yyyy · HH:mm').format(entry.createdAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Item options',
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onTertiaryContainer,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.hasAnyItems,
    required this.selectedCategory,
    required this.onAdd,
  });

  final bool hasAnyItems;
  final String selectedCategory;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final message = hasAnyItems
        ? 'There are no items in $selectedCategory yet.'
        : 'Your list is still empty. Add your first $itemNoun and start building a routine.';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              itemIcon,
              size: 58,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.75),
            ),
            const SizedBox(height: 14),
            Text(
              hasAnyItems ? 'Nothing here yet' : 'Start with one small step',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (!hasAnyItems) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded),
                label: Text('Add $itemNoun'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CREATE / EDIT FORM
// The bottom sheet scrolls when the keyboard opens. Empty input is rejected
// with a SnackBar instead of saving a blank record.
// -----------------------------------------------------------------------------
class ItemEditorSheet extends StatefulWidget {
  const ItemEditorSheet({
    required this.onSave,
    this.existingEntry,
    super.key,
  });

  final HabitEntry? existingEntry;
  final void Function(String title, String category) onSave;

  @override
  State<ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<ItemEditorSheet> {
  late final TextEditingController _titleController;
  late String _selectedCategory;

  bool get _isEditing => widget.existingEntry != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingEntry?.title ?? '',
    );
    _selectedCategory = widget.existingEntry?.category ?? itemCategories.first;
    if (!itemCategories.contains(_selectedCategory)) {
      _selectedCategory = itemCategories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _save() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a $itemNoun name before saving.')),
      );
      return;
    }

    widget.onSave(title, _selectedCategory);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit $itemNoun' : 'Add a new $itemNoun',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              autofocus: true,
              maxLength: 70,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: '$_titleCaseNoun name',
                hintText: inputHintText,
                prefixIcon: const Icon(Icons.edit_note_rounded),
                counterText: '',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: itemCategories
                  .map(
                    (category) => DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCategory = value);
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Add $itemNoun'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _titleCaseNoun =>
      itemNoun.isEmpty ? 'Item' : '${itemNoun[0].toUpperCase()}${itemNoun.substring(1)}';
}

class HabitEntry {
  const HabitEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String category;
  final DateTime createdAt;

  HabitEntry copyWith({String? title, String? category}) {
    return HabitEntry(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  factory HabitEntry.fromJson(Map<String, dynamic> json) {
    return HabitEntry(
      id: json['id']?.toString() ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title']?.toString() ?? 'Untitled',
      category: itemCategories.contains(json['category'])
          ? json['category'].toString()
          : itemCategories.first,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

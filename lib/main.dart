import 'package:flutter/material.dart';

class Expense {
  final String id;
  String title;
  double amount;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
  });
}

void main() => runApp(const ExpenseApp());

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3949AB)),
      ),
      // Named routes
      initialRoute: '/',
      routes: {
        '/': (ctx) => const ExpenseListScreen(),
        '/add-edit': (ctx) => const AddEditExpenseScreen(),
      },
    );
  }
}

// ─────────────────────────────────────────────
// Screen 1 — Expense List
// ─────────────────────────────────────────────
class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  // 3 dummy items to start
  final List<Expense> _expenses = [
    Expense(id: '1', title: 'Grocery Run',      amount: 54.20),
    Expense(id: '2', title: 'Electricity Bill', amount: 120.00),
    Expense(id: '3', title: 'Netflix',           amount: 15.99),
  ];

  double get _total => _expenses.fold(0, (s, e) => s + e.amount);

  // ── Navigate to Add screen ──
  Future<void> _goToAdd() async {
    final result = await Navigator.pushNamed(
      context,
      '/add-edit',
      arguments: AddEditArgs(mode: FormMode.add),
    );

    if (result is Expense) {
      setState(() => _expenses.add(result));
    }
  }

  // ── Navigate to Edit screen ──
  Future<void> _goToEdit(int index) async {
    final result = await Navigator.pushNamed(
      context,
      '/add-edit',
      arguments: AddEditArgs(mode: FormMode.edit, expense: _expenses[index]),
    );

    if (result is Expense) {
      setState(() {
        _expenses[index].title  = result.title;
        _expenses[index].amount = result.amount;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surfaceVariant,
      appBar: AppBar(
        title: const Text('My Expenses'),
        centerTitle: true,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                'Total: ₱${_total.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
      body: _expenses.isEmpty
          ? _buildEmptyState(context)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _expenses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) => _ExpenseCard(
                expense: _expenses[i],
                onTap: () => _goToEdit(i),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _goToAdd,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 72, color: colors.primary.withOpacity(0.35)),
          const SizedBox(height: 16),
          const Text('No expenses yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Tap + to add your first expense',
              style: TextStyle(fontSize: 13, color: Colors.grey)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Expense Card Widget
// ─────────────────────────────────────────────
class _ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onTap;

  const _ExpenseCard({required this.expense, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(Icons.receipt_outlined, color: colors.primary, size: 20),
        ),
        title: Text(expense.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₱${expense.amount.toStringAsFixed(2)}',
              style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 15),
            ),
            const SizedBox(width: 8),
            Icon(Icons.edit_outlined, size: 18, color: colors.outline),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Route Argument Model
// ─────────────────────────────────────────────
enum FormMode { add, edit }

class AddEditArgs {
  final FormMode mode;
  final Expense? expense; // null when adding

  const AddEditArgs({required this.mode, this.expense});
}

// ─────────────────────────────────────────────
// Screen 2 — Add / Edit Expense (reused screen)
// ─────────────────────────────────────────────
class AddEditExpenseScreen extends StatefulWidget {
  const AddEditExpenseScreen({super.key});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController  = TextEditingController();
  final _amountController = TextEditingController();

  late AddEditArgs _args;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _args = ModalRoute.of(context)!.settings.arguments as AddEditArgs;

      // Pre-fill when editing
      if (_args.mode == FormMode.edit && _args.expense != null) {
        _titleController.text  = _args.expense!.title;
        _amountController.text = _args.expense!.amount.toString();
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  bool get _isEditing => _args.mode == FormMode.edit;

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final expense = Expense(
      id:     _isEditing ? _args.expense!.id : DateTime.now().millisecondsSinceEpoch.toString(),
      title:  _titleController.text.trim(),
      amount: double.parse(_amountController.text.trim()),
    );

    Navigator.pop(context, expense); // return result to list screen
  }

  void _cancel() => Navigator.pop(context, null);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Expense' : 'Add Expense'),
        centerTitle: true,
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _cancel,
          tooltip: 'Cancel',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header hint ──
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isEditing ? Icons.edit_note : Icons.add_circle_outline,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isEditing
                          ? 'Update the fields below and save.'
                          : 'Fill in the details to add a new expense.',
                      style: TextStyle(color: colors.onSurface, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // ── Title field ──
              const Text('Title',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'e.g. Coffee, Groceries…',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.label_outline),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title cannot be empty' : null,
              ),
              const SizedBox(height: 20),

              // ── Amount field ──
              const Text('Amount (₱)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'e.g. 150.00',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Amount cannot be empty';
                  final parsed = double.tryParse(v.trim());
                  if (parsed == null)  return 'Enter a valid number';
                  if (parsed <= 0)     return 'Amount must be greater than 0';
                  return null;
                },
              ),
              const SizedBox(height: 36),

              // ── Action buttons ──
              Row(
                children: [
                  // Cancel
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _cancel,
                      icon: const Icon(Icons.close),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Save
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      label: Text(_isEditing ? 'Update' : 'Save'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
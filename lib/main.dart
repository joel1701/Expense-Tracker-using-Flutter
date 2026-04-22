import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseApp());
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: const MainScreen(),
    );
  }
}

class Expense {
  String title;
  double amount;
  String category;
  DateTime date;

  Expense(this.title, this.amount, this.category, this.date);
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  String selectedCategory = "All";

  List<Expense> expenses = [
    Expense(
      "Lunch",
      120,
      "Food",
      DateTime.now().subtract(const Duration(days: 1)),
    ),
    Expense(
      "Bus Pass",
      200,
      "Transport",
      DateTime.now().subtract(const Duration(days: 2)),
    ),
    Expense(
      "Movie",
      250,
      "Entertainment",
      DateTime.now().subtract(const Duration(days: 3)),
    ),
    Expense(
      "Groceries",
      450,
      "Food",
      DateTime.now().subtract(const Duration(days: 4)),
    ),
    Expense(
      "Gym",
      500,
      "Health",
      DateTime.now().subtract(const Duration(days: 5)),
    ),
    Expense(
      "Books",
      300,
      "Education",
      DateTime.now().subtract(const Duration(days: 6)),
    ),
  ];

  final Map<String, Color> categoryColors = {
    "Food": Colors.orange,
    "Transport": Colors.blue,
    "Entertainment": Colors.purple,
    "Health": Colors.green,
    "Education": Colors.red,
    "Other": Colors.grey,
  };

  final Map<String, IconData> categoryIcons = {
    "Food": Icons.restaurant,
    "Transport": Icons.directions_bus,
    "Entertainment": Icons.movie,
    "Health": Icons.fitness_center,
    "Education": Icons.book,
    "Other": Icons.category,
  };

  double get totalExpenses => expenses.fold(0, (sum, e) => sum + e.amount);

  double get monthlyExpenses {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0, (sum, e) => sum + e.amount);
  }

  void _showAddExpenseDialog() {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String selectedCat = "Food";

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setDlgState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                "Add Expense",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: "Title",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(Icons.edit, color: Colors.teal),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: "Amount (₹)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      prefixIcon: const Icon(
                        Icons.currency_rupee,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCat,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      labelText: "Category",
                    ),
                    items:
                        [
                              "Food",
                              "Transport",
                              "Entertainment",
                              "Health",
                              "Education",
                              "Other",
                            ]
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                    onChanged: (val) => setDlgState(() => selectedCat = val!),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  onPressed: () {
                    final title = titleController.text.trim();
                    final amount = double.tryParse(
                      amountController.text.trim(),
                    );
                    if (title.isNotEmpty && amount != null && amount > 0) {
                      setState(() {
                        expenses.insert(
                          0,
                          Expense(title, amount, selectedCat, DateTime.now()),
                        );
                      });
                      Navigator.pop(ctx);
                    }
                  },
                  child: const Text(
                    "Add",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteExpense(int index) {
    setState(() => expenses.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [homeScreen(), statsScreen(), profileScreen()];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Column(
          children: const [
            Text(
              "Expense Tracker",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              "Joel Thomas | 160124737039",
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(child: screens[currentIndex]),
          footer(),
        ],
      ),
      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.teal,
              onPressed: _showAddExpenseDialog,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => currentIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: "Expenses",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Stats"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  // ---- HOME SCREEN ----
  Widget homeScreen() {
    final List<String> categories = [
      "All",
      "Food",
      "Transport",
      "Entertainment",
      "Health",
      "Education",
      "Other",
    ];
    final filtered = selectedCategory == "All"
        ? expenses
        : expenses.where((e) => e.category == selectedCategory).toList();

    return Column(
      children: [
        Container(
          color: Colors.teal.shade50,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: categories.map((cat) {
                final isSelected = selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: Colors.teal,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _summaryCard(
                "This Month",
                "₹${monthlyExpenses.toStringAsFixed(0)}",
                Colors.teal,
              ),
              _summaryCard(
                "Total",
                "₹${totalExpenses.toStringAsFixed(0)}",
                Colors.deepOrange,
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    "No expenses found",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final exp = filtered[i];
                    final origIndex = expenses.indexOf(exp);
                    final color = categoryColors[exp.category] ?? Colors.grey;
                    final icon = categoryIcons[exp.category] ?? Icons.category;
                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 3,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withOpacity(0.15),
                          child: Icon(icon, color: color),
                        ),
                        title: Text(
                          exp.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          "${exp.category} • ${exp.date.day}/${exp.date.month}/${exp.date.year}",
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "₹${exp.amount.toStringAsFixed(0)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.teal,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _deleteExpense(origIndex),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- STATS SCREEN ----
  Widget statsScreen() {
    final Map<String, double> catTotals = {};
    for (var e in expenses) {
      catTotals[e.category] = (catTotals[e.category] ?? 0) + e.amount;
    }

    return catTotals.isEmpty
        ? const Center(child: Text("No data to show"))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                "Spending by Category",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 16),
              ...catTotals.entries.map((entry) {
                final pct = totalExpenses > 0
                    ? entry.value / totalExpenses
                    : 0.0;
                final color = categoryColors[entry.key] ?? Colors.grey;
                final icon = categoryIcons[entry.key] ?? Icons.category;
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(icon, color: color, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              "₹${entry.value.toStringAsFixed(0)}",
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: color.withOpacity(0.15),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${(pct * 100).toStringAsFixed(1)}% of total",
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
  }

  // ---- PROFILE SCREEN ----
  Widget profileScreen() {
    return Center(
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(24),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.teal,
                child: Icon(Icons.person, size: 45, color: Colors.white),
              ),
              const SizedBox(height: 16),
              const Text(
                "Joel Thomas",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                "Roll No: 160124737039",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const Divider(height: 30),
              _profileStat(
                "Total Expenses",
                "₹${totalExpenses.toStringAsFixed(0)}",
              ),
              _profileStat("No. of Records", "${expenses.length}"),
              _profileStat(
                "This Month",
                "₹${monthlyExpenses.toStringAsFixed(0)}",
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileStat(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.teal,
            ),
          ),
        ],
      ),
    );
  }

  // ---- FOOTER ----
  Widget footer() {
    return Container(
      width: double.infinity,
      color: Colors.teal.shade700,
      padding: const EdgeInsets.all(8),
      child: const Text(
        "Joel Thomas | 160124737039",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

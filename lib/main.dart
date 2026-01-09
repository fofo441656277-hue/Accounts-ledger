import 'package:account_book_app/simple_drawer_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:math';

void main() => runApp(MyApp());

class Transaction {
  String id;
  String title;
  double amount;
  DateTime date;
  String type;
  String category;
  File? image;
  double rating;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    required this.category,
    this.image,
    this.rating = 3.0,
  });
}

class Category {
  String name;
  IconData icon;
  Color color;

  Category({
    required this.name,
    required this.icon,
    required this.color,
  });
}

final List<Category> incomeCategories = [
  Category(name: 'رواتب', icon: Icons.work, color: Colors.green),
  Category(name: 'استثمارات', icon: Icons.trending_up, color: Colors.blue),
  Category(name: 'هدايا', icon: Icons.card_giftcard, color: Colors.purple),
  Category(name: 'أخرى', icon: Icons.more_horiz, color: Colors.grey),
];

final List<Category> expenseCategories = [
  Category(name: 'طعام', icon: Icons.restaurant, color: Colors.red),
  Category(name: 'مواصلات', icon: Icons.directions_car, color: Colors.orange),
  Category(name: 'تسوق', icon: Icons.shopping_cart, color: Colors.pink),
  Category(name: 'ترفيه', icon: Icons.movie, color: Colors.purple),
  Category(name: 'فواتير', icon: Icons.receipt, color: Colors.teal),
  Category(name: 'صحة', icon: Icons.local_hospital, color: Colors.blue),
  Category(name: 'أخرى', icon: Icons.more_horiz, color: Colors.grey),
];

class AppProvider extends ChangeNotifier {
  List<Transaction> transactions = [];
  double budgetLimit = 5000.0;

  void addTransaction(Transaction transaction) {
    transactions.add(transaction);
    notifyListeners();
  }

  void updateBudget(double newBudget) {
    budgetLimit = newBudget;
    notifyListeners();
  }

  double get totalIncome {
    return transactions
        .where((t) => t.type == 'income')
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return transactions
        .where((t) => t.type == 'expense')
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get balance {
    return totalIncome - totalExpense;
  }

  List<Transaction> filterTransactions({
    double? minAmount,
    double? maxAmount,
    String? type,
    List<String>? categories,
  }) {
    return transactions.where((transaction) {
      if (minAmount != null && transaction.amount < minAmount) return false;
      if (maxAmount != null && transaction.amount > maxAmount) return false;
      if (type != null && transaction.type != type) return false;
      if (categories != null && categories.isNotEmpty && !categories.contains(transaction.category)) return false;
      return true;
    }).toList();
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: MaterialApp(
        title: 'دفتر الحسابات',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: 'Tajawal',
        ),
        home: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: SimpleDrawerScreen(),
      appBar: AppBar(
        title: Text('دفتر الحسابات'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FilterScreen()),
              );
            },
          ),
        ],
      ),
      body: _getCurrentScreen(),
      floatingActionButton: _currentIndex == 0 || _currentIndex == 1
          ? FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTransactionScreen()),
          );
        },
      )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'الحركات'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'التقارير'),
        ],
      ),
    );
  }

  Widget _getCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return DashboardScreen();
      case 1:
        return TransactionsScreen();
      case 2:
        return ReportsScreen();
      default:
        return DashboardScreen();
    }
  }
}

class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    if (provider.transactions.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _addSampleData(provider);
      });
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('الرصيد الحالي', style: TextStyle(fontSize: 18)),
                      Text('${provider.balance.toStringAsFixed(2)} ر.س',
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Text('الدخل', style: TextStyle(color: Colors.green)),
                          Text('${provider.totalIncome.toStringAsFixed(2)} ر.س'),
                        ],
                      ),
                      Column(
                        children: [
                          Text('المصروفات', style: TextStyle(color: Colors.red)),
                          Text('${provider.totalExpense.toStringAsFixed(2)} ر.س'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 20),

          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('حد الميزانية الشهرية'),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Slider(
                          value: provider.budgetLimit,
                          min: 1000,
                          max: 10000,
                          divisions: 18,
                          label: '${provider.budgetLimit.round()} ر.س',
                          onChanged: (value) {
                            provider.updateBudget(value);
                          },
                        ),
                      ),
                      Text('${provider.budgetLimit.round()} ر.س'),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('آخر الحركات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                child: Text('عرض الكل'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TransactionsScreen()),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 10),
          ...provider.transactions.take(5).map((transaction) => TransactionCard(transaction: transaction)).toList(),
        ],
      ),
    );
  }

  void _addSampleData(AppProvider provider) {
    final categories = ['طعام', 'مواصلات', 'تسوق', 'ترفيه', 'فواتير'];
    final types = ['income', 'expense'];

    for (int i = 0; i < 10; i++) {
      final random = Random();
      provider.addTransaction(Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
        title: 'حركة ${i + 1}',
        amount: random.nextInt(1000).toDouble() + 50,
        date: DateTime.now().subtract(Duration(days: i)),
        type: types[random.nextInt(types.length)],
        category: categories[random.nextInt(categories.length)],
        rating: random.nextInt(5).toDouble() + 1,
      ));
    }
  }
}

class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  TransactionCard({required this.transaction});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: transaction.type == 'income' ? Colors.green : Colors.red,
          child: Icon(transaction.type == 'income' ? Icons.arrow_upward : Icons.arrow_downward, color: Colors.white),
        ),
        title: Text(transaction.title),
        subtitle: Text('${transaction.date.day}/${transaction.date.month}/${transaction.date.year}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${transaction.amount.toStringAsFixed(2)} ر.س',
                style: TextStyle(
                    color: transaction.type == 'income' ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold)),
            Text(transaction.category, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class AddTransactionScreen extends StatefulWidget {
  @override
  _AddTransactionScreenState createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedType = 'expense';
  String _selectedCategory = 'طعام';
  File? _selectedImage;
  double _rating = 3.0;
  DateTime _selectedDate = DateTime.now();

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  void _saveTransaction() {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('الرجاء إدخال العنوان والمبلغ')),
      );
      return;
    }

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text,
      amount: double.parse(_amountController.text),
      date: _selectedDate,
      type: _selectedType,
      category: _selectedCategory,
      image: _selectedImage,
      rating: _rating,
    );

    Provider.of<AppProvider>(context, listen: false).addTransaction(transaction);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم إضافة الحركة بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('إضافة حركة مالية'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveTransaction,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نوع الحركة'),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: Text('دخل'),
                            selected: _selectedType == 'income',
                            onSelected: (selected) {
                              setState(() {
                                _selectedType = 'income';
                                _selectedCategory = 'رواتب';
                              });
                            },
                            selectedColor: Colors.green,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: Text('مصروف'),
                            selected: _selectedType == 'expense',
                            onSelected: (selected) {
                              setState(() {
                                _selectedType = 'expense';
                                _selectedCategory = 'طعام';
                              });
                            },
                            selectedColor: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'عنوان الحركة',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title),
                      ),
                    ),
                    SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'المبلغ (ر.س)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('التصنيف'),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (_selectedType == 'income'
                          ? incomeCategories
                          : expenseCategories)
                          .map((category) => FilterChip(
                        label: Text(category.name),
                        selected: _selectedCategory == category.name,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = category.name;
                          });
                        },
                        backgroundColor: category.color.withOpacity(0.1),
                        selectedColor: category.color.withOpacity(0.3),
                        checkmarkColor: category.color,
                      ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('التقييم (${_rating.toStringAsFixed(1)})'),
                    SizedBox(height: 10),
                    Slider(
                      value: _rating,
                      min: 1,
                      max: 5,
                      divisions: 8,
                      label: _rating.toStringAsFixed(1),
                      onChanged: (value) {
                        setState(() {
                          _rating = value;
                        });
                      },
                      activeColor: Colors.amber,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('1 ⭐'),
                        Text('5 ⭐'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('إضافة صورة الفاتورة'),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.photo_library),
                            label: Text('المعرض'),
                            onPressed: _pickImage,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.camera_alt),
                            label: Text('الكاميرا'),
                            onPressed: _takePhoto,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedImage != null) ...[
                      SizedBox(height: 16),
                      Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            icon: Icon(Icons.close, color: Colors.white),
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: Text('حفظ الحركة', style: TextStyle(fontSize: 18)),
                onPressed: _saveTransaction,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FilterScreen extends StatefulWidget {
  @override
  _FilterScreenState createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  double _minAmount = 0;
  double _maxAmount = 10000;
  List<String> _selectedCategories = [];
  String? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تصفية الحركات'),
        actions: [
          TextButton(
            child: Text('تطبيق', style: TextStyle(color: Colors.white)),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نطاق المبلغ'),
                    SizedBox(height: 10),
                    RangeSlider(
                      values: RangeValues(_minAmount, _maxAmount),
                      min: 0,
                      max: 10000,
                      divisions: 20,
                      labels: RangeLabels(
                        '${_minAmount.round()} ر.س',
                        '${_maxAmount.round()} ر.س',
                      ),
                      onChanged: (values) {
                        setState(() {
                          _minAmount = values.start;
                          _maxAmount = values.end;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${_minAmount.round()} ر.س'),
                        Text('${_maxAmount.round()} ر.س'),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('نوع الحركة'),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: Text('الكل'),
                          selected: _selectedType == null,
                          onSelected: (selected) {
                            setState(() {
                              _selectedType = null;
                            });
                          },
                        ),
                        FilterChip(
                          label: Text('دخل'),
                          selected: _selectedType == 'income',
                          onSelected: (selected) {
                            setState(() {
                              _selectedType = 'income';
                            });
                          },
                        ),
                        FilterChip(
                          label: Text('مصروف'),
                          selected: _selectedType == 'expense',
                          onSelected: (selected) {
                            setState(() {
                              _selectedType = 'expense';
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('التصنيفات'),
                    SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...incomeCategories.map((category) => FilterChip(
                          label: Text(category.name),
                          selected: _selectedCategories.contains(category.name),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedCategories.add(category.name);
                              } else {
                                _selectedCategories.remove(category.name);
                              }
                            });
                          },
                        )),
                        ...expenseCategories.map((category) => FilterChip(
                          label: Text(category.name),
                          selected: _selectedCategories.contains(category.name),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedCategories.add(category.name);
                              } else {
                                _selectedCategories.remove(category.name);
                              }
                            });
                          },
                        )),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    child: Text('إعادة تعيين'),
                    onPressed: () {
                      setState(() {
                        _minAmount = 0;
                        _maxAmount = 10000;
                        _selectedCategories.clear();
                        _selectedType = null;
                      });
                    },
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    child: Text('تطبيق الفلاتر'),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('جميع الحركات'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => FilterScreen()),
              );
            },
          ),
        ],
      ),
      body: provider.transactions.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list, size: 60, color: Colors.grey),
            SizedBox(height: 20),
            Text('لا توجد حركات مالية', style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text('اضغط على زر + لإضافة حركة جديدة'),
          ],
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: provider.transactions.length,
        itemBuilder: (context, index) {
          return TransactionCard(transaction: provider.transactions[index]);
        },
      ),
    );
  }
}

class ReportsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    Map<String, double> expensesByCategory = {};
    for (var transaction in provider.transactions.where((t) => t.type == 'expense')) {
      expensesByCategory.update(
        transaction.category,
            (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('التقارير والإحصائيات')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('توزيع المصروفات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 20),
                    ...expensesByCategory.entries.map((entry) {
                      final totalExpense = provider.totalExpense;
                      final percentage = totalExpense > 0 ? (entry.value / totalExpense * 100) : 0;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key),
                                Text('${entry.value.toStringAsFixed(2)} ر.س (${percentage.toStringAsFixed(1)}%)'),
                              ],
                            ),
                            SizedBox(height: 5),
                            LinearProgressIndicator(
                              value: totalExpense > 0 ? percentage / 100 : 0,
                              backgroundColor: Colors.grey[200],
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الإحصائيات الشهرية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'متوسط الدخل',
                            value: (provider.totalIncome / 12).toStringAsFixed(2),
                            color: Colors.green,
                          ),
                        ),
                        Expanded(
                          child: StatCard(
                            title: 'متوسط المصروف',
                            value: (provider.totalExpense / 12).toStringAsFixed(2),
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أفضل الحركات تقييماً', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ...provider.transactions
                        .where((t) => t.rating >= 4)
                        .take(3)
                        .map((transaction) => ListTile(
                      leading: CircleAvatar(
                        child: Text('⭐ ${transaction.rating.toStringAsFixed(1)}'),
                        backgroundColor: Colors.amber,
                      ),
                      title: Text(transaction.title),
                      subtitle: Text(transaction.category),
                      trailing: Text('${transaction.amount.toStringAsFixed(2)} ر.س'),
                    ))
                        .toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  StatCard({required this.title, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: TextStyle(fontSize: 14)),
            SizedBox(height: 5),
            Text('$value ر.س', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}

class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;

  SearchBarWidget({required this.controller, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: Colors.grey),
          SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'ابحث في الحركات...',
                border: InputBorder.none,
              ),
              onChanged: (value) => onSearch(),
            ),
          ),
        ],
      ),
    );
  }
}
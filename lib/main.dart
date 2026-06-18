import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => Mortgage()..loadData(),
      child: MaterialApp(
        title: 'Mortgage App',
        home: MainPage(),
      ),
    );
  }
}

// ------------------- Model -------------------
class Mortgage with ChangeNotifier {
  double _amount = 100000.0;
  int _years = 30;
  double _rate = 0.035;

  double get amount => _amount;
  int get years => _years;
  double get rate => _rate;

  Future<void> loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _amount = prefs.getDouble('amount') ?? 100000.0;
    _years = prefs.getInt('years') ?? 30;
    _rate = prefs.getDouble('rate') ?? 0.035;
    notifyListeners();
  }

  Future<void> saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble('amount', _amount);
    prefs.setInt('years', _years);
    prefs.setDouble('rate', _rate);
  }

  void updateMortgage(double newAmount, int newYears, double newRate) {
    _amount = newAmount;
    _years = newYears;
    _rate = newRate;
    saveData();
    notifyListeners();
  }

  double monthlyPayment() {
    double mRate = _rate / 12;
    double temp = pow(1 / (1 + mRate), _years * 12).toDouble();
    return _amount * mRate / (1 - temp);
  }

  double totalPayment() {
    return monthlyPayment() * _years * 12;
  }
}

// ------------------- Screen 1: Main / Display -------------------
class MainPage extends StatefulWidget {
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  bool termsChecked = false;

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Terms and Conditions'),
          content: const Text('Do you agree to the Terms and Conditions?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                setState(() => termsChecked = false);
                Navigator.pop(ctx);
              },
            ),
            TextButton(
              child: const Text('Agree'),
              onPressed: () {
                setState(() => termsChecked = true);
                Navigator.pop(ctx);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var mortgage = Provider.of<Mortgage>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Mortgage App')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Amount: \$${mortgage.amount.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Years: ${mortgage.years}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Interest Rate: ${(mortgage.rate * 100).toStringAsFixed(2)}%',
                style: const TextStyle(fontSize: 18)),
            const Divider(thickness: 2, color: Colors.red),
            Text('Monthly Payment: \$${mortgage.monthlyPayment().toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text('Total Payment: \$${mortgage.totalPayment().toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 18)),
            Row(
              children: <Widget>[
                Checkbox(
                  value: termsChecked,
                  onChanged: (value) => _showTermsDialog(),
                ),
                const Text('Terms and Conditions'),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (ctx) => ModifyPage()),
                );
              },
              child: const Text('MODIFY DATA'),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------- Screen 2: Modify Data -------------------
class ModifyPage extends StatefulWidget {
  @override
  _ModifyPageState createState() => _ModifyPageState();
}

class _ModifyPageState extends State<ModifyPage> {
  late int selectedYears;
  late double selectedRate;
  final TextEditingController amountController = TextEditingController();
  List<double> rateOptions = [];

  @override
  void initState() {
    super.initState();
    var mortgage = Provider.of<Mortgage>(context, listen: false);
    selectedYears = mortgage.years;
    selectedRate = mortgage.rate;
    amountController.text = mortgage.amount.toStringAsFixed(2);

    for (double r = 2.0; r <= 15.0; r += 0.25) {
      rateOptions.add(r / 100);
    }
  }

  void _onDonePressed() {
    var mortgage = Provider.of<Mortgage>(context, listen: false);
    double newAmount = double.tryParse(amountController.text) ?? mortgage.amount;
    mortgage.updateMortgage(newAmount, selectedYears, selectedRate);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MortgageV0')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Years', style: TextStyle(fontSize: 18)),
            Row(
              children: <Widget>[
                Radio<int>(
                  value: 10,
                  groupValue: selectedYears,
                  onChanged: (value) => setState(() => selectedYears = value!),
                ),
                const Text('10'),
                Radio<int>(
                  value: 15,
                  groupValue: selectedYears,
                  onChanged: (value) => setState(() => selectedYears = value!),
                ),
                const Text('15'),
                Radio<int>(
                  value: 30,
                  groupValue: selectedYears,
                  onChanged: (value) => setState(() => selectedYears = value!),
                ),
                const Text('30'),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            const Text('Interest Rate', style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: rateOptions.length,
                itemBuilder: (BuildContext context, int index) {
                  double rateValue = rateOptions[index];
                  return ListTile(
                    title: Text('${(rateValue * 100).toStringAsFixed(2)}%'),
                    selected: rateValue == selectedRate,
                    onTap: () => setState(() => selectedRate = rateValue),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _onDonePressed,
              child: const Text('DONE'),
            ),
          ],
        ),
      ),
    );
  }
}
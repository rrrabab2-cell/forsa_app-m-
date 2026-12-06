import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FORSA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF4F7F6),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _majorController = TextEditingController();
  final TextEditingController _gpaController = TextEditingController();

  String _resultMessage = "";
  bool _isLoading = false;

  void _searchOpportunities() {
    setState(() {
      _isLoading = true;
    });

    // محاكاة لعملية البحث (بدون إنترنت)
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isLoading = false;
        String major = _majorController.text.trim();
        if (major.contains('نظم') || major.toLowerCase().contains('is')) {
          _resultMessage = "🎯 منحة IT\nنسبة التوافق: 100%\n(التخصص مناسب ✓، المعدل مناسب ✓)";
        } else if (major.contains('طب')) {
          _resultMessage = "🎯 منحة الطب\nنسبة التوافق: 95%\n(التخصص مناسب ✓)";
        } else {
          _resultMessage = "⚠ لم نجد منح مطابقة لتخصصك حالياً.";
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FORSA AI | فرصة', style: TextStyle(fontFamily: 'Tahoma')),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E293B),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'مرحباً بك في منصة FORSA AI 🎓',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Tahoma'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم الكامل',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _majorController,
              decoration: const InputDecoration(
                labelText: 'التخصص (مثال: نظم معلومات)',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _gpaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المعدل (مثال: 85)',
                border: OutlineInputBorder(),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _searchOpportunities,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB11A0A),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: _isLoading 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text(
                    'ابحث عن الفرص المناسبة',
                    style: TextStyle(fontSize: 18, color: Colors.white, fontFamily: 'Tahoma'),
                  ),
            ),
            const SizedBox(height: 20),
            if (_resultMessage.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue),
                ),
                child: Text(
                  _resultMessage,
                  style: const TextStyle(fontSize: 16, fontFamily: 'Tahoma'),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

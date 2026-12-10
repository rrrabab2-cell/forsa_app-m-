
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

const Color gold = Color(0xFFFFA51F);
const Color darkBrown = Color(0xFF713600);
const Color cream = Color(0xFFFFF7EC);

// رابط خادم Django المستضاف على Render
const String apiBaseUrl =
    'https://forsa-app-m.onrender.com/api';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FORSA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          primary: gold,
        ),
        fontFamily: 'Tahoma',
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
  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController majorController =
      TextEditingController();

  final TextEditingController gpaController =
      TextEditingController();

  String selectedLanguage = 'انجليزية';
  String selectedLevel = 'bachelor';

  bool isLoading = false;
  int selectedIndex = 0;

  List<dynamic> recommendations = [];
  String apiError = '';

  @override
  void dispose() {
    nameController.dispose();
    majorController.dispose();
    gpaController.dispose();
    super.dispose();
  }

  // =====================================
  // نموذج المطابقة الذكية
  // =====================================

  void showMatchForm() {
    apiError = '';
    recommendations = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.of(context).size.height * 0.88,
                ),
                padding: const EdgeInsets.all(22),
                decoration: const BoxDecoration(
                  color: cream,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'المطابقة الذكية ✨',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: darkBrown,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'أدخلي بياناتك لنبحث عن الفرص المناسبة لك',
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 22),

                      buildInput(
                        nameController,
                        'الاسم الكامل',
                        Icons.person,
                      ),

                      const SizedBox(height: 14),

                      buildInput(
                        majorController,
                        'التخصص الدراسي',
                        Icons.school,
                      ),

                      const SizedBox(height: 14),

                      buildInput(
                        gpaController,
                        'المعدل الدراسي',
                        Icons.grade,
                        number: true,
                      ),

                      const SizedBox(height: 14),

                      buildDropdown(
                        label: 'اللغة التي تجيدينها',
                        icon: Icons.language,
                        value: selectedLanguage,
                        items: const [
                          DropdownMenuItem(
                            value: 'انجليزية',
                            child: Text('الإنجليزية'),
                          ),
                          DropdownMenuItem(
                            value: 'عربية',
                            child: Text('العربية'),
                          ),
                          DropdownMenuItem(
                            value: 'فرنسية',
                            child: Text('الفرنسية'),
                          ),
                          DropdownMenuItem(
                            value: 'انجليزية,عربية',
                            child: Text('الإنجليزية والعربية'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            updateSheet(() {
                              selectedLanguage = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 14),

                      buildDropdown(
                        label: 'المستوى الدراسي',
                        icon: Icons.school_outlined,
                        value: selectedLevel,
                        items: const [
                          DropdownMenuItem(
                            value: 'bachelor',
                            child: Text('بكالوريوس'),
                          ),
                          DropdownMenuItem(
                            value: 'master',
                            child: Text('ماجستير'),
                          ),
                          DropdownMenuItem(
                            value: 'phd',
                            child: Text('دكتوراه'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            updateSheet(() {
                              selectedLevel = value;
                            });
                          }
                        },
                      ),

                      const SizedBox(height: 22),

                      ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => searchOpportunities(updateSheet),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gold,
                          foregroundColor: darkBrown,
                          padding: const EdgeInsets.all(16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              )
                            : const Text(
                                'ابحث عن فرصي',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                      ),

                      if (apiError.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            apiError,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],

                      if (recommendations.isNotEmpty) ...[
                        const SizedBox(height: 22),

                        const Text(
                          'الفرص المناسبة لك 🎓',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: darkBrown,
                          ),
                        ),

                        const SizedBox(height: 12),

                        ...recommendations.map(
                          (item) => opportunityCard(
                            Map<String, dynamic>.from(item),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =====================================
  // حقول الإدخال
  // =====================================

  Widget buildInput(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: gold),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // =====================================
  // القوائم المنسدلة
  // =====================================

  Widget buildDropdown({
    required String label,
    required IconData icon,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: gold),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // =====================================
  // الاتصال بخادم Django
  // =====================================

  Future<void> searchOpportunities(
    StateSetter updateSheet,
  ) async {
    final name = nameController.text.trim();
    final major = majorController.text.trim();
    final gpaText = gpaController.text.trim();

    if (major.isEmpty || gpaText.isEmpty) {
      updateSheet(() {
        apiError = 'يرجى إدخال التخصص والمعدل الدراسي.';
        recommendations = [];
      });
      return;
    }

    final gpa = double.tryParse(gpaText);

    if (gpa == null || gpa < 0 || gpa > 100) {
      updateSheet(() {
        apiError = 'يرجى إدخال معدل صحيح بين 0 و100.';
        recommendations = [];
      });
      return;
    }

    updateSheet(() {
      isLoading = true;
      apiError = '';
      recommendations = [];
    });

    try {
      final response = await http
          .post(
            Uri.parse('$apiBaseUrl/match/'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'name': name,
              'major': major,
              'gpa': gpa,
              'language': selectedLanguage,
              'level': selectedLevel,
            }),
          )
          .timeout(const Duration(seconds: 60));

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200) {
        if (decoded is! Map<String, dynamic>) {
          updateSheet(() {
            apiError = 'استجابة الخادم غير متوقعة.';
            isLoading = false;
          });
          return;
        }

        final results =
            decoded['recommendations'] as List? ?? [];

        updateSheet(() {
          recommendations = results;
          apiError = results.isEmpty
              ? 'لم نعثر على فرص مناسبة في قاعدة البيانات حاليًا.'
              : '';
          isLoading = false;
        });
      } else {
        final message = decoded is Map
            ? decoded['detail']?.toString() ??
                decoded['message']?.toString()
            : null;

        updateSheet(() {
          apiError = message ??
              'حدث خطأ من الخادم. رمز الخطأ: ${response.statusCode}';
          isLoading = false;
        });
      }
    } on http.ClientException {
      updateSheet(() {
        apiError = 'تعذر الاتصال بالإنترنت. تحققي من اتصال الجوال.';
        isLoading = false;
      });
    } on FormatException {
      updateSheet(() {
        apiError = 'أعاد الخادم استجابة غير مفهومة.';
        isLoading = false;
      });
    } catch (e) {
      updateSheet(() {
        apiError =
            'تعذر الاتصال بالخادم. حاولي مرة أخرى بعد قليل.';
        isLoading = false;
      });
    }
  }

  // =====================================
  // بطاقة نتيجة الفرصة
  // =====================================

  Widget opportunityCard(Map<String, dynamic> item) {
    final reasons = List<String>.from(item['reasons'] ?? []);
    final missing = List<String>.from(item['missing'] ?? []);

    final score = item['match']?.toString() ??
        '${item['score_int'] ?? 0}%';

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: gold.withOpacity(0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.school,
                color: gold,
                size: 28,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  item['title']?.toString() ?? 'فرصة بدون اسم',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: darkBrown,
                  ),
                ),
              ),
              Text(
                score,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            item['type']?.toString() ?? '',
            style: const TextStyle(color: Colors.black54),
          ),

          if ((item['provider'] ?? '').toString().isNotEmpty)
            Text('الجهة: ${item['provider']}'),

          if ((item['country'] ?? '').toString().isNotEmpty)
            Text('الدولة: ${item['country']}'),

          const SizedBox(height: 8),

          Text(
            item['description']?.toString() ?? '',
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),

          if (reasons.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'أسباب الترشيح:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...reasons.map(
              (reason) => Text(
                '✓ $reason',
                style: const TextStyle(color: Colors.green),
              ),
            ),
          ],

          if (missing.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text(
              'متطلبات تحتاجين إلى استيفائها:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...missing.map(
              (item) => Text(
                '• $item',
                style: const TextStyle(color: Colors.deepOrange),
              ),
            ),
          ],

          if (item['deadline'] != null) ...[
            const SizedBox(height: 8),
            Text('آخر موعد: ${item['deadline']}'),
          ],

          if ((item['official_link'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'يوجد رابط للمصدر الرسمي لهذه الفرصة.',
              style: TextStyle(color: Colors.blue),
            ),
          ],
        ],
      ),
    );
  }

  // =====================================
  // الخدمات
  // =====================================

  void openService(String title) {
    if (title == 'مطابقة ذكية') {
      showMatchForm();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('قسم $title لم يتم ربطه بعد.'),
          backgroundColor: darkBrown,
        ),
      );
    }
  }

  Widget serviceCard(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return InkWell(
      onTap: () => openService(title),
      borderRadius: BorderRadius.circular(23),
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(23),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.07),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: const BoxDecoration(
                color: Color(0xFFFFE2A8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: darkBrown,
                size: 34,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF292323),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================
  // الواجهة الرئيسية
  // =====================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'الإشعارات ستتوفر لاحقًا.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.notifications_none,
                        color: gold,
                        size: 30,
                      ),
                    ),
                    const Column(
                      children: [
                        Text(
                          'FORSA AI',
                          style: TextStyle(
                            fontSize: 27,
                            fontWeight: FontWeight.w900,
                            color: darkBrown,
                          ),
                        ),
                        Text(
                          'فرصة',
                          style: TextStyle(
                            fontSize: 17,
                            color: darkBrown,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.school,
                      color: darkBrown,
                      size: 35,
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Welcome card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: gold.withOpacity(0.12),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.school,
                        size: 65,
                        color: gold,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'أهلاً بك في فرصة! 🌟',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: darkBrown,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'خلّينا نساعدك تكتشف الفرص اللي تناسب طموحك.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Smart matching banner
                InkWell(
                  onTap: showMatchForm,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFFE6AC),
                          Color(0xFFFFC96B),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'جاهز لاكتشاف فرصتك القادمة؟ ⭐',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: darkBrown,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'ابدأ المطابقة الذكية واكتشف الفرص المناسبة لك.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'اكتشف خدمات فرصة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),

                const SizedBox(height: 18),

                // Services grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 13,
                  mainAxisSpacing: 13,
                  childAspectRatio: 1.15,
                  children: [
                    serviceCard(
                      'المنح الدراسية',
                      'فرص الدراسة بالخارج',
                      Icons.school,
                    ),
                    serviceCard(
                      'الدورات',
                      'طوّر مهاراتك',
                      Icons.menu_book,
                    ),
                    serviceCard(
                      'التدريب العملي',
                      'اكتسب خبرة',
                      Icons.work,
                    ),
                    serviceCard(
                      'التبادل الطلابي',
                      'اكتشف العالم',
                      Icons.public,
                    ),
                    serviceCard(
                      'المسابقات',
                      'شارك ونافس',
                      Icons.emoji_events,
                    ),
                    serviceCard(
                      'مطابقة ذكية',
                      'فرص تناسب مؤهلاتك',
                      Icons.auto_awesome,
                    ),
                    serviceCard(
                      'اكتشف الفرص',
                      'ابحث عن فرص جديدة',
                      Icons.search,
                    ),
                    serviceCard(
                      'فرصي المحفوظة',
                      'ارجع لفرصك المفضلة',
                      Icons.bookmark,
                    ),
                    serviceCard(
                      'المساعد الذكي',
                      'اسأل فرصة',
                      Icons.smart_toy,
                    ),
                    serviceCard(
                      'ملفي الشخصي',
                      'بياناتك ومؤهلاتك',
                      Icons.person,
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'FORSA AI - فرصتك تبدأ هنا ✨',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: darkBrown,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom navigation
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFFFE2A8),
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              selectedIndex = index;
            });

            if (index == 1) {
              openService('اكتشف الفرص');
            } else if (index == 2) {
              openService('فرصي المحفوظة');
            } else if (index == 3) {
              openService('ملفي الشخصي');
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: darkBrown),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.search),
              label: 'اكتشف',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border),
              label: 'المحفوظات',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

const Color gold = Color(0xFFFFA51F);
const Color darkBrown = Color(0xFF713600);
const Color cream = Color(0xFFFFF7EC);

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
  final TextEditingController nameController = TextEditingController();
  final TextEditingController majorController = TextEditingController();
  final TextEditingController gpaController = TextEditingController();

  String resultMessage = '';
  bool isLoading = false;
  int selectedIndex = 0;

  @override
  void dispose() {
    nameController.dispose();
    majorController.dispose();
    gpaController.dispose();
    super.dispose();
  }

  void showMatchForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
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
                  buildInput(nameController, 'الاسم الكامل', Icons.person),
                  const SizedBox(height: 14),
                  buildInput(majorController, 'التخصص الدراسي', Icons.school),
                  const SizedBox(height: 14),
                  buildInput(
                    gpaController,
                    'المعدل الدراسي',
                    Icons.grade,
                    number: true,
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton(
                    onPressed: isLoading ? null : searchOpportunities,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: darkBrown,
                      padding: const EdgeInsets.all(16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : const Text(
                            'ابحث عن فرصي',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                  ),
                  if (resultMessage.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        resultMessage,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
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
  }

  Widget buildInput(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType:
          number ? TextInputType.number : TextInputType.text,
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

  void searchOpportunities() {
    if (majorController.text.trim().isEmpty ||
        gpaController.text.trim().isEmpty) {
      setState(() {
        resultMessage = 'يرجى إدخال التخصص والمعدل أولاً.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      resultMessage = '';
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      final major = majorController.text.trim().toLowerCase();

      setState(() {
        isLoading = false;

        if (major.contains('نظم') || major.contains('is')) {
          resultMessage =
              '🎓 منحة تقنية المعلومات\n'
              'نسبة التوافق التجريبية: 100%\n'
              'التخصص مناسب ✓';
        } else if (major.contains('طب')) {
          resultMessage =
              '🎓 منحة الطب\n'
              'نسبة التوافق التجريبية: 95%\n'
              'التخصص مناسب ✓';
        } else {
          resultMessage =
              'لم نجد فرصة مطابقة في بيانات التجربة الحالية.';
        }
      });
    });
  }

  void openService(String title) {
    if (title == 'مطابقة ذكية') {
      showMatchForm();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('قسم $title - سيتم تفعيله لاحقاً'),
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
                      onPressed: () {},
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

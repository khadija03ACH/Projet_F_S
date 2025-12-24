  import 'package:flutter/material.dart';

  import 'models/course.dart';
  import 'services/course_api.dart';
  import 'course_detail_page.dart';
  import 'services/auth_storage.dart';
  import 'widgets/account_button.dart';
  import 'pages/welcome_page.dart';
  import 'pages/chat_dialog.dart';


  //void main() {
   // runApp(const ElearnApp());
  //}
  void main() {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(const ElearnApp());
  }

  class ElearnApp extends StatelessWidget {
    const ElearnApp({super.key});

    @override
    Widget build(BuildContext context) {
      return MaterialApp(
        title: 'E-Learn AI',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: const Color(0xFFF5F7FF),
          fontFamily: 'Roboto',
        ),
        home: const WelcomePage(),
        debugShowCheckedModeBanner: false,
      );
    }
  }

  // ===================== HOME PAGE =====================

  class HomePage extends StatefulWidget {
    const HomePage({super.key});

    @override
    State<HomePage> createState() => _HomePageState();
  }

  class _HomePageState extends State<HomePage> {
    late Future<List<Course>> _allCoursesFuture;
    late Future<List<Course>> _recommendedCoursesFuture;
    String? _fullName;

    @override
    void initState() {
      super.initState();
      _allCoursesFuture = CourseApi.fetchCourses();
      _recommendedCoursesFuture = CourseApi.fetchRecommendedCourses(1); // TODO: vrai userId
      _loadUserInfo();
    }

    Future<void> _loadUserInfo() async {
      final name = await AuthStorage.getFullName();
      if (mounted) {
        setState(() {
          _fullName = name;
        });
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FF),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          title: Text(
            _fullName != null && _fullName!.isNotEmpty
                ? 'Bonjour, $_fullName'
                : 'E‑Learn AI',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: const [
            AccountButton(),
          ],
        ),
        body: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // HERO SECTION
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // Colonne gauche : texte
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE3F2FD),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Online Learning Platform',
                                    style: TextStyle(
                                      color: Color(0xFF1976D2),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Unlock your potential\nwith online courses',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Apprends les compétences les plus demandées avec des cours interactifs et un accompagnement personnalisé.',
                                  style: TextStyle(
                                    color: Colors.black54,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color(0xFF1976D2),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 22, vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(30),
                                        ),
                                      ),
                                      onPressed: () {
                                        // plus tard: scroll vers les cours
                                      },
                                      child: const Text(
                                        'Explorer les cours',
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                            color: Color(0xFF1976D2)),
                                        foregroundColor:
                                        const Color(0xFF1976D2),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 18, vertical: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(30),
                                        ),
                                      ),
                                      onPressed: () {
                                        // plus tard: page "A propos"
                                      },
                                      child: const Text('En savoir plus'),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: const [
                                    _HeroStat(
                                      label: 'Cours en ligne',
                                      value: '20K+',
                                    ),
                                    SizedBox(width: 16),
                                    _HeroStat(
                                      label: 'Étudiants',
                                      value: '16K+',
                                    ),
                                    SizedBox(width: 16),
                                    _HeroStat(
                                      label: 'Instructeurs',
                                      value: '150+',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          // Colonne droite : image illustrative
                          Expanded(
                            flex: 2,
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  image: const DecorationImage(
                                    image: AssetImage('assets/images/elearning_hero.jpeg'),
                                    fit: BoxFit.cover,
                                  ),

                                ),
                                child: Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.9),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: const Text(
                                        'Apprends partout, à tout moment',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // LOGOS PARTENAIRES
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'Ils nous font confiance',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          _PartnerLogo(text: 'Google'),
                          _PartnerLogo(text: 'Facebook'),
                          _PartnerLogo(text: 'IBM'),
                          _PartnerLogo(text: 'Slack'),
                          _PartnerLogo(text: 'Zoom'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // SECTION COURS POPULAIRES
                    const Text(
                      'Nos cours populaires',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Course>>(
                      future: _recommendedCoursesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                                child: CircularProgressIndicator()),
                          );
                        } else if (snapshot.hasError) {
                          return Text('Erreur: ${snapshot.error}');
                        } else {
                          final courses = snapshot.data ?? [];
                          if (courses.isEmpty) {
                            return const Text(
                                'Pas encore de recommandations.');
                          }
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 4 / 3,
                            ),
                            itemCount: courses.length,
                            itemBuilder: (context, index) {
                              final course = courses[index];
                              return _CourseCardGrid(course: course);
                            },
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 32),

                    // SECTION TOUS LES COURS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tous les cours',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            // plus tard: page "Tous les cours"
                          },
                          child: const Text('Voir tous les cours'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FutureBuilder<List<Course>>(
                      future: _allCoursesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (snapshot.hasError) {
                          return Text('Erreur: ${snapshot.error}');
                        } else {
                          final courses = snapshot.data ?? [];
                          return ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: courses.length,
                            itemBuilder: (context, index) {
                              final course = courses[index];
                              return CourseCardVertical(
                                course: course,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CourseDetailPage(course: course),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => const Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: EdgeInsets.all(24),
                child: ChatDialog(),
              ),
            );
          },
          icon: const Icon(Icons.smart_toy_outlined),
          label: const Text('Chatbot'),
        ),

      );
    }
  }

  class _HeroStat extends StatelessWidget {
    final String label;
    final String value;

    const _HeroStat({required this.label, required this.value});

    @override
    Widget build(BuildContext context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      );
    }
  }

  class _PartnerLogo extends StatelessWidget {
    final String text;

    const _PartnerLogo({required this.text});

    @override
    Widget build(BuildContext context) {
      return Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.black54,
        ),
      );
    }
  }

  // ===================== CARDS COURS =====================

  class _CourseCardGrid extends StatelessWidget {
    final Course course;

    const _CourseCardGrid({required this.course});

    @override
    Widget build(BuildContext context) {
      return Card(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: course.thumbnailUrl.isNotEmpty
                  ? Image.network(
                course.thumbnailUrl,
                width: double.infinity,
                fit: BoxFit.cover,
              )
                  : Container(
                color: Colors.grey.shade300,
                child: const Center(
                  child: Icon(Icons.play_circle_fill, size: 40),
                ),
              ),
            ),
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${course.category} • ${course.level}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: const [
                      Icon(Icons.star,
                          size: 14, color: Colors.amber),
                      Icon(Icons.star,
                          size: 14, color: Colors.amber),
                      Icon(Icons.star,
                          size: 14, color: Colors.amber),
                      Icon(Icons.star_half,
                          size: 14, color: Colors.amber),
                      Icon(Icons.star_border,
                          size: 14, color: Colors.amber),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  class CourseCardVertical extends StatelessWidget {
    final Course course;
    final VoidCallback onTap;

    const CourseCardVertical({
      super.key,
      required this.course,
      required this.onTap,
    });

    @override
    Widget build(BuildContext context) {
      return Card(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          onTap: onTap,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: course.thumbnailUrl.isNotEmpty
                ? Image.network(
              course.thumbnailUrl,
              width: 60,
              fit: BoxFit.cover,
            )
                : Container(
              color: Colors.grey.shade300,
              width: 60,
              height: 40,
              child: const Icon(Icons.play_circle_fill),
            ),
          ),
          title: Text(course.title),
          subtitle: Text('${course.category} • ${course.level}'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        ),
      );
    }
  }

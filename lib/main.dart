import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Local testing mode: $e");
  }
  runApp(const LearnEazeApp());
}

// Global data
Map<String, int> quizScores = {};
UserData? currentUser;

class UserData {
  final String name, email, className;
  UserData({required this.name, required this.email, required this.className});
}

// App
class LearnEazeApp extends StatelessWidget {
  const LearnEazeApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Learn Eaze',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6F4E37),
        scaffoldBackgroundColor: const Color(0xFFFDFCFB),
      ),
      home: const LoginScreen(),
    );
  }
}

// Login Screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  Future<void> _login() async {
    try {
      UserCredential userCred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCred.user!.uid)
          .get();

      if (userDoc.exists) {
        currentUser = UserData(
          name: userDoc['name'],
          email: _email.text,
          className: userDoc['className'],
        );
      }

      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardScreen()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Form(
            key: _formKey,
            child: Column(children: [
              const Icon(Icons.auto_stories, size: 80, color: Color(0xFF6F4E37)),
              const SizedBox(height: 20),
              const Text("Learn Eaze", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF6F4E37))),
              const SizedBox(height: 40),
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder(), prefixIcon: Icon(Icons.email)),
                validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock)),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6F4E37), foregroundColor: Colors.white),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) _login();
                  },
                  child: const Text("LOGIN", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpScreen())),
                  child: const Text("Don't have an account? Sign Up"))
            ]),
          ),
        ),
      ),
    );
  }
}

// SignUp Screen
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _class = TextEditingController();
  final _password = TextEditingController();

  Future<void> _register() async {
    try {
      UserCredential userCred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      await FirebaseFirestore.instance.collection('users').doc(userCred.user!.uid).set({
        'name': _name.text.trim(),
        'className': _class.text.trim(),
        'email': _email.text.trim(),
        'createdAt': DateTime.now(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Success! Please login.")));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: "Full Name", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _class, decoration: const InputDecoration(labelText: "Class", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _email, decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder())),
          const SizedBox(height: 15),
          TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder())),
          const SizedBox(height: 30),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: _register, child: const Text("REGISTER"))),
        ]),
      ),
    );
  }
}

// Dashboard
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Learn Eaze Dashboard"), centerTitle: true),
      drawer: _buildAppDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text("Welcome, ${currentUser?.name}!", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF6F4E37))),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: _topicCard(context, "Solar System", Icons.wb_sunny_outlined)),
            const SizedBox(width: 15),
            Expanded(child: _topicCard(context, "Human Body", Icons.accessibility_new)),
          ]),
          const SizedBox(height: 30),
          const Text("Recent Scores", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(
              child: quizScores.isEmpty
                  ? const Center(child: Text("Start studying to take your first quiz!"))
                  : ListView(
                  children: quizScores.entries
                      .map((e) => Card(child: ListTile(title: Text(e.key), trailing: Text("${e.value}%", style: const TextStyle(fontWeight: FontWeight.bold)))))
                      .toList())),
        ]),
      ),
    );
  }

  Widget _topicCard(BuildContext context, String title, IconData icon) => InkWell(
    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ContentScreen(module: title))).then((_) => setState(() {})),
    child: Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 50, color: const Color(0xFF6F4E37)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    ),
  );
}

// Drawer
Widget _buildAppDrawer(BuildContext context, {String? currentModule, int? currentIndex, Function(int)? onJump}) {
  return Drawer(
    child: Column(
      children: [
        UserAccountsDrawerHeader(
          decoration: const BoxDecoration(color: Color(0xFF6F4E37)),
          accountName: Text(currentUser?.name ?? "Student", style: const TextStyle(fontWeight: FontWeight.bold)),
          accountEmail: Text(currentUser?.email ?? ""),
          currentAccountPicture: const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Color(0xFF6F4E37), size: 40)),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              ListTile(
                leading: const Icon(Icons.dashboard),
                title: const Text("Dashboard Home"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const DashboardScreen()), (route) => false);
                },
              ),
              const Divider(),
              if (currentModule == null) ...[
                ListTile(
                  leading: const Icon(Icons.wb_sunny_outlined),
                  title: const Text("Solar System"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ContentScreen(module: "Solar System")));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.accessibility_new),
                  title: const Text("Human Body"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ContentScreen(module: "Human Body")));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.map, color: Colors.blue),
                  title: const Text("Map Test"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MapTest()));
                  },
                ),
              ],
            ],
          ),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Logout", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
          },
        ),
        const SizedBox(height: 10),
      ],
    ),
  );
}

// Map Test Screen
class MapTest extends StatelessWidget {
  const MapTest({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Map Test")),
      body: const Center(child: Text("Google Map will go here")),
    );
  }
}

// ---------------- Content Screen ----------------
class ContentScreen extends StatefulWidget {
  final String module;
  const ContentScreen({super.key, required this.module});
  @override
  State<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends State<ContentScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final sections = ModuleData.sections[widget.module]!;
    final section = sections[index];

    return Scaffold(
      appBar: AppBar(title: Text(widget.module)),
      drawer: _buildAppDrawer(context,
          currentModule: widget.module,
          currentIndex: index,
          onJump: (i) => setState(() => index = i)),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                      height: 250, width: double.infinity, color: Colors.grey[200],
                      child: const Icon(Icons.image, size: 50, color: Colors.grey)
                  ),
                ),
                const SizedBox(height: 20),
                Text(section.title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF6F4E37))),
                const Divider(height: 20),
                Text(section.content, style: const TextStyle(fontSize: 18, height: 1.6)),
                const SizedBox(height: 20),
              ]),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              if (index > 0) ElevatedButton(onPressed: () => setState(() => index--), child: const Text("Previous")) else const SizedBox(width: 10),
              index < sections.length - 1
                  ? ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6F4E37), foregroundColor: Colors.white), onPressed: () => setState(() => index++), child: const Text("Next"))
                  : ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(module: widget.module))), child: const Text("Start Quiz")),
            ]),
          )
        ],
      ),
    );
  }
}

// ---------------- Quiz Screen ----------------
class QuizScreen extends StatefulWidget {
  final String module;
  const QuizScreen({super.key, required this.module});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int score = 0, qIndex = 0;
  late List<QuizQuestion> quizSelection;

  @override
  void initState() {
    super.initState();
    List<QuizQuestion> all = List.from(ModuleData.quizzes[widget.module]!);
    all.shuffle();
    quizSelection = all.take(10).toList();
  }

  void _confirmQuit() {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Exit Quiz?"),
          content: const Text("Your progress will be lost. Are you sure?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("STAY")),
            TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text("QUIT", style: TextStyle(color: Colors.red))),
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final q = quizSelection[qIndex];
    return Scaffold(
      appBar: AppBar(title: Text("${widget.module} Quiz"), actions: [IconButton(icon: const Icon(Icons.close), onPressed: _confirmQuit)]),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(children: [
          LinearProgressIndicator(value: (qIndex + 1) / quizSelection.length),
          const SizedBox(height: 20),
          Text("Question ${qIndex + 1} of 10", style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Text(q.question, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          Expanded(
            child: ListView.builder(
              itemCount: 4,
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: OutlinedButton(
                        onPressed: () {
                          if (i == q.answer) score++;
                          if (qIndex < quizSelection.length - 1) {
                            setState(() => qIndex++);
                          } else {
                            quizScores[widget.module] = ((score / quizSelection.length) * 100).toInt();
                            Navigator.popUntil(context, (r) => r.isFirst);
                          }
                        },
                        child: Text(q.options[i], style: const TextStyle(fontSize: 16)))),
              ),
            ),
          ),
          TextButton(onPressed: _confirmQuit, child: const Text("Quit Quiz", style: TextStyle(color: Colors.grey)))
        ]),
      ),
    );
  }
}

// ---------------- Module Data ----------------
class Section {
  final String title, content, imageUrl;
  Section({required this.title, required this.content, required this.imageUrl});
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;
  QuizQuestion({required this.question, required this.options, required this.answer});
}

class ModuleData {
  static final Map<String, List<Section>> sections = {
    "Solar System": [
      Section(title: "The Sun", content: "The Sun is the star at the center...", imageUrl: ""),
      Section(title: "Mercury", content: "Mercury is the smallest planet...", imageUrl: ""),
      Section(title: "Venus", content: "Venus is the second planet...", imageUrl: ""),
    ],
    "Human Body": [
      Section(title: "Skeletal System", content: "The skeletal system provides...", imageUrl: ""),
      Section(title: "Muscular System", content: "The muscular system allows...", imageUrl: ""),
    ],
  };

  static final Map<String, List<QuizQuestion>> quizzes = {
    "Solar System": [
      QuizQuestion(question: "Which planet is closest to the Sun?", options: ["Mercury", "Venus", "Earth", "Mars"], answer: 0),
      QuizQuestion(question: "Which planet is known as the Red Planet?", options: ["Mars", "Earth", "Jupiter", "Venus"], answer: 0),
    ],
    "Human Body": [
      QuizQuestion(question: "How many bones are in the adult human body?", options: ["206", "205", "201", "210"], answer: 0),
      QuizQuestion(question: "Which organ pumps blood throughout the body?", options: ["Heart", "Lungs", "Liver", "Kidney"], answer: 0),
    ],
  };
}

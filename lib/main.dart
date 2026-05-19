import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/home_page.dart';
import 'screens/company_dashboard_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

final ThemeData purpleTheme = ThemeData(
  primarySwatch: Colors.purple,
  primaryColor: Colors.purple,
  scaffoldBackgroundColor: const Color(
    0xFFF8F9FA,
  ), // الخلفية الرمادية الفاتحة المريحة للعين

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.purple.withOpacity(0.04), // خلفية ناعمة جوه حقول الإدخال
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none, // إخفاء البوردر الحاد القديم
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: Colors.purple.withOpacity(0.1), width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.purple, width: 2.0),
    ),
    labelStyle: const TextStyle(color: Colors.purple, fontSize: 14),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      minimumSize: const Size(double.infinity, 54), // طول مناسب ومريح للضغط
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
    ),
  ),
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: purpleTheme,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purple,
      body: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(80),
          child: Image.network(
            "https://cdn-icons-png.flaticon.com/512/3135/3135715.png",
            width: 160,
          ),
        ),
      ),
    );
  }
}

enum UserRole { student, company }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  UserRole? _role = UserRole.student;

  bool isLoading = false;
  bool get isFormValid =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty &&
      _role != null;

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> login() async {
    if (!isFormValid) {
      showError("Please fill all fields and select a role.");
      return;
    }
    setState(() => isLoading = true);
    try {
      // Attempt login with Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      // Fetch user record from Firestore if you want additional role verification storage in reality.
      // Here we simulate: If email contains "company", treat as company account, else student

      final bool isCompanyAcc = _role == UserRole.company;
      final bool isStudentAcc = _role == UserRole.student;

      if (isCompanyAcc && !_emailController.text.contains("company")) {
        showError('Not a company account. Please check role and email.');
        setState(() => isLoading = false);
        return;
      } else if (isStudentAcc && _emailController.text.contains("company")) {
        showError('Not a student account. Please check role and email.');
        setState(() => isLoading = false);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login Successful"),
          backgroundColor: Colors.green,
        ),
      );

      // Only allow navigation after successful login
      if (isStudentAcc) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomePage()),
        );
      } else if (isCompanyAcc) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => CompanyDashboardPage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        showError('No user found for that email.');
      } else if (e.code == 'wrong-password') {
        showError('Wrong password provided for that user.');
      } else {
        showError(e.message ?? 'Authentication error');
      }
    } catch (e) {
      showError('An unexpected error occurred.');
    }
    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        elevation: 0,
        backgroundColor: Colors.purple,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  "https://cdn-icons-png.flaticon.com/512/3135/3135715.png",
                  height: 100,
                ),
                const SizedBox(height: 35),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    prefixIcon: Icon(Icons.email, color: Colors.purple),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    prefixIcon: Icon(Icons.lock, color: Colors.purple),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Role",
                    style: TextStyle(
                      color: Colors.purple[900],
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio<UserRole>(
                      value: UserRole.student,
                      groupValue: _role,
                      onChanged: (val) => setState(() => _role = val),
                      activeColor: Colors.purple,
                    ),
                    const Text('Student'),
                    Radio<UserRole>(
                      value: UserRole.company,
                      groupValue: _role,
                      onChanged: (val) => setState(() => _role = val),
                      activeColor: Colors.purple,
                    ),
                    const Text('Company'),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: isFormValid && !isLoading ? login : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFormValid && !isLoading
                        ? Colors.purple
                        : Colors.purple.shade200,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Login"),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RegisterPage(),
                      ),
                    );
                  },
                  child: const Text(
                    "Create Account",
                    style: TextStyle(
                      color: Colors.purple,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  UserRole? _role = UserRole.student;
  bool isLoading = false;
  bool get isFormValid =>
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.trim().isNotEmpty &&
      _role != null;

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> register() async {
    if (!isFormValid) {
      showError("Please fill all fields and select a role.");
      return;
    }
    setState(() => isLoading = true);
    try {
      // 1. إنشاء الحساب بالإيميل والباسورد
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      // 🔥 2. السطر السحري الناقص (تحديث الاسم الحقيقي داخل الـ Firebase Auth):
      await userCredential.user?.updateDisplayName(_nameController.text.trim());

      final bool isCompanyAcc = _role == UserRole.company;

      if (isCompanyAcc && !_emailController.text.contains("company")) {
        showError(
          'Company accounts must have "company" in the email for this demo.',
        );
        setState(() => isLoading = false);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registration Successful"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        showError('Email already in use.');
      } else if (e.code == 'invalid-email') {
        showError('Invalid email.');
      } else if (e.code == 'weak-password') {
        showError('Weak password, minimum 6 chars.');
      } else {
        showError(e.message ?? 'Registration error');
      }
    } catch (e) {
      showError('An unexpected error occurred.');
    }
    setState(() => isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        backgroundColor: Colors.purple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.network(
                  "https://cdn-icons-png.flaticon.com/512/3135/3135715.png",
                  height: 90,
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Name",
                    prefixIcon: Icon(Icons.person, color: Colors.purple),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    prefixIcon: Icon(Icons.email, color: Colors.purple),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Password",
                    prefixIcon: Icon(Icons.lock, color: Colors.purple),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 18),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Role",
                    style: TextStyle(
                      color: Colors.purple[900],
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio<UserRole>(
                      value: UserRole.student,
                      groupValue: _role,
                      onChanged: (val) => setState(() => _role = val),
                      activeColor: Colors.purple,
                    ),
                    const Text('Student'),
                    Radio<UserRole>(
                      value: UserRole.company,
                      groupValue: _role,
                      onChanged: (val) => setState(() => _role = val),
                      activeColor: Colors.purple,
                    ),
                    const Text('Company'),
                  ],
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: isFormValid && !isLoading ? register : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFormValid && !isLoading
                        ? Colors.purple
                        : Colors.purple.shade200,
                    foregroundColor: Colors.white,
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Register"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

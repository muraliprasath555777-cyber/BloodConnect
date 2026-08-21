import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'firebase_options.dart';

const List<String> tamilNaduDistricts = [
  'Ariyalur', 'Chengalpattu', 'Chennai', 'Coimbatore', 'Cuddalore',
  'Dharmapuri', 'Dindigul', 'Erode', 'Kallakurichi', 'Kancheepuram',
  'Karur', 'Krishnagiri', 'Madurai', 'Mayiladuthurai', 'Nagapattinam',
  'Kanniyakumari', 'Namakkal', 'Perambalur', 'Pudukkottai', 'Ramanathapuram',
  'Ranipet', 'Salem', 'Sivaganga', 'Tenkasi', 'Thanjavur', 'Theni',
  'Thoothukudi', 'Tiruchirappalli', 'Tirunelveli', 'Tirupathur', 'Tiruppur',
  'Tiruvallur', 'Tiruvannamalai', 'Tiruvarur', 'Vellore', 'Viluppuram',
  'Virudhunagar', 'The Nilgiris',
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const BloodDonorFinderApp());
}

// ============================================================
// APP
// ============================================================

class BloodDonorFinderApp extends StatelessWidget {
  const BloodDonorFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BloodConnect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

// ============================================================
// AUTH GATE
// ============================================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Colors.red),
            ),
          );
        }

        if (snapshot.hasData) {
          return const MainNavigationPage();
        }

        return const LoginPage();
      },
    );
  }
}

// ============================================================
// LOGIN PAGE
// ============================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Login failed. Please try again.';
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = 'No account found or email/password is incorrect.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'user-disabled') {
        message = 'This account has been disabled.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.red,
                        child: Icon(Icons.bloodtype, color: Colors.white, size: 48),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'BloodConnect',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Login to continue',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      const SizedBox(height: 28),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your email';
                          }
                          if (!value.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => obscurePassword = !obscurePassword),
                            icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Enter your password';
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Login',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterAccountPage()),
                          );
                        },
                        child: const Text('Create a new account'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// CREATE ACCOUNT PAGE
// ============================================================

class RegisterAccountPage extends StatefulWidget {
  const RegisterAccountPage({super.key});

  @override
  State<RegisterAccountPage> createState() => _RegisterAccountPageState();
}

class _RegisterAccountPageState extends State<RegisterAccountPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Account creation failed. Please try again.';

      if (e.code == 'email-already-in-use') {
        message = 'This email is already registered.';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak. Use at least 6 characters.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'operation-not-allowed') {
        message = 'Email/Password authentication is not enabled in Firebase.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account creation failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text('Create Account'),
      ),
      backgroundColor: const Color(0xFFF8F8F8),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      const Text(
                        'Join BloodConnect',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 25),

                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Enter your email';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => obscurePassword = !obscurePassword,
                            ),
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'Use at least 6 characters';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      TextFormField(
                        controller: confirmController,
                        obscureText: obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => obscureConfirm = !obscureConfirm,
                            ),
                            icon: Icon(
                              obscureConfirm
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirm your password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Create Account',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MAIN NAVIGATION
// ============================================================

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() =>
      _MainNavigationPageState();
}

class _MainNavigationPageState
    extends State<MainNavigationPage> {

  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    FindDonorPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.red,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Find',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME PAGE
// ============================================================

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void openDonorRegistration(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const DonorRegistrationPage(),
      ),
    );
  }

  void openFindDonor(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FindDonorPage(),
      ),
    );
  }

  void openEmergencyRequest(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EmergencyRequestPage(),
      ),
    );
  }

  void openMyRequests(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyRequestsPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'BloodConnect',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            const Text(
              'Welcome 👋',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Find a blood donor near you',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            // NEED BLOOD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius:
                    BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  const Icon(
                    Icons.bloodtype,
                    color: Colors.white,
                    size: 45,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Need Blood?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Find nearby donors quickly',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        openFindDonor(context);
                      },
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Find Blood Donor',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: ActionCard(
                    icon:
                        Icons.volunteer_activism,
                    title: 'Become a Donor',
                    onTap: () {
                      openDonorRegistration(
                          context);
                    },
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: ActionCard(
                    icon: Icons.search,
                    title: 'Find Donor',
                    onTap: () {
                      openFindDonor(context);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [

                Expanded(
                  child: ActionCard(
                    icon: Icons.emergency,
                    title: 'Emergency',
                    onTap: () {
                      openEmergencyRequest(
                          context);
                    },
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: ActionCard(
                    icon: Icons.history,
                    title: 'My Requests',
                    onTap: () {
                      openMyRequests(context);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ActionCard(
                icon: Icons.volunteer_activism,
                title: 'Blood Requests',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BloodRequestsPage(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Icon(
                    Icons.info_outline,
                    color: Colors.red,
                    size: 30,
                  ),

                  SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      'Blood availability depends on '
                      'registered donors. Always confirm '
                      'donation eligibility with a blood bank '
                      'or medical professional.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ACTION CARD
// ============================================================

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius:
          BorderRadius.circular(16),
      child: Container(
        height: 125,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [

            Icon(
              icon,
              color: Colors.red,
              size: 36,
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DONOR REGISTRATION
// ============================================================

class DonorRegistrationPage extends StatefulWidget {
  const DonorRegistrationPage({super.key});

  @override
  State<DonorRegistrationPage> createState() =>
      _DonorRegistrationPageState();
}

class _DonorRegistrationPageState extends State<DonorRegistrationPage> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final areaController = TextEditingController();
  final phoneController = TextEditingController();

  String? selectedDistrict;
  String? selectedBloodGroup;

  bool availableToDonate = true;
  bool isLoading = false;

  final List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-',
  ];

  String get fullPhoneNumber => '+91${phoneController.text.trim()}';

  @override
  void dispose() {
    nameController.dispose();
    areaController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> registerDonor() async {
    if (!formKey.currentState!.validate()) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to register as a donor.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('donors').add({
        'userId': currentUser.uid,
        'userEmail': currentUser.email,
        'name': nameController.text.trim(),
        'bloodGroup': selectedBloodGroup,
        'area': areaController.text.trim(),
        'district': selectedDistrict,
        'phone': phoneController.text.trim(),
        'phoneVerified': false,
        'available': availableToDonate,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donor registered successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  InputDecoration inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text(
          'Become a Donor',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.volunteer_activism,
                color: Colors.red,
                size: 50,
              ),
              const SizedBox(height: 10),
              const Text(
                'Donor Registration',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Register yourself and help someone in need.',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
              const SizedBox(height: 28),

              TextFormField(
                controller: nameController,
                decoration: inputDecoration(
                  label: 'Full Name',
                  hint: 'Enter your full name',
                  icon: Icons.person,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.trim().length < 3) {
                    return 'Name must contain at least 3 characters';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: selectedBloodGroup,
                decoration: inputDecoration(
                  label: 'Blood Group',
                  icon: Icons.bloodtype,
                ),
                items: bloodGroups.map((group) {
                  return DropdownMenuItem<String>(
                    value: group,
                    child: Text(
                      group,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedBloodGroup = value);
                },
                validator: (value) =>
                    value == null ? 'Please select your blood group' : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: areaController,
                decoration: inputDecoration(
                  label: 'Area / Location',
                  hint: 'Example: Veeravanallur, Tirunelveli',
                  icon: Icons.location_on,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your area';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: selectedDistrict,
                decoration: inputDecoration(
                  label: 'District',
                  hint: 'Select your Tamil Nadu district',
                  icon: Icons.location_city,
                ),
                items: tamilNaduDistricts.map((district) {
                  return DropdownMenuItem<String>(
                    value: district,
                    child: Text(district),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => selectedDistrict = value);
                },
                validator: (value) =>
                    value == null ? 'Please select your district' : null,
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: inputDecoration(
                  label: 'Phone Number',
                  hint: '10-digit mobile number',
                  icon: Icons.phone,
                ).copyWith(
                  prefixText: '+91 ',
                  counterText: '',
                ),
                validator: (value) {
                  final phone = value?.trim() ?? '';
                  if (phone.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(phone)) {
                    return 'Enter a valid 10-digit Indian mobile number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '🙏 Please provide your real mobile number. We do not verify your number, so please enter a genuine number. Your number may help people in need contact you when appropriate.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Available to Donate',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    availableToDonate
                        ? 'You are currently available'
                        : 'You are currently unavailable',
                  ),
                  value: availableToDonate,
                  activeThumbColor: Colors.red,
                  onChanged: (value) {
                    setState(() => availableToDonate = value);
                  },
                ),
              ),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, color: Colors.red),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your personal information should not be displayed publicly. '
                        'Contact details will be shared only when appropriate.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : registerDonor,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.volunteer_activism),
                  label: Text(
                    isLoading ? 'Registering...' : 'Register as Donor',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FIND DONOR
// ============================================================

class FindDonorPage
    extends StatefulWidget {
  final String initialBloodGroup;

  const FindDonorPage({
    super.key,
    this.initialBloodGroup = 'All',
  });

  @override
  State<FindDonorPage> createState() =>
      _FindDonorPageState();
}

class _FindDonorPageState
    extends State<FindDonorPage> {

  late String selectedBloodGroup;
  final districtSearchController = TextEditingController();

  @override
  void dispose() {
    districtSearchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    const validGroups = [
      'All',
      'A+',
      'A-',
      'B+',
      'B-',
      'O+',
      'O-',
      'AB+',
      'AB-',
    ];

    selectedBloodGroup =
        validGroups.contains(widget.initialBloodGroup)
            ? widget.initialBloodGroup
            : 'All';
  }

  final List<String> bloodGroups = [
    'All',
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  Future<void> contactDonor(
    BuildContext context,
    String name,
    String phone,
  ) async {
    final cleanPhone = phone
        .trim()
        .replaceAll(RegExp(r'[\s-]+'), '');

    if (cleanPhone.isEmpty ||
        cleanPhone == 'Phone unavailable') {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Donor phone number is not available.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final uri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: Text(name),
              content: SelectableText(
                'Phone Number: $cleanPhone',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Close'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: cleanPhone),
                    );

                    if (!dialogContext.mounted) return;

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Phone number copied.',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Number'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open phone app. Number: $cleanPhone',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> showDonorDetails(
    BuildContext context,
    String name,
    String bloodGroup,
    String district,
    String area,
    String phone,
  ) async {
    final cleanPhone = phone.trim();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(
                  Icons.bloodtype,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blood Group: $bloodGroup',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'District: $district',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(area),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.phone,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SelectableText(
                      cleanPhone.isEmpty
                          ? 'Phone unavailable'
                          : cleanPhone,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
            if (cleanPhone.isNotEmpty &&
                cleanPhone != 'Phone unavailable')
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: cleanPhone),
                  );

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Phone number copied.',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copy'),
              ),
            if (cleanPhone.isNotEmpty &&
                cleanPhone != 'Phone unavailable')
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  contactDonor(
                    context,
                    name,
                    cleanPhone,
                  );
                },
                icon: const Icon(Icons.phone),
                label: const Text('Contact'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Find Donor',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Column(
        children: [

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: districtSearchController,
              decoration: InputDecoration(
                labelText: 'Search District',
                hintText: 'Type a Tamil Nadu district, e.g. Tirunelveli',
                prefixIcon: const Icon(Icons.location_on),
                suffixIcon: districtSearchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          districtSearchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.clear),
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(16),
            child:
                DropdownButtonFormField<String>(
              initialValue:
                  selectedBloodGroup,
              decoration:
                  InputDecoration(
                labelText:
                    'Select Blood Group',
                prefixIcon:
                    const Icon(
                  Icons.bloodtype,
                ),
                filled: true,
                fillColor:
                    Colors.white,
                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
              ),
              items:
                  bloodGroups.map((group) {
                return DropdownMenuItem<
                    String>(
                  value: group,
                  child:
                      Text(group),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedBloodGroup =
                      value;
                });
              },
            ),
          ),

          Expanded(
            child:
                StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore
                      .instance
                      .collection(
                          'donors')
                      .where(
                        'available',
                        isEqualTo: true,
                      )
                      .snapshots(),

              builder:
                  (context, snapshot) {

                if (snapshot
                        .connectionState ==
                    ConnectionState
                        .waiting) {
                  return const Center(
                    child:
                        CircularProgressIndicator(
                      color: Colors.red,
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child:
                        Padding(
                      padding:
                          const EdgeInsets
                              .all(20),
                      child: Text(
                        'Unable to load donors.\n\n'
                        '${snapshot.error}',
                        textAlign:
                            TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs
                        .isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [

                        Icon(
                          Icons.search_off,
                          size: 60,
                          color:
                              Colors.grey,
                        ),

                        SizedBox(
                            height: 15),

                        Text(
                          'No available donors found',
                          style:
                              TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final districtQuery =
                    districtSearchController.text.trim().toLowerCase();

                final donors = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final bloodMatches = selectedBloodGroup == 'All' ||
                      data['bloodGroup'] == selectedBloodGroup;

                  final donorDistrict =
                      (data['district'] ?? '').toString().trim().toLowerCase();
                  final donorArea =
                      (data['area'] ?? '').toString().trim().toLowerCase();

                  final districtMatches = districtQuery.isEmpty ||
                      donorDistrict.contains(districtQuery) ||
                      (donorDistrict.isEmpty && donorArea.contains(districtQuery));

                  return bloodMatches && districtMatches;
                }).toList();

                if (donors.isEmpty) {
                  return const Center(
                    child: Text(
                      'No donor available for this blood group.',
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 16,
                  ),
                  itemCount:
                      donors.length,
                  itemBuilder:
                      (context, index) {

                    final data =
                        donors[index]
                            .data()
                            as Map<String,
                                dynamic>;

                    final name =
                        data['name'] ??
                            'Unknown';

                    final bloodGroup =
                        data[
                                'bloodGroup'] ??
                            'Unknown';

                    final district =
                        (data['district'] ?? '').toString().trim();
                    final displayDistrict = district.isEmpty
                        ? 'District not specified'
                        : district;
                    final area =
                        data['area'] ??
                            'Location unavailable';

                    final phone =
                        (data['phone'] ??
                                data['contactNumber'] ??
                                data['mobileNumber'] ??
                                data['mobile'] ??
                                '')
                            .toString()
                            .trim();

                    final displayPhone =
                        phone.isEmpty
                            ? 'Phone unavailable'
                            : phone;

                    return Card(
                      margin:
                          const EdgeInsets
                              .only(
                        bottom: 12,
                      ),
                      elevation: 1,
                      shape:
                          RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius
                                .circular(
                          15,
                        ),
                      ),
                      child: ListTile(
                        onTap: () {
                          showDonorDetails(
                            context,
                            name.toString(),
                            bloodGroup.toString(),
                            displayDistrict,
                            area.toString(),
                            displayPhone,
                          );
                        },
                        contentPadding:
                            const EdgeInsets
                                .all(15),

                        leading:
                            CircleAvatar(
                          backgroundColor:
                              Colors.red
                                  .shade50,
                          child:
                              const Icon(
                            Icons.bloodtype,
                            color:
                                Colors.red,
                          ),
                        ),

                        title: Text(
                          name.toString(),
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        subtitle:
                            Padding(
                          padding:
                              const EdgeInsets
                                  .only(
                            top: 6,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              Text(
                                '$bloodGroup  •  $displayDistrict',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text('$area'),
                              const SizedBox(
                                height: 8,
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.phone,
                                    size: 15,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: Text(
                                      displayPhone,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 8,
                              ),
                              const Text(
                                'Tap to view contact details',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        trailing:
                            Container(
                          padding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration:
                              BoxDecoration(
                            color: Colors
                                .green
                                .shade50,
                            borderRadius:
                                BorderRadius
                                    .circular(
                              20,
                            ),
                          ),
                          child:
                              const Text(
                            'Available',
                            style:
                                TextStyle(
                              color:
                                  Colors.green,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


// ============================================================
// EMERGENCY BLOOD REQUEST
// ============================================================

class EmergencyRequestPage
    extends StatefulWidget {
  const EmergencyRequestPage({super.key});

  @override
  State<EmergencyRequestPage> createState() =>
      _EmergencyRequestPageState();
}

class _EmergencyRequestPageState
    extends State<EmergencyRequestPage> {

  final formKey =
      GlobalKey<FormState>();

  final patientController =
      TextEditingController();

  final locationController =
      TextEditingController();

  final hospitalController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  final unitsController =
      TextEditingController();

  String? selectedBloodGroup;

  String urgency = 'Urgent';

  bool isLoading = false;

  final List<String> bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  final List<String> urgencyLevels = [
    'Normal',
    'Urgent',
    'Critical',
  ];

  @override
  void dispose() {
    patientController.dispose();
    locationController.dispose();
    hospitalController.dispose();
    phoneController.dispose();
    unitsController.dispose();
    super.dispose();
  }

  Future<void> submitRequest() async {

    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final currentUser =
          FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception(
          'You must be logged in to submit a blood request.',
        );
      }

      await FirebaseFirestore.instance
          .collection('emergency_requests')
          .add({
        'userId':
            currentUser.uid,
        'userEmail':
            currentUser.email,
        'patientName':
            patientController.text.trim(),
        'bloodGroup':
            selectedBloodGroup,
        'location':
            locationController.text.trim(),
        'hospital':
            hospitalController.text.trim(),
        'phone':
            phoneController.text.trim(),
        'units':
            int.parse(
          unitsController.text.trim(),
        ),
        'urgency':
            urgency,
        'status':
            'Pending',
        'createdAt':
            FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Blood request submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const MyRequestsPage(),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text('Request failed: $e'),
          backgroundColor: Colors.red,
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  InputDecoration decoration(
    String label,
    IconData icon,
  ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius:
            BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        title: const Text(
          'Emergency Blood Request',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            children: [

              const Align(
                alignment:
                    Alignment.centerLeft,
                child: Text(
                  'Enter the patient and hospital details.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              TextFormField(
                controller:
                    patientController,
                decoration:
                    decoration(
                  'Patient Name',
                  Icons.person,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter patient name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue:
                    selectedBloodGroup,
                decoration:
                    decoration(
                  'Blood Group',
                  Icons.bloodtype,
                ),
                items:
                    bloodGroups.map((group) {
                  return DropdownMenuItem<
                      String>(
                    value: group,
                    child:
                        Text(group),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedBloodGroup =
                        value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Select blood group';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller:
                    locationController,
                decoration:
                    decoration(
                  'Location',
                  Icons.location_on,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter location';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller:
                    hospitalController,
                decoration:
                    decoration(
                  'Hospital Name',
                  Icons.local_hospital,
                ),
                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Enter hospital name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller:
                    phoneController,
                keyboardType:
                    TextInputType.phone,
                maxLength: 10,
                decoration:
                    decoration(
                  'Contact Number',
                  Icons.phone,
                ).copyWith(
                  counterText: '',
                ),
                validator: (value) {

                  if (value == null ||
                      value.isEmpty) {
                    return 'Enter contact number';
                  }

                  if (value.length != 10) {
                    return 'Enter 10-digit number';
                  }

                  if (!RegExp(
                    r'^[0-9]+$',
                  ).hasMatch(value)) {
                    return 'Only numbers are allowed';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller:
                    unitsController,
                keyboardType:
                    TextInputType.number,
                decoration:
                    decoration(
                  'Required Blood Units',
                  Icons.bloodtype,
                ),
                validator: (value) {

                  final units =
                      int.tryParse(
                    value ?? '',
                  );

                  if (units == null ||
                      units <= 0) {
                    return 'Enter valid blood units';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: urgency,
                decoration:
                    decoration(
                  'Urgency Level',
                  Icons.warning,
                ),
                items:
                    urgencyLevels.map((level) {
                  return DropdownMenuItem<
                      String>(
                    value: level,
                    child:
                        Text(level),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  setState(() {
                    urgency = value;
                  });
                },
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color:
                      Colors.red.shade50,
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),
                child: const Row(
                  children: [

                    Icon(
                      Icons.warning_amber,
                      color: Colors.red,
                    ),

                    SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'For a medical emergency, contact the '
                        'nearest hospital or emergency medical '
                        'service immediately.',
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed:
                      isLoading
                          ? null
                          : submitRequest,
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.send,
                        ),
                  label: Text(
                    isLoading
                        ? 'Submitting...'
                        : 'Submit Blood Request',
                    style:
                        const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        Colors.red,
                    foregroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MY REQUESTS
// ============================================================

class MyRequestsPage
    extends StatelessWidget {
  const MyRequestsPage({super.key});

  Future<void> cancelRequest(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {

    final currentUser =
        FirebaseAuth.instance.currentUser;

    final data =
        doc.data() as Map<String, dynamic>?;

    if (currentUser == null ||
        data?['userId'] != currentUser.uid) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You can only cancel your own blood requests.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {

      await doc.reference.update({
        'status': 'Cancelled',
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text('Request cancelled'),
          backgroundColor: Colors.red,
        ),
      );

    } catch (e) {

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text('Failed: $e'),
        ),
      );
    }
  }

  Future<void> markFulfilled(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {

    final currentUser =
        FirebaseAuth.instance.currentUser;

    final data =
        doc.data() as Map<String, dynamic>?;

    if (currentUser == null ||
        data?['userId'] != currentUser.uid) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'You can only update your own blood requests.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirm =
        await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title:
              const Text(
            'Mark as Fulfilled?',
          ),
          content:
              const Text(
            'Are you sure this blood request has been fulfilled?',
          ),
          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  false,
                );
              },
              child:
                  const Text('No'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  true,
                );
              },
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.green,
                foregroundColor:
                    Colors.white,
              ),
              child:
                  const Text('Fulfill'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {

      await doc.reference.update({
        'status': 'Fulfilled',
        'updatedAt':
            FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Request marked as Fulfilled',
          ),
          backgroundColor:
              Colors.green,
        ),
      );

    } catch (e) {

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text('Failed: $e'),
        ),
      );
    }
  }

  Color statusColor(
    String status,
  ) {

    switch (status) {
      case 'Fulfilled':
        return Colors.green;

      case 'Cancelled':
        return Colors.red;

      default:
        return Colors.orange;
    }
  }

  Stream<QuerySnapshot> _userRequestsStream() {
    final currentUser =
        FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return FirebaseFirestore.instance
          .collection('emergency_requests')
          .where(
            'userId',
            isEqualTo: '__NO_SIGNED_IN_USER__',
          )
          .snapshots();
    }

    return FirebaseFirestore.instance
        .collection('emergency_requests')
        .where(
          'userId',
          isEqualTo: currentUser.uid,
        )
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'My Requests',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: _userRequestsStream(),

        builder:
            (context, snapshot) {

          if (snapshot
                  .connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(
                color: Colors.red,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load requests.\n'
                '${snapshot.error}',
                textAlign:
                    TextAlign.center,
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                children: [

                  Icon(
                    Icons.history,
                    size: 60,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 15),

                  Text(
                    'No blood requests yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          final requests =
              snapshot.data!.docs;

          return ListView.builder(
            padding:
                const EdgeInsets.all(16),
            itemCount:
                requests.length,
            itemBuilder:
                (context, index) {

              final doc =
                  requests[index];

              final data =
                  doc.data()
                      as Map<String,
                          dynamic>;

              final patient =
                  data['patientName'] ??
                      'Unknown Patient';

              final bloodGroup =
                  data['bloodGroup'] ??
                      'Unknown';

              final hospital =
                  data['hospital'] ??
                      'Unknown Hospital';

              final location =
                  data['location'] ??
                      'Unknown Location';

              final units =
                  data['units'] ?? 0;

              final urgency =
                  data['urgency'] ??
                      'Normal';

              final status =
                  data['status'] ??
                      'Pending';

              final color =
                  statusColor(status);

              return Card(
                margin:
                    const EdgeInsets.only(
                  bottom: 15,
                ),
                color:
                    Colors.red.shade50,
                elevation: 1,
                shape:
                    RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,
                    children: [

                      Row(
                        children: [

                          const CircleAvatar(
                            backgroundColor:
                                Colors.white,
                            child: Icon(
                              Icons.bloodtype,
                              color:
                                  Colors.red,
                            ),
                          ),

                          const SizedBox(
                              width: 12),

                          Expanded(
                            child: Text(
                              patient
                                  .toString(),
                              style:
                                  const TextStyle(
                                fontSize: 21,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),

                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  color.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                20,
                              ),
                            ),
                            child: Text(
                              urgency
                                  .toString(),
                              style:
                                  TextStyle(
                                color: color,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 18),

                      Text(
                        '🩸 Blood Group: $bloodGroup',
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const SizedBox(
                          height: 10),

                      Text(
                        '🏥 Hospital: $hospital',
                      ),

                      const SizedBox(
                          height: 8),

                      Text(
                        '📍 Location: $location',
                      ),

                      const SizedBox(
                          height: 8),

                      Text(
                        '🩸 Required Units: $units',
                      ),

                      const SizedBox(
                          height: 12),

                      Row(
                        children: [

                          const Text(
                            'Status: ',
                            style:
                                TextStyle(
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  color.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                15,
                              ),
                            ),
                            child: Text(
                              status.toString(),
                              style:
                                  TextStyle(
                                color: color,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 15),

                      if (status ==
                          'Pending')
                        const Padding(
                          padding: EdgeInsets.only(
                            bottom: 10,
                          ),
                          child: Text(
                            'Find available donors for this blood group:',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ),

                      if (status ==
                          'Pending') ...[

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FindDonorPage(
                                    initialBloodGroup:
                                        bloodGroup.toString(),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.search,
                            ),
                            label: const Text(
                              'Find Matching Donors',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(
                                vertical: 13,
                              ),
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  12,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [

                            Expanded(
                              child:
                                  OutlinedButton
                                      .icon(
                                onPressed: () {
                                  cancelRequest(
                                    context,
                                    doc,
                                  );
                                },
                                icon:
                                    const Icon(
                                  Icons
                                      .cancel_outlined,
                                  color:
                                      Colors.red,
                                ),
                                label:
                                    const Text(
                                  'Cancel Request',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.red,
                                  ),
                                ),
                                style:
                                    OutlinedButton
                                        .styleFrom(
                                  side:
                                      const BorderSide(
                                    color:
                                        Colors.red,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(
                                width: 12),

                            Expanded(
                              child:
                                  ElevatedButton
                                      .icon(
                                onPressed: () {
                                  markFulfilled(
                                    context,
                                    doc,
                                  );
                                },
                                icon:
                                    const Icon(
                                  Icons
                                      .check_circle_outline,
                                ),
                                label:
                                    const Text(
                                  'Mark Fulfilled',
                                ),
                                style:
                                    ElevatedButton
                                        .styleFrom(
                                  backgroundColor:
                                      Colors.green,
                                  foregroundColor:
                                      Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      if (status ==
                          'Fulfilled')
                        Container(
                          width:
                              double.infinity,
                          padding:
                              const EdgeInsets
                                  .all(12),
                          decoration:
                              BoxDecoration(
                            color: Colors
                                .green
                                .shade50,
                            borderRadius:
                                BorderRadius
                                    .circular(
                              10,
                            ),
                          ),
                          child:
                              const Text(
                            '✓ This blood request has been fulfilled.',
                            style:
                                TextStyle(
                              color:
                                  Colors.green,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),

                      if (status ==
                          'Cancelled')
                        Container(
                          width:
                              double.infinity,
                          padding:
                              const EdgeInsets
                                  .all(12),
                          decoration:
                              BoxDecoration(
                            color: Colors
                                .red
                                .shade50,
                            borderRadius:
                                BorderRadius
                                    .circular(
                              10,
                            ),
                          ),
                          child:
                              const Text(
                            '✕ This blood request has been cancelled.',
                            style:
                                TextStyle(
                              color:
                                  Colors.red,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}


// ============================================================
// BLOOD REQUESTS FOR DONORS
// ============================================================

class BloodRequestsPage extends StatelessWidget {
  const BloodRequestsPage({super.key});

  Future<void> contactRequester(
    BuildContext context,
    String phone,
  ) async {
    final cleanPhone = phone
        .trim()
        .replaceAll(RegExp(r'[\s-]+'), '');

    if (cleanPhone.isEmpty) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Requester phone number is not available.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final uri = Uri(
      scheme: 'tel',
      path: cleanPhone,
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Contact Requester'),
              content: SelectableText(
                'Phone Number: $cleanPhone',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Close'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: cleanPhone),
                    );

                    if (!dialogContext.mounted) return;

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Phone number copied.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy Number'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open phone app: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> respondToRequest(
    BuildContext context,
    DocumentSnapshot doc,
  ) async {
    final currentUser =
        FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login to respond to a request.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final data =
        doc.data() as Map<String, dynamic>;

    if (data['status'] != 'Pending') {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This request is no longer pending.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final respondedIds = List<String>.from(
      (data['respondedDonorIds'] ?? <dynamic>[])
          .map((item) => item.toString()),
    );

    if (respondedIds.contains(currentUser.uid)) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already responded to this request.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      await doc.reference.update({
        'respondedDonorIds': FieldValue.arrayUnion([
          currentUser.uid,
        ]),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Response sent successfully. You can now contact the requester.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to respond: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser =
        FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please login to view blood requests.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Blood Requests',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('emergency_requests')
            .where('status', isEqualTo: 'Pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Colors.red,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load blood requests.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No pending blood requests',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          final requests = snapshot.data!.docs.where((doc) {
            final data =
                doc.data() as Map<String, dynamic>;

            return data['userId'] != currentUser.uid;
          }).toList();

          if (requests.isEmpty) {
            return const Center(
              child: Text(
                'No blood requests from other users.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data =
                  doc.data() as Map<String, dynamic>;

              final patient =
                  (data['patientName'] ?? 'Unknown Patient').toString();

              final bloodGroup =
                  (data['bloodGroup'] ?? 'Unknown').toString();

              final hospital =
                  (data['hospital'] ?? 'Unknown Hospital').toString();

              final location =
                  (data['location'] ?? 'Unknown Location').toString();

              final units =
                  (data['units'] ?? 0).toString();

              final urgency =
                  (data['urgency'] ?? 'Normal').toString();

              final phone =
                  (data['phone'] ?? '').toString().trim();

              final urgencyColor =
                  urgency == 'Critical'
                      ? Colors.red
                      : urgency == 'Urgent'
                          ? Colors.orange
                          : Colors.blue;

              final respondedIds = List<String>.from(
                (data['respondedDonorIds'] ?? <dynamic>[])
                    .map((item) => item.toString()),
              );

              final alreadyResponded =
                  respondedIds.contains(currentUser.uid);

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.red,
                            child: Icon(
                              Icons.bloodtype,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              patient,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: urgencyColor.withValues(alpha: 0.12),
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                            child: Text(
                              urgency,
                              style: TextStyle(
                                color: urgencyColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '🩸 Blood Group: $bloodGroup',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text('🏥 Hospital: $hospital'),
                      const SizedBox(height: 7),
                      Text('📍 Location: $location'),
                      const SizedBox(height: 7),
                      Text('🩸 Required Units: $units'),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: phone.isEmpty
                                  ? null
                                  : () => contactRequester(
                                        context,
                                        phone,
                                      ),
                              icon: const Icon(Icons.phone),
                              label: const Text('Contact'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: alreadyResponded
                                  ? null
                                  : () => respondToRequest(
                                        context,
                                        doc,
                                      ),
                              icon: Icon(
                                alreadyResponded
                                    ? Icons.check
                                    : Icons.volunteer_activism,
                              ),
                              label: Text(
                                alreadyResponded
                                    ? 'Responded'
                                    : 'I Can Donate',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ============================================================
// PROFILE
// ============================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void openDonorRegistration(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const DonorRegistrationPage()),
    );
  }

  void openMyRequests(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MyRequestsPage()),
    );
  }

  Future<void> shareBloodConnect(BuildContext context) async {
    const shareText =
        'https://bloodconnect-c616e.web.app\n\n'
        '🩸 BloodConnect\n\n'
        'Find blood donors easily in Tamil Nadu using BloodConnect.\n'
        'Search by blood group and district and contact available donors.\n\n'
        'Open BloodConnect using the link above.\n\n'
        'BloodConnect – Help save lives through blood donation.';

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          title: 'Share BloodConnect',
          subject: 'BloodConnect - Blood Donor Finder',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open share options: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> logout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout?'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true) return;

    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'No email available';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.red,
              child: Icon(Icons.person, color: Colors.white, size: 55),
            ),
            const SizedBox(height: 15),
            const Text(
              'BloodConnect User',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              email,
              style: const TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            const Text(
              'Help save lives through blood donation',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            ProfileOption(
              icon: Icons.volunteer_activism,
              title: 'Become a Donor',
              onTap: () => openDonorRegistration(context),
            ),
            const SizedBox(height: 12),

            ProfileOption(
              icon: Icons.history,
              title: 'My Requests',
              onTap: () => openMyRequests(context),
            ),
            const SizedBox(height: 12),

            ProfileOption(
              icon: Icons.share,
              title: 'Share BloodConnect',
              onTap: () => shareBloodConnect(context),
            ),
            const SizedBox(height: 12),

            ProfileOption(
              icon: Icons.info_outline,
              title: 'About BloodConnect',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'BloodConnect',
                  applicationVersion: '1.0.0',
                  applicationIcon:
                      const Icon(Icons.bloodtype, color: Colors.red),
                  children: const [
                    Text(
                      'A blood donor finder application built using Flutter and Firebase.',
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),

            ProfileOption(
              icon: Icons.logout,
              title: 'Logout',
              onTap: () => logout(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// PROFILE OPTION
// ============================================================

class ProfileOption
    extends StatelessWidget {

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: Colors.red,
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        trailing:
            const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
      ),
    );
  }
}

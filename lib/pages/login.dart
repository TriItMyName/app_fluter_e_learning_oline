import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/widgets/app_textfield.dart';
import 'package:app_fluter_e_learning_oline/widgets/login_button.dart';
import 'package:app_fluter_e_learning_oline/widgets/square_tile_login.dart';
import 'register.dart';
import 'package:app_fluter_e_learning_oline/pages/root_app.dart';
import 'package:app_fluter_e_learning_oline/services/user_service.dart';
import '../model/users_model.dart';
import '../utils/data.dart' as appdata;

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final TextEditingController usernameController;
  late final TextEditingController passwordController;
  final UserService _userService = UserService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> signUserIn() async {
    FocusScope.of(context).unfocus();

    final email = usernameController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter email and password')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Show blocking loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // call login and get User object
      final User user = await _userService.login(email, password);

      // Use helper to update in-memory profile and persist the user map
      try {
        await appdata.setProfileFromMap(user.toJson());
      } catch (_) {}

      // Close loading
      try {
        Navigator.of(context).pop();
      } catch (_) {}

      if (!mounted) return;

      // Successful login -> go to RootApp
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const RootApp()),
      );
    } catch (e) {
      // Close loading if still open
      try {
        Navigator.of(context).pop();
      } catch (_) {}

      final message = e is Exception ? e.toString().replaceFirst('Exception: ', '') : 'Login failed';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use a scrollable layout so keyboard and small screens don't overflow
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColor.BgloginColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min, // don't expand to full height
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 30),

                  Icon(Icons.lock, size: 100),

                  const SizedBox(height: 24),

                  Text(
                    'Welcome Back you\'ve been missed!',
                    style: TextStyle(color: AppColor.textColor, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  AppTextField(
                    controller: usernameController,
                    hintText: 'Email',
                    obscureText: false,
                    icon: Icons.person,
                  ),

                  const SizedBox(height: 16),

                  AppTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                    icon: Icons.lock,
                  ),

                  const SizedBox(height: 12),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Forgot Password?',
                          style: TextStyle(color: AppColor.textColor, fontSize: 14),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  LoginButton(onTap: _isLoading ? null : signUserIn),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Divider(thickness: 0.7, color: AppColor.darker),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'Or continue with',
                          style: TextStyle(color: AppColor.textColor),
                        ),
                      ),
                      Expanded(
                        child: Divider(thickness: 0.7, color: AppColor.darker),
                      ),
                    ],
                  ),

                  const SizedBox(height: 50),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      SquareTile(imagePath: 'assets/image/icon_google.png'),

                      SizedBox(width: 25),

                      SquareTile(imagePath: 'assets/image/icon_apple.png'),
                    ],
                  ),

                  const SizedBox(height: 50),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Not a member? ',
                        style: TextStyle(
                          color: AppColor.textColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 5),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterPage()),
                          );
                        },
                        child: Text('Register now',
                            style: TextStyle(
                                color: AppColor.blue, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

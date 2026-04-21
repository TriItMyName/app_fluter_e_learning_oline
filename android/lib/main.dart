import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/utils/connectivity_service.dart';
import 'pages/root_app.dart';
import 'pages/login.dart';
import 'theme/color.dart';
import 'utils/data.dart' as appdata;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize the connectivity service
  ConnectivityService.instance.initialize();

  Widget initialHome = const LoginPage();

  try {
    await appdata.loadProfileFromStorage();
    if ((appdata.profile['name'] ?? '').toString().isNotEmpty) {
      initialHome = const RootApp();
    }
  } catch (_) {
    // ignore and show login page
  }

  runApp(MyApp(home: initialHome));
}

class MyApp extends StatelessWidget {
  final Widget? home;
  const MyApp({Key? key, this.home}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Online Course App',
      theme: ThemeData(
        primaryColor: AppColor.primary,
        scaffoldBackgroundColor: AppColor.appBgColor,
      ),
      builder: (context, child) {
        return ConnectivityWrapper(
          child: child ?? const SizedBox(),
        );
      },
      home: home,
    );
  }
}

class ConnectivityWrapper extends StatelessWidget {
  final Widget child;
  const ConnectivityWrapper({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        StreamBuilder<ConnectivityResult>(
          stream: ConnectivityService.instance.connectionStatusStream,
          builder: (context, snapshot) {
            final status = snapshot.data;
            if (status == ConnectivityResult.none) {
              return const Align(
                alignment: Alignment.bottomCenter,
                child: Material(
                  color: Colors.transparent,
                  child: ConnectivityBanner(),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}

class ConnectivityBanner extends StatelessWidget {
  const ConnectivityBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColor.red, // Or any color you prefer
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: const Text(
        'Không có kết nối mạng',
        style: TextStyle(color: AppColor.cardColor, fontSize: 14),
        textAlign: TextAlign.center,
      ),
    );
  }
}

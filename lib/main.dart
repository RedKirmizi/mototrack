import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/app_state.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/dashboard_screen.dart';
import 'services/auth_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();

  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyD2zgUfKT7WGxWZ73Hl2qqW90NdeyUAG3s",
      authDomain: "mototrack-16f2f.firebaseapp.com",
      projectId: "mototrack-16f2f",
      storageBucket: "mototrack-16f2f.firebasestorage.app",
      messagingSenderId: "946326621026",
      appId: "1:946326621026:web:c7befaff014df207823a3b"
    ),
  );
  runApp(const MotoTrackApp());
}

class MotoTrackApp extends StatelessWidget {
  const MotoTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'MotoTrack',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFFa4161a),
          scaffoldBackgroundColor: const Color(0xFF0b090a),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFFa4161a),
            secondary: Color(0xFFb1a7a6),
            surface: Color(0xFF161a1d),
            // background: Color(0xFF0b090a),
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onSurface: Colors.white,
            // onBackground: Colors.white,
          ),
          cardTheme: const CardThemeData(
            color: Color(0xFF161a1d),
            elevation: 4,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF161a1d),
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF161a1d),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFb1a7a6)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFb1a7a6)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFa4161a), width: 2),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFa4161a),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const DashboardScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
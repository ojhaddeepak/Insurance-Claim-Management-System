import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:insurance_claim_management_system/providers/claim_provider.dart';
import 'package:insurance_claim_management_system/screens/dashboard_screen.dart';
import 'package:insurance_claim_management_system/screens/create_claim_screen.dart';
import 'package:insurance_claim_management_system/screens/claim_details_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ClaimProvider()),
      ],
      child: MaterialApp(
        title: 'Insurance Claim Management',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF009688), // Teal
            secondary: const Color(0xFFFFC107), // Amber for highlights
            surface: const Color(0xFFF5F7FA), // Light greyish background
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Color(0xFF009688),
            foregroundColor: Colors.white,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              backgroundColor: const Color(0xFF009688),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const DashboardScreen(),
          '/create_claim': (context) => const CreateClaimScreen(),
          '/claim_details': (context) => const ClaimDetailsScreen(),
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:kisan_app/screens/krishi_learning.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';

// New import for crop recommendation screen
import 'screens/crop_recommendation_screen.dart';

// New import for yield prediction screen
import 'screens/yield_prediction_screen.dart';

import 'config/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/language_selection_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/climate_alert_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/helpline_numbers.dart'; // ✅ New Helpline screen import
import 'screens/krishi_learning_screen.dart'; // ✅ Krishi Learning screen import

import 'services/language_service.dart';
import 'services/auth_service.dart';
import 'services/location_service.dart';
import 'services/audio_service.dart';
import 'services/theme_service.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const KisanApp());
}

class KisanApp extends StatelessWidget {
  const KisanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => LanguageService()),
        ChangeNotifierProvider(create: (context) => AuthService()),
        ChangeNotifierProvider(create: (context) => LocationService()),
        ChangeNotifierProvider(create: (context) => AudioService()),
        ChangeNotifierProvider(create: (context) => ThemeService()),
      ],
      child: Consumer2<LanguageService, ThemeService>(
        builder: (context, languageService, themeService, child) {
          return MaterialApp(
            title: 'Kisan AI',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.themeMode,
            locale: Locale(
              languageService.selectedLanguage == 'kn' ? 'kn' : 'en',
            ),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('ml', 'IN'), // Malayalam
            ],

            // ✅ Routes added
            initialRoute: '/',
            routes: {
              '/': (context) => const AuthWrapper(),
              '/splash': (context) => const SplashScreen(isAuthenticated: false),
              '/language': (context) => LanguageSelectionScreen(),
              '/auth': (context) => AuthScreen(),
              '/dashboard': (context) => DashboardScreen(),
              '/climate_alert': (context) => ClimateAlertScreen(),
              '/marketplace': (context) => MarketplaceScreen(),
              '/helpline': (context) => const HelplineNumbersScreen(), // ✅ Helpline route
              '/krishi_learning': (context) => const KrishiLearningScreen(), // ✅ Krishi Learning route
              
              // New route for crop recommendation screen
              '/crop_recommendation': (context) => CropRecommendationScreen(),

              // New route for yield prediction screen
              '/yield_prediction': (context) => YieldPredictionScreen(),
            },
          );
        },
      ),
    );
  }
}
// Auth Wrapper to manage authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isAuthenticated) {
          // User is signed in, go directly to dashboard
          return const SplashScreen(isAuthenticated: true);
        }
        // User is not signed in, show normal splash -> language -> auth flow
        return const SplashScreen(isAuthenticated: false);
      },
    );
  }
}

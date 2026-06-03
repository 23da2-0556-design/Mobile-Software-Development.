import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'constants/app_colors.dart';
import 'providers/cart_provider.dart';
import 'providers/wishlist_provider.dart';
import 'providers/auth_provider.dart';
import 'screens/initial_splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Only seeds Firestore if the products collection is empty
    await DatabaseService().uploadSampleProductsIfEmpty();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const StyleSphereApp());
}

class StyleSphereApp extends StatelessWidget {
  const StyleSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // CartProvider listens to AuthProvider so it loads/clears the cart
        // whenever the signed-in user changes.
        ChangeNotifierProxyProvider<AuthProvider, CartProvider>(
          create: (_) => CartProvider(),
          update: (_, auth, cart) {
            // setUser is async-safe: it guards against redundant calls
            // and defers notifyListeners when needed to avoid build errors.
            cart!.setUser(auth.userId);
            return cart;
          },
        ),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
      ],
      child: MaterialApp(
        title: 'StyleSphere',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: AppColors.primaryBg,
          colorScheme: ColorScheme.dark(
            primary: AppColors.gold,
            secondary: AppColors.gold,
            surface: AppColors.cardBg,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primaryBg,
            elevation: 0,
            iconTheme: IconThemeData(color: AppColors.textPrimary),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: AppColors.cardBg,
            contentTextStyle: TextStyle(color: AppColors.textPrimary),
          ),
          useMaterial3: true,
        ),
        home: const InitialSplashScreen(),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tarim_piyasa/providers/auth_provider.dart';
import 'package:tarim_piyasa/screens/auth/login_screen.dart';
import 'package:tarim_piyasa/screens/main/home_screen.dart';
import 'package:tarim_piyasa/utils/theme.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.isLoggedIn) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryGreen,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo ve başlık
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                Icons.agriculture,
                size: 60,
                color: AppTheme.primaryGreen,
              ),
            ).animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 600.ms),
            
            const SizedBox(height: 30),
            
            // Uygulama adı
            Text(
              'Tarım Piyasa',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.white,
                fontFamily: 'Poppins',
              ),
            ).animate()
              .fadeIn(delay: 300.ms, duration: 600.ms)
              .slideY(begin: 0.3, duration: 600.ms),
            
            const SizedBox(height: 10),
            
            // Alt başlık
            Text(
              'Tarım ürünleri alım satım platformu',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.white.withOpacity(0.9),
                fontFamily: 'Poppins',
              ),
            ).animate()
              .fadeIn(delay: 600.ms, duration: 600.ms)
              .slideY(begin: 0.3, duration: 600.ms),
            
            const SizedBox(height: 60),
            
            // Yükleme göstergesi
            SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.white),
              ),
            ).animate()
              .fadeIn(delay: 900.ms, duration: 600.ms)
              .rotate(duration: 2.seconds, curve: Curves.linear)
              .repeat(),
            
            const SizedBox(height: 30),
            
            // Yükleme metni
            Text(
              'Yükleniyor...',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.white.withOpacity(0.8),
                fontFamily: 'Poppins',
              ),
            ).animate()
              .fadeIn(delay: 1200.ms, duration: 600.ms),
          ],
        ),
      ),
    );
  }
} 
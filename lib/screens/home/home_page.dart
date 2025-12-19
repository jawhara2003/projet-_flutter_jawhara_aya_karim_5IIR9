import 'package:flutter/material.dart';
import '../../models/user_model.dart' as app_models;
import '../../features/auth/services/auth_service.dart';
import '../tabs/fitness_program_tab.dart';
import '../tabs/my_program_tab.dart';
import '../tabs/my_goal_tab.dart';
import '../tabs/my_account_tab.dart';
import '../../features/auth/presentation/pages/login_page.dart';

class HomePage extends StatefulWidget {
  final int initialTabIndex;
  
  const HomePage({super.key, this.initialTabIndex = 0});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AuthService _authService = AuthService();
  late Future<app_models.User?> _userFuture;
  late int _selectedTabIndex;

  @override
  void initState() {
    super.initState();
    _selectedTabIndex = widget.initialTabIndex;
    _userFuture = _authService.getCurrentUser();
  }

  void _handleLogout() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<app_models.User?>(
      future: _userFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          // Log error and show error message instead of redirecting
          debugPrint('Error loading user: ${snapshot.error}');
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error loading user: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text('Back to Login'),
                  ),
                ],
              ),
            ),
          );
        }

        if (snapshot.data == null) {
          // User not found - try to reload or show error
          debugPrint('User data is null, attempting to reload...');
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  const Text('Loading user data...'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      // Retry loading user
                      setState(() {
                        _userFuture = _authService.getCurrentUser();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text('Back to Login'),
                  ),
                ],
              ),
            ),
          );
        }

        final user = snapshot.data!;

        return Scaffold(
          body: IndexedStack(
            index: _selectedTabIndex,
            children: [
              const FitnessProgramTab(),
              MyProgramTab(userId: user.id),
              MyGoalTab(userId: user.id, userGender: user.gender),
              MyAccountTab(
                user: user,
                onLogout: _handleLogout,
              ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: _selectedTabIndex,
            onTap: (index) {
              setState(() {
                _selectedTabIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center),
                label: 'Fitness Program',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.list),
                label: 'My Program',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.track_changes),
                label: 'My Goal',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'My Account',
              ),
            ],
          ),
        );
      },
    );
  }
}

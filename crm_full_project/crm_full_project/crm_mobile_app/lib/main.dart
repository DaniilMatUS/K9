import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/client_provider.dart';
import 'providers/report_provider.dart';
import 'services/api_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiService();
  runApp(CrmApp(api: api));
}

class CrmApp extends StatelessWidget {
  final ApiService api;
  const CrmApp({super.key, required this.api});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(api)..restoreSession()),
        ChangeNotifierProvider(create: (_) => ClientProvider(api)),
        ChangeNotifierProvider(create: (_) => ReportProvider(api)),
      ],
      child: MaterialApp(
        title: 'CRM Progress',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
          inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            if (auth.isAuthenticated) return const MainShell();
            return const LoginScreen();
          },
        ),
      ),
    );
  }
}

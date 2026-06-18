import 'package:discipline_mate/helpers/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/repositories/habit_repository.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/add_activity_view_model.dart';
import 'view_models/today_view_model.dart';
import 'presentation/screens/auth_screen.dart';
import 'presentation/screens/today_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://sabrkaigmozhojdemmou.supabase.co',
    anonKey: 'sb_publishable_4Q4BNJ8JRNfJBsxzgXEGqQ_QkicB4QO',
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<HabitRepository>(create: (_) => HabitRepository()),
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) => AuthViewModel(context.read<HabitRepository>()),
        ),
        ChangeNotifierProvider<TodayViewModel>(
          create: (context) => TodayViewModel(),
        ),
        ChangeNotifierProvider<AddActivityViewModel>(
          create: (context) =>
              AddActivityViewModel(context.read<HabitRepository>()),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DisciplineMate',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: FutureBuilder<String?>(
        future: LocalStorageService.instance.getUserId(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData &&
              snapshot.data != null &&
              snapshot.data!.isNotEmpty) {
            return const TodayScreen();
          }

          return const AuthScreen();
        },
      ),
    );
  }
}

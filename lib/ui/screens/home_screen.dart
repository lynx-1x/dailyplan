import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/agenda_provider.dart';
import 'agenda_screen.dart';
import 'week_screen.dart';
import 'routine_screen.dart';
import 'note_screen.dart';
import 'tips_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _pages = const [
    AgendaScreen(),
    WeekScreen(),
    RoutineScreen(),
    NoteScreen(),
    TipsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AgendaProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today), label: 'Agenda'),
          NavigationDestination(icon: Icon(Icons.calendar_view_week), label: 'Minggu'),
          NavigationDestination(icon: Icon(Icons.repeat), label: 'Rutinitas'),
          NavigationDestination(icon: Icon(Icons.note), label: 'Catatan'),
          NavigationDestination(icon: Icon(Icons.lightbulb), label: 'Tips'),
        ],
      ),
    );
  }
}

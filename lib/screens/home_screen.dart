import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_card.dart';
import 'calendar_screen.dart';
import 'agenda_screen.dart';
import 'settings_screen.dart';
import 'add_event_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    if (provider.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final screens = [
      _Dashboard(),
      const CalendarScreen(),
      const AgendaScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: Theme.of(context).brightness == Brightness.dark
                ? [const Color(0xFF0F1220), const Color(0xFF1A1F35)]
                : [const Color(0xFFEEF1FF), const Color(0xFFF9FAFF)],
          ),
        ),
        child: IndexedStack(index: _index, children: screens),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEventScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Agenda'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Kalender'),
          NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'Agenda'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Pengaturan'),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final now = DateTime.now();
    final todayEvents = provider.events.where((e) =>
        e.dateTime.year == now.year &&
        e.dateTime.month == now.month &&
        e.dateTime.day == now.day).toList();
    final upcoming = provider.events.where((e) => e.dateTime.isAfter(now)).take(5).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Text(
            DateFormat('EEEE, d MMMM y').format(now),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat('HH:mm').format(now),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          GlassCard(
            child: Row(
              children: [
                Expanded(child: _StatBox(label: 'Hari ini', value: '${todayEvents.length}', icon: Icons.today)),
                Expanded(child: _StatBox(label: 'Mendatang', value: '${upcoming.length}', icon: Icons.upcoming)),
                Expanded(child: _StatBox(label: 'Total', value: '${provider.events.length}', icon: Icons.event)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Agenda Hari Ini', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (todayEvents.isEmpty)
            GlassCard(
              child: Row(
                children: [
                  Icon(Icons.event_available, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Tidak ada agenda hari ini')),
                ],
              ),
            )
          else
            ...todayEvents.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                        child: Icon(Icons.schedule, color: Theme.of(context).colorScheme.primary),
                      ),
                      title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${DateFormat('HH:mm').format(e.dateTime)} • ${e.description}'),
                    ),
                  ),
                )),
          const SizedBox(height: 20),
          Text('Agenda Mendatang', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          if (upcoming.isEmpty)
            GlassCard(child: const Text('Belum ada agenda mendatang'))
          else
            ...upcoming.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.secondary.withOpacity(0.15),
                        child: Icon(Icons.event, color: Theme.of(context).colorScheme.secondary),
                      ),
                      title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(DateFormat('d MMM y • HH:mm').format(e.dateTime)),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatBox({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

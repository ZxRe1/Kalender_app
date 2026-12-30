import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../models/event.dart';
import '../widgets/glass_card.dart';
import 'event_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  List<Event> _eventsForDay(DateTime day, List<Event> all) {
    return all.where((e) =>
        e.dateTime.year == day.year &&
        e.dateTime.month == day.month &&
        e.dateTime.day == day.day).toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final events = provider.events;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          Text('Kalender', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GlassCard(
            child: TableCalendar<Event>(
              firstDay: DateTime(2000),
              lastDay: DateTime(2100),
              focusedDay: _focusedDay,
              calendarFormat: _format,
              selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
              eventLoader: (day) => _eventsForDay(day, events),
              startingDayOfWeek: StartingDayOfWeek.monday,
              availableCalendarFormats: const {
                CalendarFormat.month: 'Bulan',
                CalendarFormat.twoWeeks: '2 Minggu',
                CalendarFormat.week: 'Minggu',
              },
              onFormatChanged: (f) => setState(() => _format = f),
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
              onPageChanged: (focused) => _focusedDay = focused,
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 3,
              ),
              headerStyle: HeaderStyle(
                formatButtonShowsNext: false,
                titleCentered: true,
                formatButtonDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            DateFormat('EEEE, d MMMM y', 'id_ID').format(_selectedDay),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._buildDayEvents(context, _eventsForDay(_selectedDay, events)),
        ],
      ),
    );
  }

  List<Widget> _buildDayEvents(BuildContext context, List<Event> list) {
    if (list.isEmpty) {
      return [
        GlassCard(
          child: Row(
            children: const [
              Icon(Icons.event_busy, color: Colors.grey),
              SizedBox(width: 12),
              Expanded(child: Text('Tidak ada agenda pada tanggal ini')),
            ],
          ),
        )
      ];
    }
    return list
        .map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
                    child: Icon(Icons.event, color: Theme.of(context).colorScheme.primary),
                  ),
                  title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${DateFormat('HH:mm').format(e.dateTime)} • ${e.description}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => EventDetailsScreen(event: e)),
                    );
                  },
                ),
              ),
            ))
        .toList();
  }
}

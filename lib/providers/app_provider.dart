import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/event.dart';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final List<Event> _events = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _notificationsEnabled = true;
  String _languageCode = 'id';
  bool _loading = true;

  List<Event> get events => List.unmodifiable(_events);
  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;
  String get languageCode => _languageCode;
  bool get loading => _loading;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = ThemeMode.values[prefs.getInt('themeMode') ?? 0];
    _notificationsEnabled = prefs.getBool('notifications') ?? true;
    _languageCode = prefs.getString('language') ?? 'id';
    await _loadEvents();
    _loading = false;
    notifyListeners();
  }

  Future<void> _loadEvents() async {
    _events.clear();
    final data = await _db.getAllEvents();
    _events.addAll(data);
    notifyListeners();
  }

  Future<void> addEvent(Event event) async {
    final id = await _db.insertEvent(event);
    if (_notificationsEnabled) {
      await NotificationService.scheduleNotification(
        id, event.title, event.description, event.dateTime,
      );
    }
    await _loadEvents();
  }

  Future<void> updateEvent(Event event) async {
    await _db.updateEvent(event);
    await NotificationService.cancelNotification(event.id!);
    if (_notificationsEnabled) {
      await NotificationService.scheduleNotification(
        event.id!, event.title, event.description, event.dateTime,
      );
    }
    await _loadEvents();
  }

  Future<void> deleteEvent(int id) async {
    await _db.deleteEvent(id);
    await NotificationService.cancelNotification(id);
    await _loadEvents();
  }

  Future<List<Event>> searchEvents(String q) async {
    return await _db.searchEvents(q);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeMode', mode.index);
    notifyListeners();
  }

  Future<void> setNotifications(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', enabled);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
    notifyListeners();
  }
}

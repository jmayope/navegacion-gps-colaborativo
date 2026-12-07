import 'dart:math';

import 'package:flutter/material.dart';

String formatDate(DateTime date) {
  const months = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
  ];
  return '${date.day} de ${months[date.month - 1]} de ${date.year}';
}

String formatDateToYYYYMMDD(DateTime date) {
  return date.toIso8601String().split('T')[0];
}

String formatHours(num value, {bool useFraction = true}) {
  if (value == 0) return '0h';

  if (value == 1) return '1h';

  if (useFraction) {
    if (value == 0.5) return '1/2h';
    if (value == 0.25) return '1/4h';
    if (value == 0.75) return '3/4h';
  }

  final totalMinutes = (value * 60).round();

  if (totalMinutes < 60) {
    return '$totalMinutes min';
  }

  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;

  if (minutes == 0) {
    return '${hours}h';
  }

  return '${hours}h $minutes min';
}

String formatDateToISOWithTimezone(DateTime date) {
  return date.toIso8601String();
}

String capitalizeWords(String text) {
  return text
      .split(' ')
      .map((word) => word.isEmpty
          ? word
          : word[0].toUpperCase() + word.substring(1))
      .join(' ');
}

Map<String, IconData> MOODS = {
  "Muy malo": Icons.sentiment_very_dissatisfied,
  "Malo": Icons.sentiment_dissatisfied,
  "Normal": Icons.sentiment_neutral,
  "Bien": Icons.sentiment_satisfied,
  "Excelente": Icons.sentiment_very_satisfied
};

Map<String, IconData> INCIDENT_TYPES = {
  "Accidente": Icons.car_crash,
  "Robo": Icons.security,
  "Trafico": Icons.traffic,
  "Camino Cerrado": Icons.construction,
  "Peligroso": Icons.warning_amber_rounded
};

Map<String, Color> MOODS_COLORS = {
  "Muy malo": Colors.red,
  "Malo": Colors.amber,
  "Normal": Colors.yellow,
  "Bien": Colors.greenAccent,
  "Excelente": Colors.green
};

String timeAgo(DateTime dateTime) {
  final now = DateTime.now();
  final difference = dateTime.difference(now);

  final isFuture = difference.isNegative == false;
  final duration = difference.abs();

  if (duration.inSeconds < 60) {
    return isFuture ? 'En unos momentos' : 'Hace unos momentos';
  }

  if (duration.inMinutes < 60) {
    final minutes = duration.inMinutes;
    return isFuture ? 'En ${minutes} min' : 'Hace ${minutes} min';
  }

  if (duration.inHours < 24) {
    final hours = duration.inHours;
    return isFuture ? 'En ${hours} h' : 'Hace ${hours} h';
  }

  if (duration.inDays == 1) {
    return isFuture ? 'Mañana' : 'Ayer';
  }

  if (duration.inDays < 7) {
    final days = duration.inDays;
    return isFuture ? 'En ${days} días' : 'Hace ${days} días';
  }

  if (duration.inDays < 30) {
    final weeks = (duration.inDays / 7).floor();
    return isFuture ? 'En ${weeks} sem.' : 'Hace ${weeks} sem.';
  }

  if (duration.inDays < 365) {
    final months = (duration.inDays / 30).floor();
    return isFuture ? 'En ${months} meses' : 'Hace ${months} meses';
  }

  final years = (duration.inDays / 365).floor();
  return isFuture ? 'En ${years} años' : 'Hace ${years} años';
}

Color getRandomColor() {
  final random = Random();

  return Color.fromARGB(
    255,
    random.nextInt(256),
    random.nextInt(256),
    random.nextInt(256),
  );
}

const String TOKEN_NAME = "ngc_token";

const String ROUTE_STATUS_IN_PROGRESS = 'in_progress';
const String ROUTE_STATUS_COMPLETED = 'completed';

const String USERS =  'users';
const String USER_CONTACTS =  'user_contacts';
const String USER_SESSIONS =  'user_sessions';
const String CHATS =  'chats';
const String ROUTES =  'routes';
const String INCIDENTS =  'incidents';
const String SEGMENTS =  'segments';
const String SEGMENT_DETAILS =  'segment_details';
const String ROUTE_QUERIES =  'route_queries';
const String MOOD_STATES =  'mood_states';
const String MOVEMENT_HISTORY =  'movement_history';
const String COMPANION_REQUESTS = 'companion_requests';
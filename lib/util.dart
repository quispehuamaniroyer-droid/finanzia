import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _moneyFmt = NumberFormat.currency(symbol: 'S/ ', decimalDigits: 2);
String money(double v) => _moneyFmt.format(v);

const expenseCategories = [
  'Comida',
  'Transporte',
  'Estudios',
  'Ocio',
  'Salud',
  'Hogar',
  'Ropa',
  'Otros',
];

const incomeCategories = [
  'Mesada',
  'Sueldo',
  'Beca',
  'Ventas',
  'Otros ingresos',
];

List<String> categoriesFor(String type) =>
    type == 'gasto' ? expenseCategories : incomeCategories;

IconData iconFor(String category) {
  switch (category) {
    case 'Comida':
      return Icons.restaurant;
    case 'Transporte':
      return Icons.directions_bus;
    case 'Estudios':
      return Icons.school;
    case 'Ocio':
      return Icons.sports_esports;
    case 'Salud':
      return Icons.favorite;
    case 'Hogar':
      return Icons.home;
    case 'Ropa':
      return Icons.checkroom;
    case 'Mesada':
    case 'Sueldo':
    case 'Beca':
    case 'Ventas':
    case 'Otros ingresos':
      return Icons.savings;
    default:
      return Icons.category;
  }
}

const chartColors = [
  Color(0xFF2E7D32),
  Color(0xFF1565C0),
  Color(0xFFEF6C00),
  Color(0xFF6A1B9A),
  Color(0xFFC62828),
  Color(0xFF00838F),
  Color(0xFFAD1457),
  Color(0xFF546E7A),
];

String monthLabel(DateTime d) {
  final s = DateFormat('MMMM yyyy', 'es').format(d);
  return s[0].toUpperCase() + s.substring(1);
}

String dateLabel(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

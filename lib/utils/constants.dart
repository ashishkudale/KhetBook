import 'package:flutter/material.dart';

const kGreen800 = Color(0xFF2E7D32);
const kGreen600 = Color(0xFF43A047);
const kAmber700 = Color(0xFFF57F17);
const kRed700 = Color(0xFFC62828);
const kBlue800 = Color(0xFF1565C0);

const kSeasons = ['Kharif', 'Rabi', 'Zaid', 'Summer', 'Annual'];

const kQualityGrades = ['A+', 'A', 'B', 'C'];

const kCropSuggestions = [
  {'name': 'Wheat', 'marathi': 'गहू', 'season': 'Rabi'},
  {'name': 'Rice', 'marathi': 'तांदूळ', 'season': 'Kharif'},
  {'name': 'Cotton', 'marathi': 'कापूस', 'season': 'Kharif'},
  {'name': 'Soybean', 'marathi': 'सोयाबीन', 'season': 'Kharif'},
  {'name': 'Sugarcane', 'marathi': 'ऊस', 'season': 'Annual'},
  {'name': 'Maize', 'marathi': 'मका', 'season': 'Kharif'},
  {'name': 'Onion', 'marathi': 'कांदा', 'season': 'Rabi'},
  {'name': 'Tomato', 'marathi': 'टोमॅटो', 'season': 'Summer'},
  {'name': 'Groundnut', 'marathi': 'भुईमूग', 'season': 'Kharif'},
  {'name': 'Tur Dal', 'marathi': 'तूर', 'season': 'Kharif'},
  {'name': 'Chickpea', 'marathi': 'हरभरा', 'season': 'Rabi'},
  {'name': 'Jowar', 'marathi': 'ज्वारी', 'season': 'Kharif'},
];

const kSeasonColors = {
  'Kharif': Color(0xFF1565C0),
  'Rabi': Color(0xFF6A1B9A),
  'Zaid': Color(0xFFE65100),
  'Summer': Color(0xFFF57F17),
  'Annual': Color(0xFF2E7D32),
};

String fmtCurrency(double v) {
  if (v.abs() >= 100000) return '₹${(v / 100000).toStringAsFixed(1)}L';
  if (v.abs() >= 1000) return '₹${(v / 1000).toStringAsFixed(1)}K';
  return '₹${v.toStringAsFixed(0)}';
}

String fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

import 'package:flutter/material.dart';

class Produkt{

  const Produkt({required this.nazwa, required this.ocena, required this.cena, required this.obrazek, required this.opis});

  final String nazwa;
  final double ocena;
  final int cena;
  final String obrazek;
  final String opis;

  factory Produkt.fromJson(Map<String, dynamic> json) {
     return Produkt(
      nazwa: json['nazwa'] ?? 'Brak nazwy',
      ocena: (json['ocena'] ?? 0).toDouble(),
      cena: (json['cena'] ?? 0).toDouble(),
      opis: json['opis'] ?? 'Brak opisu',
      obrazek: json['obrazek'] ?? ''
    );
  }

}
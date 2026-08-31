import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class DataCuaca {
  final String namaKota;
  final double temperatur;
  final String deskripsi;
  final String iconCode;
  final int humidity;

  DataCuaca({
    required this.namaKota,
    required this.temperatur,
    required this.deskripsi,
    required this.iconCode,
    required this.humidity,
  });

  factory DataCuaca.fromJson(Map<String, dynamic> json) {
    return DataCuaca(
      namaKota: json['name']?.toString() ?? 'Unknown',
      temperatur: (json['main']?['temp'] as num?)?.toDouble() ?? 0.0,
      deskripsi: json['weather']?[0]?['description']?.toString() ?? 'No data',
      iconCode: json['weather']?[0]?['icon']?.toString() ?? '01d',
      humidity: (json['main']?['humidity'] as num?)?.toInt() ?? 0,
    );
  }
}

class CuacaService {
  static const String apiKey = 'b8dafac49f638da9a42c26ba3bd740e5';
  static const String baseUrl =
      'https://api.openweathermap.org/data/2.5/weather';

  static Future<DataCuaca> fetchWeather(String namaKota) async {
    final url = '$baseUrl?q=$namaKota&appid=$apiKey&units=metric&lang=id';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return DataCuaca.fromJson(jsonDecode(response.body));
    } else if (response.statusCode == 404) {
      throw Exception('Kota tidak ditemukan');
    } else {
      throw Exception('Gagal memuat data cuaca');
    }
  }
}

class TampilCuaca extends StatefulWidget {
  @override
  _TampilCuacaState createState() => _TampilCuacaState();
}

class _TampilCuacaState extends State<TampilCuaca> {
  final _kotaController = TextEditingController();
  DataCuaca? _dataCuaca;
  bool _isLoading = false;
  String? errorMessage;

  Future<void> _cariCuaca() async {
    if (_kotaController.text.isEmpty) {
      _showSnackBar('Masukkan nama kota!');
      return;
    }

    setState(() {
      _isLoading = true;
      errorMessage = null;
    });

    try {
      final data = await CuacaService.fetchWeather(_kotaController.text);
      setState(() {
        _dataCuaca = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
        _dataCuaca = null;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Info Cuaca')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: 'Masukkan nama kota',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: _cariCuaca,
                  icon: const Icon(Icons.search),
                ),
              ),
              controller: _kotaController,
              onSubmitted: (_) => _cariCuaca(),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _cariCuaca, child: const Text('Cari')),
            const SizedBox(height: 30),
            Expanded(child: _buildResult()),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Text(
          errorMessage!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_dataCuaca == null) {
      return const Center(
        child: Text(
          'Cari kota untuk melihat cuaca',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _dataCuaca!.namaKota,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Image.network(
          'https://openweathermap.org/img/wn/${_dataCuaca!.iconCode}@2x.png',
          width: 100,
          height: 100,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.cloud, size: 100, color: Colors.grey);
          },
        ),
        const SizedBox(height: 16),
        Text(
          '${_dataCuaca!.temperatur.toStringAsFixed(1)}°C',
          style: const TextStyle(fontSize: 48),
        ),
        const SizedBox(height: 8),
        Text(
          _dataCuaca!.deskripsi,
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ],
    );
  }
}
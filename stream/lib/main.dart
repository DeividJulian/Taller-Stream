import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: NoiseScreen(),
    );
  }
}

class NoiseScreen extends StatefulWidget {
  @override
  _NoiseScreenState createState() => _NoiseScreenState();
}

class _NoiseScreenState extends State<NoiseScreen> {
  final StreamController<double> _noiseController = StreamController<double>();
  final Random _random = Random();

  List<double> noiseHistory = [];
  int highNoiseCount = 0;

  double lastNoise = 50; // base inicial

  @override
  void initState() {
    super.initState();
    startNoiseSimulation();
  }

  void startNoiseSimulation() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      // 🔊 Generar ruido más realista (cambios suaves)
      double change = (_random.nextDouble() * 20) - 10;
      double noiseLevel = (lastNoise + change).clamp(0, 100);

      lastNoise = noiseLevel;

      // Guardar historial
      noiseHistory.add(noiseLevel);
      if (noiseHistory.length > 10) {
        noiseHistory.removeAt(0);
      }

      double average = getAverageNoise();

      // 🚨 alerta basada en promedio (más inteligente)
      if (average > 70) {
        highNoiseCount++;
      } else {
        highNoiseCount = 0;
      }

      _noiseController.sink.add(noiseLevel);
    });
  }

  @override
  void dispose() {
    _noiseController.close();
    super.dispose();
  }

  String getNoiseStatus(double value) {
    if (value < 30) return "🟢 Óptimo";
    if (value < 70) return "🟡 Aceptable";
    return "🔴 Crítico";
  }

  double getAverageNoise() {
    if (noiseHistory.isEmpty) return 0;
    return noiseHistory.reduce((a, b) => a + b) / noiseHistory.length;
  }

  String getTrend() {
    if (noiseHistory.length < 2) return "—";

    double last = noiseHistory[noiseHistory.length - 1];
    double prev = noiseHistory[noiseHistory.length - 2];

    if (last > prev) return "📈 Subiendo";
    if (last < prev) return "📉 Bajando";
    return "➖ Estable";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detector de Ruido PRO"),
        centerTitle: true,
      ),
      body: Center(
        child: StreamBuilder<double>(
          stream: _noiseController.stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Text("Esperando datos...");
            }

            double noise = snapshot.data!;
            double average = getAverageNoise();

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Nivel de ruido", style: TextStyle(fontSize: 20)),
                SizedBox(height: 10),

                Text(
                  noise.toStringAsFixed(2),
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                ),

                SizedBox(height: 20),

                Text(
                  getNoiseStatus(noise),
                  style: TextStyle(fontSize: 22),
                ),

                SizedBox(height: 20),

                Text(
                  "Promedio: ${average.toStringAsFixed(2)}",
                  style: TextStyle(fontSize: 18),
                ),

                SizedBox(height: 10),

                Text(
                  "Tendencia: ${getTrend()}",
                  style: TextStyle(fontSize: 18),
                ),

                SizedBox(height: 20),

                if (highNoiseCount >= 3)
                  Text(
                    "⚠️ Ruido alto sostenido",
                    style: TextStyle(fontSize: 20, color: Colors.red),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
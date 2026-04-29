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
      home: NoiseScreen(),
      debugShowCheckedModeBanner: false,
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

  @override
  void initState() {
    super.initState();
    startNoiseSimulation();
  }

  void startNoiseSimulation() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      double noiseLevel = _random.nextDouble() * 100;
      _noiseController.sink.add(noiseLevel);
    });
  }

  @override
  void dispose() {
    _noiseController.close();
    super.dispose();
  }

  String getNoiseStatus(double value) {
    if (value < 30) {
      return "🔇 Ambiente tranquilo";
    } else if (value < 70) {
      return "🔉 Ruido moderado";
    } else {
      return "🔊 Ambiente ruidoso";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detector de Ruido"),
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

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Nivel de ruido:",
                  style: TextStyle(fontSize: 20),
                ),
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
              ],
            );
          },
        ),
      ),
    );
  }
}
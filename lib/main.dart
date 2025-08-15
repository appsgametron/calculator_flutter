import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:developer';

void main() {
  runApp(const TireCalculatorApp());
}

class TireCalculatorApp extends StatelessWidget {
  const TireCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tire Unit Calculator',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TireCalculatorScreen(),
    );
  }
}

class TireCalculatorScreen extends StatefulWidget {
  const TireCalculatorScreen({super.key});

  @override
  State<TireCalculatorScreen> createState() => _TireCalculatorScreenState();
}

class _TireCalculatorScreenState extends State<TireCalculatorScreen> {
  final List<String> vehicleTypes = [
    "Please choose vehicle type",
    "Cycle",
    "Car / Van / Jeepney",
    "Motorcycle/Scooter/Tricycle",
    "HD Normal with high speeds",
    "HD with low speeds",
    "XHD Off-road industrial vehicle",
    "XHD Off-road ATV/Buggy/Utility Vehicle"
  ];

  final List<int> hiddenValues = [
    0, 31400, 32000, 24400, 21500, 21500, 8400, 20000
  ];

  String selectedVehicle = "Please choose vehicle type";
  final TextEditingController widthController = TextEditingController();
  final TextEditingController ratioController = TextEditingController();
  final TextEditingController rimController = TextEditingController();

  String resultText = "";
  String unitResult = "";

  bool isCycle = false;
  bool isHDLowSpeed = false;

  void calculateTireUnits() {
    try {
      final width = double.parse(widthController.text);
      final rim = double.parse(rimController.text);
      final rimSizeMM = rim * 25.4;

      double sidewallSize = 0;
      double tireHeight;

      if (isCycle) {
        tireHeight = (width * 2) + rimSizeMM;
      } else {
        final ratio = double.parse(ratioController.text);
        sidewallSize = width * (ratio / 100);
        tireHeight = (sidewallSize * 2) + rimSizeMM;
      }

      final circumference = tireHeight * 3.14159;
      final outerSurfaceArea = circumference * width;

      int selectedHiddenValue = hiddenValues[vehicleTypes.indexOf(selectedVehicle)];

      double unitCalculator;
      if (isCycle) {
        unitCalculator = (outerSurfaceArea + 30000) / selectedHiddenValue;
      } else if (isHDLowSpeed) {
        unitCalculator = (outerSurfaceArea * 1.2) / selectedHiddenValue;
      } else {
        unitCalculator = outerSurfaceArea / selectedHiddenValue;
      }

      int roundedUnits = unitCalculator.round();

      // Debug logs

      String result = "";
      if (!isCycle) {
        result += "Sidewall Size: ${sidewallSize.toStringAsFixed(6)} mm\n\n";
      }
      result += "Rim Size (mm): ${rimSizeMM.toStringAsFixed(6)} mm\n\n"
          "Tire Height: ${tireHeight.toStringAsFixed(6)} mm\n\n"
          "Tire Circumference: ${circumference.toStringAsFixed(6)} mm\n\n"
          "Outer Surface Area: ${outerSurfaceArea.toStringAsFixed(6)} mm²\n\n"
          "Unit Calculator (Before Rounding): ${unitCalculator.toStringAsFixed(6)}";

      setState(() {
        resultText = result;
        unitResult = roundedUnits.toString();
      });
    } catch (e) {
      setState(() {
        resultText = "Please enter valid numbers.";
        unitResult = "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool showFields = selectedVehicle != vehicleTypes[0];

    return Scaffold(
      appBar: AppBar(title: const Text("Tire Unit Calculator")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              isExpanded: true,
              value: selectedVehicle,
              items: vehicleTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedVehicle = value!;
                  isCycle = selectedVehicle == "Cycle";
                  isHDLowSpeed = selectedVehicle == "HD with low speeds";
                });
              },
            ),
            if (showFields) ...[
              TextField(
                controller: widthController,
                decoration: InputDecoration(
                  labelText: isCycle
                      ? "Width in mm (e.g. 57)"
                      : "Width (mm)",
                ),
                keyboardType: TextInputType.number,
              ),
              if (!isCycle)
                TextField(
                  controller: ratioController,
                  decoration: const InputDecoration(labelText: "Ratio (%)"),
                  keyboardType: TextInputType.number,
                ),
              TextField(
                controller: rimController,
                decoration: InputDecoration(
                  labelText: isCycle
                      ? "Rim in inches (e.g. 26)"
                      : "Rim Size (inches)",
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: calculateTireUnits,
                child: const Text("Calculate"),
              ),
              const SizedBox(height: 20),
              Text("Units: $unitResult",
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(resultText),
            ]
          ],
        ),
      ),
    );
  }
}

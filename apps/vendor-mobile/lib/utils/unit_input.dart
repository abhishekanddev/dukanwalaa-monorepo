import 'package:flutter/material.dart';

class UnitInput extends StatefulWidget {
  final Function(String, String) onChanged; // Callback to return value and unit

  UnitInput({required this.onChanged});

  @override
  _UnitInputState createState() => _UnitInputState();
}

class _UnitInputState extends State<UnitInput> {
  String selectedUnit = 'KG'; // Default unit
  TextEditingController valueController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: valueController,
            decoration: InputDecoration(labelText: 'Enter Value'),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              widget.onChanged(value, selectedUnit); // Return value and selected unit
            },
          ),
        ),
        SizedBox(width: 10),
        DropdownButton<String>(
          value: selectedUnit,
          items: ['KG', 'L', 'GM', 'ML', 'Pcs', 'Others'].map((unit) {
            return DropdownMenuItem<String>(
              value: unit,
              child: Text(unit),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedUnit = value!;
              widget.onChanged(valueController.text, selectedUnit); // Return updated value and unit
            });
          },
        ),
      ],
    );
  }
}

// Example usage
// UnitInput(onChanged: (value, unit) {
//   print('Value: $value, Unit: $unit');
// });

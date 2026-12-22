import 'package:flutter/material.dart';
import 'package:vendor/common/widgets/texts.dart';

class CategoryDropdown extends StatefulWidget {
  final List<Map<String, dynamic>>
      categories; // List of categories with id and name
  final Function(List<String>)
      onChanged; // Callback to return selected category IDs

  CategoryDropdown({required this.categories, required this.onChanged});

  @override
  _CategoryDropdownState createState() => _CategoryDropdownState();
}

class _CategoryDropdownState extends State<CategoryDropdown> {
  List<String> selectedCategories = [];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
          labelText: 'Select Categories', border: InputBorder.none),
      items: widget.categories.map((category) {
        return DropdownMenuItem<String>(
          value: category['id'].toString(),
          child: regularDynamic(category['name']),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          if (selectedCategories.contains(value)) {
            selectedCategories.remove(value);
          } else {
            selectedCategories.add(value!);
          }
          widget.onChanged(selectedCategories); // Return selected IDs
        });
      },
      isExpanded: true,
      hint:  regularDynamic('Select categories'),
      // Allow multiple selections
      isDense: true,
      // Add more properties as needed
    );
  }
}

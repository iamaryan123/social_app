import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CustomCardForDetail extends StatelessWidget {
  final String Title;
  final String Label1; // Custom label for status
  final String Label1value;
  final String Label2; // Custom label for priority
  final String Label2value;
  final String Label3; // Custom label for due date
  final String Label3value;
  final VoidCallback onDelete; // Callback for delete action
  final bool showDropdown; // Visibility for dropdown menu
  final List<String> dropdownItems; // Dropdown options
  final Function(String) onDropdownItemSelected; // Callback for dropdown item selection

  const CustomCardForDetail({
    super.key,
    required this.Title,
    required this.Label1,
    required this.Label1value,
    required this.Label2,
    required this.Label2value,
    required this.Label3,
    required this.Label3value,
    required this.onDelete, // Pass delete logic
    required this.showDropdown, // Control dropdown visibility
    required this.dropdownItems, // Dropdown options
    required this.onDropdownItemSelected, // Handle dropdown selection
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFF3F3F3),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4 , vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Dropdown Icon (PopupMenuButton)
            if (showDropdown)
              PopupMenuButton<String>(
                onSelected: (String selectedItem) {
                  onDropdownItemSelected(selectedItem);
                },
                icon: const Icon(Icons.arrow_drop_down, color: Colors.black),
                itemBuilder: (BuildContext context) {
                  return dropdownItems.map((String item) {
                    return PopupMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList();
                },
              ),
            // Main content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTaskDetailRow(Label1, Label1value),
                  _buildTaskDetailRow(Label2, Label2value),
                  _buildTaskDetailRow(Label3, Label3value),
                ],
              ),
            ),
            // Delete Icon
            IconButton(
              onPressed: onDelete, // Call delete logic
              icon: const FaIcon(
                FontAwesomeIcons.trashAlt, // Delete icon
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

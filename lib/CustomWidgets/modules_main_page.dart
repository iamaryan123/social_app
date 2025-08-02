import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart'; // For Date Formatting

class CustomFABPage extends StatefulWidget {
  final String centerText;
  final IconData fabIcon;
  final String bottomSheetTitle;
  final List<Widget> Function(BuildContext context) buildBottomSheetFields;
  final String collectionName; // Collection name in Firestore
  final Map<String, dynamic> Function() buildData; // Function to build data
  final Future<void> Function(BuildContext context)? onSave; // Callback for Save button

  const CustomFABPage({
    super.key,
    required this.centerText,
    required this.fabIcon,
    required this.bottomSheetTitle,
    required this.buildBottomSheetFields,
    required this.collectionName,
    required this.buildData,
    this.onSave,
  });

  @override
  State<CustomFABPage> createState() => _CustomFABPageState();
}

class _CustomFABPageState extends State<CustomFABPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          widget.centerText,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            backgroundColor: Colors.white,
            context: context,
            isScrollControlled: true,
            builder: (context) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 16,
                left: 16,
                right: 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    widget.bottomSheetTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...widget.buildBottomSheetFields(context),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context), // Close sheet
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300],
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: widget.onSave != null
                            ? () => widget.onSave!(context)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B263B) ,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
        child: Icon(widget.fabIcon),
      ),
    );
  }
}

// Custom Text Field
class CustomTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
   FocusNode? focusNode;
  void Function()?  onFieldSubmitted;

   CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.keyboardType,
    this.focusNode,
    this.onFieldSubmitted,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      focusNode: widget.focusNode,
      controller: widget.controller,
      onEditingComplete: widget.onFieldSubmitted,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      style: const TextStyle(
        color: Colors.black, // Custom style for input text
        fontSize: 18, // Input text size
      ),
      decoration: InputDecoration(
        
        labelStyle: const TextStyle(fontWeight: FontWeight.normal,fontSize: 16,color: Colors.grey),
        labelText: widget.label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.grey,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.black,
            width: 2.0,
          ),
        ),
        
      ),
    );
  }
}

// Custom Dropdown Field
class CustomDropdownField extends StatefulWidget {
  final String label;
  final List<String> items;
  final ValueChanged<String?>? onChanged;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.items,
    this.onChanged,
  });

  @override
  State<CustomDropdownField> createState() => _CustomDropdownFieldState();
}

class _CustomDropdownFieldState extends State<CustomDropdownField> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: const TextStyle(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.grey,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.black,
            width: 2.0,
          ),
        ),
      ),
      dropdownColor: Colors.white,
      items: widget.items
          .map((item) => DropdownMenuItem<String>(

        value: item,
        child: Text(item),
      ))
          .toList(),
      onChanged: widget.onChanged,
    );
  }
}

// Custom Date Picker Field
class CustomDatePickerField extends StatefulWidget {
  final String label;
  final TextEditingController controller;

  const CustomDatePickerField({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  State<CustomDatePickerField> createState() => _CustomDatePickerFieldState();
}

class _CustomDatePickerFieldState extends State<CustomDatePickerField> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,

      readOnly: true,
      decoration: InputDecoration(
        labelStyle: const TextStyle(fontWeight: FontWeight.normal,color: Colors.grey),
        labelText: widget.label,
        suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF1B263B)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.grey,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30.0),
          borderSide: const BorderSide(
            color: Colors.black,
            width: 2.0,
          ),
        ),
        filled: true, // Enable filling
        fillColor: Colors.white, // Set background color
      ),
      onTap: () async {
        DateTime? selectedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (selectedDate != null) {
          widget.controller.text =
              DateFormat('yyyy-MM-dd').format(selectedDate);
        }
      },
    );
  }
}

// Custom Time Picker Field
class CustomTimePickerField extends StatefulWidget {
  final String label;
  final TextEditingController controller;

  const CustomTimePickerField({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  State<CustomTimePickerField> createState() => _CustomTimePickerFieldState();
}

class _CustomTimePickerFieldState extends State<CustomTimePickerField> {
  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (pickedTime != null) {
      final formattedTime = pickedTime.format(context);
      widget.controller.text = formattedTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _selectTime(context),
      child: AbsorbPointer(
        child: TextField(
          controller: widget.controller,
          decoration: InputDecoration(labelStyle: TextStyle(color: Colors.grey),
            labelText: widget.label,
            hintText: 'HH:MM AM/PM',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(
                color: Colors.grey,
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(
                color: Colors.black,
                width: 2.0,
              ),
            ),
            filled: true, // Enable filling
            fillColor: Colors.white, // Set background color
            suffixIcon: const Icon(Icons.access_time, color: Color(0xFF1B263B)),
          ),
          keyboardType: TextInputType.none, // Prevent typing manually
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class CustomSearchBarWidget extends StatelessWidget {
  final ValueChanged<String>? onSearch; // Callback for search input
  final double? height; // Custom height for the search bar
  final double? width; // Custom width for the search bar

  const CustomSearchBarWidget({
    super.key,
    this.onSearch,
    this.height, // Optional height
    this.width, // Optional width
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        height: height ?? 45, // Default height if not provided
        width: width ?? 330, // Default width if not provided
        child: TextField(
          onChanged: onSearch, // Call the callback on input change
          decoration: InputDecoration(
            hintText: 'Search...',
            prefixIcon: const Icon(Icons.search, color: Color(0xFF1B263B)),
            contentPadding: const EdgeInsets.symmetric(vertical: 8), // Adjust vertical alignment
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(
                color: Color(0xFF1B263B),
                width: 1.5,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30.0),
              borderSide: const BorderSide(
                color: Color(0xFF003366),
                width: 2.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
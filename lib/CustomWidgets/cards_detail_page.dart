import 'package:flutter/material.dart';

class DynamicDetailCard extends StatelessWidget {
  final List<Map<String, String>> details;

  const DynamicDetailCard({
    super.key,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          //color: const Color(0x331B263B), // card background color
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...details.map((detail) => _buildDetailRow(detail['label']!, detail['value']!)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),  // Increased bottom padding for separation
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,  // Align labels and values to the start
        children: [
          // Label part
          Text(
            '$label ',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          // Value part inside a small container with limited height but wide width
          Container(
            width: double.infinity,  // Makes the container as wide as the parent widget
            height: 40.0, // You can adjust the height as needed
            padding: const EdgeInsets.symmetric(vertical: 8.0),  // Add padding for value text
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F3),
              border: Border.all(color: const Color(0xFFF3F3F3), width: 1),  // Optional: border for value container
              borderRadius: BorderRadius.circular(10),  // Optional: rounded corners
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14,  // Slightly smaller font for the value
                  color: Colors.black,
                ),
                overflow: TextOverflow.ellipsis,  // Ensure long text doesn't overflow out
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
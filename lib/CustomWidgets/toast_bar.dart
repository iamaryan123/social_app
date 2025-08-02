import 'package:flutter/material.dart';

void showCustomToast(BuildContext context, String message) {
  final overlay = Overlay.of(context);
  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      bottom: 50.0,  // Adjust the position for the desired distance from the bottom
      left: MediaQuery.of(context).size.width * 0.2,  // Centers the toast horizontally
      right: MediaQuery.of(context).size.width * 0.2, // Ensures equal margin on both sides
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.black54,  // White with 50% opacity
            borderRadius: BorderRadius.circular(30),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6, // Maximum width
            ),
            child: Text(
              message,
              style: const TextStyle(color: Colors.white),  // Text in black
              textAlign: TextAlign.center,  // Centers the text inside the box
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);

  // Remove the custom toast after 2 seconds
  Future.delayed(const Duration(seconds: 2), () {
    overlayEntry.remove();
  });
}

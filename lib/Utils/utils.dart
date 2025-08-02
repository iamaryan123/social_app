import 'package:flutter/material.dart';

void requestFocus(FocusNode focusNode,BuildContext context) {
  FocusScope.of(context).requestFocus(focusNode);
}

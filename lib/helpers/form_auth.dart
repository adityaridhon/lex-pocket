import 'package:flutter/material.dart';

final RegExp polaEmail = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

InputDecoration dekorasiInputAuth(String label, {Widget? ikon}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.grey, fontSize: 13),
    floatingLabelBehavior: FloatingLabelBehavior.always,
    suffixIcon: ikon,
    filled: true,
    fillColor: const Color(0xFFF4F4F5),
    contentPadding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFF006199)),
    ),
  );
}

Widget tombolPassword({
  required bool tersembunyi,
  required VoidCallback onTap,
}) {
  return IconButton(
    onPressed: onTap,
    icon: Icon(
      tersembunyi ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      color: Colors.grey,
      size: 20,
    ),
  );
}

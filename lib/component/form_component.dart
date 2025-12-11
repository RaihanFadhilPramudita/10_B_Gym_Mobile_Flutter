import 'package:flutter/material.dart';

Padding inputForm(FormFieldValidator<String?> validasi, {
  required TextEditingController controller,
  required String hintTxt,
  required String helperTxt,
  required IconData iconData,
  bool password = false,
  TextInputType inputType = TextInputType.text,
}) {
  return Padding(
    padding: const EdgeInsets.only(left: 20, top: 10),
    child: SizedBox(
      width: 350,
      child: TextFormField(
        validator: validasi,
        controller: controller,
        obscureText: password,
        keyboardType: inputType,  // Jenis input dapat diatur
        decoration: InputDecoration(
          hintText: hintTxt,
          border: const OutlineInputBorder(),
          helperText: helperTxt,
          prefixIcon: Icon(iconData),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    ),
  );
}

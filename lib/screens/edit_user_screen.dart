import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../db/database_helper.dart';
import '../models/user.dart';

class EditUserScreen extends StatefulWidget {
  final User? user;
  const EditUserScreen({super.key, this.user});

  @override
  State<EditUserScreen> createState() => _EditUserScreenState();
}

class _EditUserScreenState extends State<EditUserScreen> {
  final _formKey = GlobalKey<FormState>();

  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final dob = TextEditingController();

  String? gender;
  String? state;
  String? city;
  File? imageFile;
  bool agree = false;

  Map<String, bool> passwordRules = {
    "Min 8 chars": false,
    "1 Uppercase": false,
    "1 Number": false,
    "1 Special Char": false,
  };

  final Map<String, List<String>> stateCity = {
    'Tamil Nadu': ['Chennai', 'Madurai', 'Coimbatore'],
    'Kerala': ['Kochi', 'Trivandrum', 'Calicut'],
    'Karnataka': ['Bangalore', 'Mysore', 'Hubli'],
  };

  @override
  void initState() {
    super.initState();
    if (widget.user != null) {
      firstName.text = widget.user!.firstName;
      lastName.text = widget.user!.lastName;
      phone.text = widget.user!.phone;
      password.text = widget.user!.password;
      dob.text = widget.user!.dob;
      gender = widget.user!.gender;
      state = widget.user!.state;
      city = widget.user!.city;
      if (widget.user!.profilePic != null) imageFile = File(widget.user!.profilePic!);
      agree = true;

      _updatePasswordRules(widget.user!.password);
    }
  }

  void _updatePasswordRules(String v) {
    passwordRules["Min 8 chars"] = v.length >= 8;
    passwordRules["1 Uppercase"] = RegExp(r'[A-Z]').hasMatch(v);
    passwordRules["1 Number"] = RegExp(r'\d').hasMatch(v);
    passwordRules["1 Special Char"] = RegExp(r'[@$!%*?&]').hasMatch(v);
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => imageFile = File(picked.path));
  }

  void removeImage() {
    setState(() => imageFile = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.user == null ? "Add User" : "Edit User")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                GestureDetector(
                  onTap: pickImage,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: imageFile != null ? FileImage(imageFile!) : null,
                    child: imageFile == null ? const Icon(Icons.camera_alt, size: 30) : null,
                  ),
                ),
                if (imageFile != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: removeImage,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: firstName,
              decoration: const InputDecoration(labelText: "First Name"),
              validator: (v) => v == null || v.trim().length < 3 ? "Min 3 chars" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(controller: lastName, decoration: const InputDecoration(labelText: "Last Name")),
            const SizedBox(height: 10),
            TextFormField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Phone Number"),
              validator: (v) => v == null || v.trim().length != 10 ? "10 digits required" : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
              onChanged: (v) {
                setState(() => _updatePasswordRules(v));
              },
              validator: (v) => passwordRules.containsValue(false)
                  ? "Password does not meet all criteria"
                  : null,
            ),
            const SizedBox(height: 4),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: passwordRules.entries.map((e) {
                return Row(
                  children: [
                    Icon(
                      e.value ? Icons.check_circle : Icons.cancel,
                      color: e.value ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(e.key),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: dob,
              readOnly: true,
              decoration: const InputDecoration(labelText: "DOB"),
              onTap: () async {
                final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now(),
                    initialDate: DateTime.now());
                if (d != null) dob.text = "${d.day}/${d.month}/${d.year}";
              },
              validator: (v) => v == null || v.isEmpty ? "Select DOB" : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: gender,
              hint: const Text("Select Gender"),
              items: ['Male', 'Female', 'Other']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => gender = v),
              validator: (v) => v == null ? "Select gender" : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: state,
              hint: const Text("Select State"),
              items: stateCity.keys
                  .map<DropdownMenuItem<String>>(
                      (e) => DropdownMenuItem<String>(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  state = v;
                  city = null;
                });
              },
              validator: (v) => v == null ? "Select state" : null,
            ),

            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: city,
              hint: const Text("Select City"),
              items: (state != null ? stateCity[state]! : <String>[])
                  .map<DropdownMenuItem<String>>((e) => DropdownMenuItem<String>(
                value: e,
                child: Text(e),
              ))
                  .toList(),
              onChanged: (v) => setState(() => city = v),
              validator: (v) => v == null ? "Select city" : null,
            ),

            const SizedBox(height: 10),
            CheckboxListTile(
              title: const Text("Agree & Accept"),
              value: agree,
              onChanged: (v) => setState(() => agree = v ?? false),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("SAVE"),
              onPressed: () async {
                if (!_formKey.currentState!.validate() || gender == null || state == null || city == null || !agree) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Complete all fields!")));
                  return;
                }

                final user = User(
                  id: widget.user?.id,
                  firstName: firstName.text.trim(),
                  lastName: lastName.text.trim(),
                  phone: phone.text.trim(),
                  password: password.text.trim(),
                  gender: gender!,
                  state: state!,
                  city: city!,
                  dob: dob.text,
                  profilePic: imageFile?.path,
                );

                try {
                  if (widget.user == null) {
                    await DatabaseHelper.instance.insertUser(user);
                  } else {
                    await DatabaseHelper.instance.updateUser(user);
                  }
                  Navigator.pop(context, true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Save failed: $e")));
                }
              },
            ),
          ]),
        ),
      ),
    );
  }
}

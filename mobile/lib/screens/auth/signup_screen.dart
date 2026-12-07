import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../common/map_picker_screen.dart';
import '../owner/owner_main_screen.dart';
import '../user/user_main_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  String _role = 'user';

  // Common
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  // User-only
  final _nameCtrl = TextEditingController();
  DateTime? _dob;
  String _gender = 'Male';
  String _occupation = 'Studying';
  final _collegeCtrl = TextEditingController();
  final _courseCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _expYearsCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();

  // Owner-only
  final _pgNameCtrl = TextEditingController();
  final _rentMinCtrl = TextEditingController(text: '7000');
  final _rentMaxCtrl = TextEditingController(text: '10000');
  String _pgGenderType = 'Boys';
  String _roomType = 'Non-AC';
  String _food = 'With';
  final Set<int> _sharing = {1, 2};
  final Set<String> _features = {'WiFi', 'RO Water'};
  double _lat = AppConfig.defaultLat;
  double _lng = AppConfig.defaultLng;
  final List<XFile> _photos = [];

  static const List<String> _featureOptions = [
    'WiFi',
    'Washing Machine',
    'Parking',
    'CCTV',
    'RO Water',
    'Power Backup',
    'Gym',
    'Housekeeping',
    'Hot Water',
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    _collegeCtrl.dispose();
    _courseCtrl.dispose();
    _yearCtrl.dispose();
    _expYearsCtrl.dispose();
    _companyCtrl.dispose();
    _pgNameCtrl.dispose();
    _rentMinCtrl.dispose();
    _rentMaxCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 12),
    );
    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  Future<void> _pickLocationOnMap() async {
    final res = await Navigator.push<MapPickerResult>(
      context,
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(initialLat: _lat, initialLng: _lng),
      ),
    );
    if (res != null) {
      setState(() {
        _lat = res.lat;
        _lng = res.lng;
        if (_addressCtrl.text.trim().isEmpty || res.address.isNotEmpty) {
          _addressCtrl.text = res.address;
        }
      });
    }
  }

  Future<void> _pickPhotos() async {
    final picker = ImagePicker();
    final files = await picker.pickMultiImage(imageQuality: 80);
    if (files.isNotEmpty) {
      setState(() {
        _photos.addAll(files);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    bool ok = false;

    if (_role == 'user') {
      if (_dob == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your Date of Birth')),
        );
        return;
      }

      ok = await auth.signupUser({
        'name': _nameCtrl.text.trim(),
        'dob': _dob!.toIso8601String(),
        'email': _emailCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'gender': _gender,
        'password': _passwordCtrl.text,
        'occupation': _occupation,
        if (_occupation == 'Studying')
          'education': {
            'college': _collegeCtrl.text.trim(),
            'course': _courseCtrl.text.trim(),
            'year': _yearCtrl.text.trim(),
          },
        if (_occupation == 'Employee')
          'employment': {
            'experienceYears': int.tryParse(_expYearsCtrl.text.trim()) ?? 0,
            'company': _companyCtrl.text.trim(),
          },
      });
    } else {
      if (_sharing.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one sharing option')),
        );
        return;
      }
      ok = await auth.signupOwnerWithPg(
        fields: {
          'pgName': _pgNameCtrl.text.trim(),
          'contact': _phoneCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'password': _passwordCtrl.text,
          'address': _addressCtrl.text.trim(),
          'lat': _lat.toString(),
          'lng': _lng.toString(),
          'rentMin': _rentMinCtrl.text.trim(),
          'rentMax': _rentMaxCtrl.text.trim(),
          'genderType': _pgGenderType,
          'sharing': jsonEncode(_sharing.toList()..sort()),
          'roomType': _roomType,
          'food': _food,
          'features': jsonEncode(_features.toList()),
        },
        photos: _photos,
      );
    }

    if (!mounted) return;
    if (ok) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
              auth.isOwner ? const OwnerMainScreen() : const UserMainScreen(),
        ),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Sign up failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: 'user',
                    label: Text('User'),
                    icon: Icon(Icons.person_outline),
                  ),
                  ButtonSegment(
                    value: 'owner',
                    label: Text('PG Owner'),
                    icon: Icon(Icons.business_outlined),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (v) => setState(() => _role = v.first),
              ),
              const SizedBox(height: 18),
              if (_role == 'user') ...[
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Name is required' : null,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pickDob,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth',
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      _dob == null
                          ? 'Select Date of Birth'
                          : DateFormat('dd MMM yyyy').format(_dob!),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: const InputDecoration(labelText: 'Gender'),
                  items: const ['Male', 'Female', 'Other']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                ),
                const SizedBox(height: 12),
              ] else ...[
                TextFormField(
                  controller: _pgNameCtrl,
                  decoration: const InputDecoration(labelText: 'PG Name'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'PG Name is required'
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v == null || !v.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: _role == 'user'
                      ? 'Phone (10 digits)'
                      : 'PG Contact Phone (10 digits)',
                  counterText: '',
                ),
                validator: (v) => v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim())
                    ? 'Phone must be exactly 10 digits'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: _role == 'user' ? 'Address' : 'PG Address',
                  suffixIcon: _role == 'owner'
                      ? IconButton(
                          icon: const Icon(Icons.map_outlined),
                          onPressed: _pickLocationOnMap,
                          tooltip: 'Pick on Map',
                        )
                      : null,
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Address is required'
                    : null,
              ),
              if (_role == 'owner') ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pin: ${_lat.toStringAsFixed(4)}, ${_lng.toStringAsFixed(4)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _pickLocationOnMap,
                      icon: const Icon(Icons.pin_drop_outlined, size: 18),
                      label: const Text('Pick on Map'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password (min 6)'),
                validator: (v) =>
                    v == null || v.length < 6 ? 'Min 6 characters' : null,
              ),
              const SizedBox(height: 14),
              if (_role == 'user') ...[
                DropdownButtonFormField<String>(
                  value: _occupation,
                  decoration: const InputDecoration(labelText: 'Occupation'),
                  items: const ['Studying', 'Employee']
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _occupation = v ?? 'Studying'),
                ),
                const SizedBox(height: 12),
                if (_occupation == 'Studying') ...[
                  TextFormField(
                    controller: _collegeCtrl,
                    decoration: const InputDecoration(
                        labelText: 'College / School Name'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Required for students'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _courseCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Course / Degree'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _yearCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Year of Study'),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _companyCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Company Name'),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Required for employees'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _expYearsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Years of Experience'),
                  ),
                ],
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _rentMinCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Min Rent (Rs.)'),
                        validator: (v) =>
                            int.tryParse(v ?? '') == null ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _rentMaxCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Max Rent (Rs.)'),
                        validator: (v) =>
                            int.tryParse(v ?? '') == null ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _pgGenderType,
                        decoration:
                            const InputDecoration(labelText: 'Gender Type'),
                        items: const ['Boys', 'Girls', 'Unisex']
                            .map((g) =>
                                DropdownMenuItem(value: g, child: Text(g)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _pgGenderType = v ?? 'Boys'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _roomType,
                        decoration:
                            const InputDecoration(labelText: 'Room Type'),
                        items: const ['AC', 'Non-AC', 'Both']
                            .map((r) =>
                                DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _roomType = v ?? 'Non-AC'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _food,
                  decoration: const InputDecoration(labelText: 'Food'),
                  items: const ['With', 'Without']
                      .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                      .toList(),
                  onChanged: (v) => setState(() => _food = v ?? 'With'),
                ),
                const SizedBox(height: 14),
                Text('Sharing Options',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [1, 2, 3, 4].map((s) {
                    final selected = _sharing.contains(s);
                    return FilterChip(
                      label: Text('$s Sharing'),
                      selected: selected,
                      onSelected: (val) => setState(() {
                        if (val) {
                          _sharing.add(s);
                        } else {
                          _sharing.remove(s);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text('Features', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _featureOptions.map((f) {
                    final selected = _features.contains(f);
                    return FilterChip(
                      label: Text(f),
                      selected: selected,
                      onSelected: (val) => setState(() {
                        if (val) {
                          _features.add(f);
                        } else {
                          _features.remove(f);
                        }
                      }),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _pickPhotos,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text('Upload PG Photos (${_photos.length} selected)'),
                ),
                if (_photos.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: kIsWeb
                                ? Image.network(
                                    _photos[i].path,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  )
                                : Image.file(
                                    File(_photos[i].path),
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          Positioned(
                            top: 2,
                            right: 2,
                            child: GestureDetector(
                              onTap: () => setState(() => _photos.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 11,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 22),
              FilledButton(
                onPressed: auth.isLoading ? null : _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: auth.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

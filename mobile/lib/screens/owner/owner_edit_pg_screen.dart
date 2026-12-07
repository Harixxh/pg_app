import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_config.dart';
import '../../models/pg_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/pg_provider.dart';
import '../common/map_picker_screen.dart';

class OwnerEditPgScreen extends StatefulWidget {
  final PgModel? pg;
  const OwnerEditPgScreen({super.key, this.pg});

  @override
  State<OwnerEditPgScreen> createState() => _OwnerEditPgScreenState();
}

class _OwnerEditPgScreenState extends State<OwnerEditPgScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _rentMinCtrl;
  late final TextEditingController _rentMaxCtrl;
  late String _genderType;
  late String _roomType;
  late String _food;
  late Set<int> _sharing;
  late Set<String> _features;
  late double _lat;
  late double _lng;
  final List<XFile> _newPhotos = [];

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
  void initState() {
    super.initState();
    final pg = widget.pg;
    _nameCtrl = TextEditingController(text: pg?.name ?? '');
    _contactCtrl = TextEditingController(text: pg?.contact ?? '');
    _addressCtrl = TextEditingController(text: pg?.address ?? '');
    _rentMinCtrl =
        TextEditingController(text: pg != null ? '${pg.rentMin}' : '7000');
    _rentMaxCtrl =
        TextEditingController(text: pg != null ? '${pg.rentMax}' : '10000');
    _genderType = pg?.genderType ?? 'Boys';
    _roomType = pg?.roomType ?? 'Non-AC';
    _food = pg?.food ?? 'With';
    _sharing = (pg?.sharing ?? [1, 2]).toSet();
    _features = (pg?.features ?? ['WiFi', 'RO Water']).toSet();
    _lat = pg?.lat ?? AppConfig.defaultLat;
    _lng = pg?.lng ?? AppConfig.defaultLng;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _addressCtrl.dispose();
    _rentMinCtrl.dispose();
    _rentMaxCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMapLocation() async {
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
        if (res.address.isNotEmpty) {
          _addressCtrl.text = res.address;
        }
      });
    }
  }

  Future<void> _pickPhotos() async {
    final files = await ImagePicker().pickMultiImage(imageQuality: 80);
    if (files.isNotEmpty) {
      setState(() => _newPhotos.addAll(files));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_sharing.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one sharing option')),
      );
      return;
    }

    final pgProvider = context.read<PgProvider>();
    final ok = await pgProvider.saveOwnerPg(
      pgId: widget.pg?.id,
      fields: {
        'name': _nameCtrl.text.trim(),
        'contact': _contactCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'lat': _lat.toString(),
        'lng': _lng.toString(),
        'rentMin': _rentMinCtrl.text.trim(),
        'rentMax': _rentMaxCtrl.text.trim(),
        'genderType': _genderType,
        'roomType': _roomType,
        'food': _food,
        'sharing': jsonEncode(_sharing.toList()..sort()),
        'features': jsonEncode(_features.toList()),
      },
      photos: _newPhotos,
    );

    if (!mounted) return;
    if (ok) {
      await context.read<AuthProvider>().refreshMe();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PG details saved!')),
        );
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pgProvider.ownerError ?? 'Failed to save PG')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<PgProvider>().isLoadingOwner;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pg == null ? 'Create PG' : 'Edit PG'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'PG Name'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactCtrl,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: 'Contact Phone (10 digits)',
                  counterText: '',
                ),
                validator: (v) =>
                    v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim())
                        ? '10 digits required'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Address',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map_outlined),
                    onPressed: _pickMapLocation,
                  ),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _rentMinCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Min Rent'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _rentMaxCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Max Rent'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _genderType,
                      decoration: const InputDecoration(labelText: 'Gender'),
                      items: const ['Boys', 'Girls', 'Unisex']
                          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _genderType = v ?? 'Boys'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _roomType,
                      decoration: const InputDecoration(labelText: 'Room Type'),
                      items: const ['AC', 'Non-AC', 'Both']
                          .map((r) => DropdownMenuItem(value: r, child: Text(r)))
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
              const Text('Sharing Options'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [1, 2, 3, 4].map((s) {
                  return FilterChip(
                    label: Text('$s Sharing'),
                    selected: _sharing.contains(s),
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
              const Text('Features'),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _featureOptions.map((f) {
                  return FilterChip(
                    label: Text(f),
                    selected: _features.contains(f),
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
                label: Text('Add Photos (${_newPhotos.length} new selected)'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: loading ? null : _save,
                child: loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save PG'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

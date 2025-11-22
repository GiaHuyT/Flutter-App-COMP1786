import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/hike.dart';
import '../services/vn_locations.dart';

class HikeFormScreen extends StatefulWidget {
  final Hike? initial;
  const HikeFormScreen({super.key, this.initial});

  @override
  State<HikeFormScreen> createState() => _HikeFormScreenState();
}

class _HikeFormScreenState extends State<HikeFormScreen> {
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  Province? selectedProvince;
  District? selectedDistrict;
  Ward? selectedWard;
  final locationDetailCtrl = TextEditingController();
  List<Province> provinces = [];
  List<District> districts = [];
  List<Ward> wards = [];
  bool loadingProvinces = false;
  bool loadingDistricts = false;
  bool loadingWards = false;
  String? loadError;
  DateTime? date;
  bool parkingAvailable = true;
  final lengthCtrl = TextEditingController();
  String difficulty = '';
  final descriptionCtrl = TextEditingController();
  final elevationCtrl = TextEditingController();
  final trailTypeCtrl = TextEditingController();

  bool reviewMode = false;

  @override
  void initState() {
    super.initState();
    _loadProvinces();
    final i = widget.initial;
    if (i != null) {
      nameCtrl.text = i.name;
      locationDetailCtrl.text = i.location;
      date = i.date;
      parkingAvailable = i.parkingAvailable;
      lengthCtrl.text = i.lengthKm.toString();
      difficulty = i.difficulty;
      descriptionCtrl.text = i.description ?? '';
      elevationCtrl.text = i.elevationGain?.toString() ?? '';
      trailTypeCtrl.text = i.trailType ?? '';
    }
  }

  Future<void> _loadProvinces() async {
    setState(() {
      loadingProvinces = true;
      loadError = null;
    });
    try {
      final list = await VnLocationsService.fetchProvinces();
      if (!mounted) return;
      setState(() {
        provinces = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = 'Không tải được danh sách tỉnh/TP';
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi tải tỉnh/TP. Kiểm tra mạng và thử lại')));
    } finally {
      if (mounted) setState(() => loadingProvinces = false);
    }
  }

  Future<void> _loadDistricts(int provinceCode) async {
    setState(() {
      loadingDistricts = true;
      loadError = null;
    });
    try {
      final list = await VnLocationsService.fetchDistricts(provinceCode);
      if (!mounted) return;
      setState(() {
        districts = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = 'Không tải được danh sách quận/huyện';
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi tải quận/huyện. Kiểm tra mạng và thử lại')));
    } finally {
      if (mounted) setState(() => loadingDistricts = false);
    }
  }

  Future<void> _loadWards(int districtCode) async {
    setState(() {
      loadingWards = true;
      loadError = null;
    });
    try {
      final list = await VnLocationsService.fetchWards(districtCode);
      if (!mounted) return;
      setState(() {
        wards = list;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadError = 'Không tải được danh sách phường/xã';
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi tải phường/xã. Kiểm tra mạng và thử lại')));
    } finally {
      if (mounted) setState(() => loadingWards = false);
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    locationDetailCtrl.dispose();
    lengthCtrl.dispose();
    descriptionCtrl.dispose();
    elevationCtrl.dispose();
    trailTypeCtrl.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() {
        date = picked;
      });
    }
  }

  Hike buildHike() {
    return Hike(
      id: widget.initial?.id,
      name: nameCtrl.text.trim(),
      location: _buildLocationString(),
      date: date!,
      parkingAvailable: parkingAvailable,
      lengthKm: double.parse(lengthCtrl.text.trim()),
      difficulty: difficulty,
      description: descriptionCtrl.text.trim().isEmpty ? null : descriptionCtrl.text.trim(),
      elevationGain: elevationCtrl.text.trim().isEmpty ? null : int.tryParse(elevationCtrl.text.trim()),
      trailType: trailTypeCtrl.text.trim().isEmpty ? null : trailTypeCtrl.text.trim(),
      depth: _selectedTrailType() == 'Biển' && elevationCtrl.text.trim().isNotEmpty ? int.tryParse(elevationCtrl.text.trim()) : null,
    );
  }

  String? _selectedTrailType() {
    final v = trailTypeCtrl.text.trim();
    return v.isEmpty ? null : v;
  }

  String _buildLocationString() {
    final parts = [
      if (selectedProvince != null) selectedProvince!.name,
      if (selectedDistrict != null) selectedDistrict!.name,
      if (selectedWard != null) selectedWard!.name,
      locationDetailCtrl.text.trim(),
    ];
    return parts.where((e) => e.isNotEmpty).join(', ');
  }

  Future<void> save() async {
    final hike = buildHike();
    if (hike.id == null) {
      await AppDatabase.instance.insertHike(hike);
    } else {
      await AppDatabase.instance.updateHike(hike);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Thêm chuyến đi' : 'Sửa chuyến đi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: reviewMode ? buildReview() : buildForm(),
      ),
    );
  }

  Widget buildForm() {
    return Form(
      key: formKey,
      child: ListView(
        children: [
          TextFormField(
            controller: nameCtrl,
            decoration: const InputDecoration(labelText: 'Tên chuyến đi'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Province>(
            initialValue: selectedProvince,
            items: provinces.map((p) => DropdownMenuItem(value: p, child: Text(p.name))).toList(),
            onChanged: (p) async {
              setState(() {
                selectedProvince = p;
                selectedDistrict = null;
                selectedWard = null;
                districts = [];
                wards = [];
              });
              if (p != null) {
                await _loadDistricts(p.code);
              }
            },
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Tỉnh/Thành phố',
              suffixIcon: loadingProvinces
                  ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)))
                  : IconButton(onPressed: _loadProvinces, icon: const Icon(Icons.refresh)),
            ),
            hint: Text(loadingProvinces ? 'Đang tải…' : 'Chọn tỉnh/Thành phố'),
            validator: (v) => v == null ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<District>(
            initialValue: selectedDistrict,
            items: districts.map((d) => DropdownMenuItem(value: d, child: Text(d.name))).toList(),
            onChanged: selectedProvince == null
                ? null
                : (d) async {
                    setState(() {
                      selectedDistrict = d;
                      selectedWard = null;
                      wards = [];
                    });
                    if (d != null) {
                      await _loadWards(d.code);
                    }
                  },
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Quận/Huyện',
              suffixIcon: loadingDistricts
                  ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)))
                  : null,
            ),
            hint: Text(selectedProvince == null ? 'Chọn tỉnh/TP trước' : (loadingDistricts ? 'Đang tải…' : 'Chọn quận/huyện')),
            validator: (v) => v == null ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Ward>(
            initialValue: selectedWard,
            items: wards.map((w) => DropdownMenuItem(value: w, child: Text(w.name))).toList(),
            onChanged: selectedDistrict == null ? null : (w) => setState(() => selectedWard = w),
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Phường/Xã',
              suffixIcon: loadingWards
                  ? const SizedBox(width: 20, height: 20, child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator(strokeWidth: 2)))
                  : null,
            ),
            hint: Text(selectedDistrict == null ? 'Chọn quận/huyện trước' : (loadingWards ? 'Đang tải…' : 'Chọn phường/xã')),
            validator: (v) => v == null ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: locationDetailCtrl,
            decoration: const InputDecoration(labelText: 'Địa điểm chi tiết'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: pickDate,
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Ngày'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(date == null ? 'Chưa chọn' : '${date!.day}/${date!.month}/${date!.year}'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Có chỗ đỗ xe'),
            value: parkingAvailable,
            onChanged: (v) => setState(() => parkingAvailable = v),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: lengthCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Độ dài (km)'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Bắt buộc';
              final d = double.tryParse(v.trim());
              if (d == null) return 'Không hợp lệ';
              return null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: difficulty.isEmpty ? null : difficulty,
            hint: const Text('Chọn mức độ khó'),
            items: const [
              DropdownMenuItem(value: 'Dễ', child: Text('Dễ')),
              DropdownMenuItem(value: 'Trung bình dễ', child: Text('Trung bình dễ')),
              DropdownMenuItem(value: 'Trung bình', child: Text('Trung bình')),
              DropdownMenuItem(value: 'Trung bình Khó', child: Text('Trung bình Khó')),
              DropdownMenuItem(value: 'Khó', child: Text('Khó')),
            ],
            onChanged: (v) => setState(() => difficulty = v ?? ''),
            decoration: const InputDecoration(labelText: 'Mức độ khó'),
            validator: (v) => (v == null || (v.isEmpty)) ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: descriptionCtrl,
            decoration: const InputDecoration(labelText: 'Mô tả (tuỳ chọn)'),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedTrailType(),
            items: const [
              DropdownMenuItem(value: 'Đường phẳng', child: Text('Đường phẳng')),
              DropdownMenuItem(value: 'Núi', child: Text('Núi')),
              DropdownMenuItem(value: 'Biển', child: Text('Biển')),
            ],
            onChanged: (v) => setState(() {
              trailTypeCtrl.text = v ?? '';
              elevationCtrl.clear();
            }),
            decoration: const InputDecoration(labelText: 'Loại đường mòn'),
            validator: (v) => v == null || (v.isEmpty) ? 'Bắt buộc' : null,
          ),
          const SizedBox(height: 12),
          if (_selectedTrailType() == 'Núi')
            TextFormField(
              controller: elevationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Độ cao (m)'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
            ),
          if (_selectedTrailType() == 'Biển')
            TextFormField(
              controller: elevationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Độ sâu (m)'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final valid = formKey.currentState?.validate() ?? false;
              if (!valid || date == null) {
                final msg = date == null ? 'Vui lòng chọn ngày' : 'Kiểm tra các trường bắt buộc';
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                return;
              }
              setState(() {
                reviewMode = true;
              });
            },
            child: const Text('Tiếp tục'),
          ),
        ],
      ),
    );
  }

  Widget buildReview() {
    final h = buildHike();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Xác nhận thông tin', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Expanded(
          child: ListView(
            children: [
              ListTile(title: const Text('Tên'), subtitle: Text(h.name)),
              ListTile(title: const Text('Địa điểm'), subtitle: Text(h.location)),
              ListTile(title: const Text('Ngày'), subtitle: Text('${h.date.day}/${h.date.month}/${h.date.year}')),
              ListTile(title: const Text('Đỗ xe'), subtitle: Text(h.parkingAvailable ? 'Có' : 'Không')),
              ListTile(title: const Text('Độ dài'), subtitle: Text('${h.lengthKm} km')),
              ListTile(title: const Text('Độ khó'), subtitle: Text(h.difficulty)),
              if (h.description != null) ListTile(title: const Text('Mô tả'), subtitle: Text(h.description!)),
              if (h.elevationGain != null) ListTile(title: const Text('Độ cao tăng'), subtitle: Text('${h.elevationGain} m')),
              if (h.trailType != null) ListTile(title: const Text('Loại đường mòn'), subtitle: Text(h.trailType!)),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => reviewMode = false),
                child: const Text('Chỉnh sửa'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(onPressed: save, child: const Text('Lưu')),
            ),
          ],
        ),
      ],
    );
  }
}
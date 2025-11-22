import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/hike.dart';
import 'observation_list_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final nameCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final minLenCtrl = TextEditingController();
  final maxLenCtrl = TextEditingController();
  DateTime? fromDate;
  DateTime? toDate;
  List<Hike> results = [];
  bool loading = false;

  @override
  void dispose() {
    nameCtrl.dispose();
    locationCtrl.dispose();
    minLenCtrl.dispose();
    maxLenCtrl.dispose();
    super.dispose();
  }

  Future<void> pickFrom() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: fromDate ?? now, firstDate: DateTime(now.year - 5), lastDate: DateTime(now.year + 5));
    if (picked != null) setState(() => fromDate = picked);
  }

  Future<void> pickTo() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: toDate ?? now, firstDate: DateTime(now.year - 5), lastDate: DateTime(now.year + 5));
    if (picked != null) setState(() => toDate = picked);
  }

  Future<void> search() async {
    setState(() => loading = true);
    final minLen = minLenCtrl.text.trim().isEmpty ? null : double.tryParse(minLenCtrl.text.trim());
    final maxLen = maxLenCtrl.text.trim().isEmpty ? null : double.tryParse(maxLenCtrl.text.trim());
    final items = await AppDatabase.instance.searchHikes(
      name: nameCtrl.text.trim().isEmpty ? null : nameCtrl.text.trim(),
      location: locationCtrl.text.trim().isEmpty ? null : locationCtrl.text.trim(),
      minLengthKm: minLen,
      maxLengthKm: maxLen,
      fromDate: fromDate,
      toDate: toDate,
    );
    setState(() {
      results = items;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tên')),
            const SizedBox(height: 12),
            TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Địa điểm')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextField(controller: minLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Độ dài tối thiểu'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: maxLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Độ dài tối đa'))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: pickFrom,
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Từ ngày'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(fromDate == null ? '—' : '${fromDate!.day}/${fromDate!.month}/${fromDate!.year}'),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: pickTo,
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Đến ngày'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(toDate == null ? '—' : '${toDate!.day}/${toDate!.month}/${toDate!.year}'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: ElevatedButton(onPressed: search, child: const Text('Tìm'))),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : results.isEmpty
                      ? const Center(child: Text('Không có kết quả'))
                      : ListView.builder(
                          itemCount: results.length,
                          itemBuilder: (context, i) {
                            final h = results[i];
                            return ListTile(
                              title: Text(h.name),
                              subtitle: Text('${h.location} • ${h.lengthKm} km • ${h.difficulty}'),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ObservationListScreen(hike: h))),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
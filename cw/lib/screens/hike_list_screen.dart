import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/hike.dart';
import 'hike_form_screen.dart';
import 'observation_list_screen.dart';

class HikeListScreen extends StatefulWidget {
  const HikeListScreen({super.key});

  @override
  State<HikeListScreen> createState() => _HikeListScreenState();
}

class _HikeListScreenState extends State<HikeListScreen> {
  late Future<List<Hike>> future;

  @override
  void initState() {
    super.initState();
    future = AppDatabase.instance.getAllHikes();
  }

  Future<void> refresh() async {
    setState(() {
      future = AppDatabase.instance.getAllHikes();
    });
  }

  Future<void> addHike() async {
    final changed = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HikeFormScreen()));
    if (changed == true) await refresh();
  }

  Future<void> editHike(Hike h) async {
    final changed = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => HikeFormScreen(initial: h)));
    if (changed == true) await refresh();
  }

  Future<void> deleteHike(int id) async {
    await AppDatabase.instance.deleteHike(id);
    await refresh();
  }

  Future<void> resetDb() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá toàn bộ dữ liệu'),
        content: const Text('Bạn có chắc chắn?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Huỷ')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xoá')),
        ],
      ),
    );
    if (ok == true) {
      await AppDatabase.instance.reset();
      await refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách chuyến đi'),
        actions: [
          IconButton(onPressed: addHike, icon: const Icon(Icons.add)),
          IconButton(onPressed: resetDb, icon: const Icon(Icons.delete_forever)),
        ],
      ),
      body: FutureBuilder<List<Hike>>(
        future: future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final items = snap.data!;
          if (items.isEmpty) return const Center(child: Text('Chưa có chuyến đi'));
          return RefreshIndicator(
            onRefresh: refresh,
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, i) {
                final h = items[i];
                return Dismissible(
                  key: ValueKey(h.id),
                  background: Container(color: Colors.red),
                  onDismissed: (_) => deleteHike(h.id!),
                  child: ListTile(
                    title: Text(h.name),
                    subtitle: Text('${h.location} • ${h.lengthKm} km • ${h.difficulty}'),
                    trailing: IconButton(onPressed: () => editHike(h), icon: const Icon(Icons.edit)),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ObservationListScreen(hike: h))).then((_) => refresh()),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
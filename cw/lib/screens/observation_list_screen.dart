import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/hike.dart';
import '../models/observation.dart';
import 'observation_form_screen.dart';

class ObservationListScreen extends StatefulWidget {
  final Hike hike;
  const ObservationListScreen({super.key, required this.hike});

  @override
  State<ObservationListScreen> createState() => _ObservationListScreenState();
}

class _ObservationListScreenState extends State<ObservationListScreen> {
  late Future<List<Observation>> future;

  @override
  void initState() {
    super.initState();
    future = AppDatabase.instance.getObservationsForHike(widget.hike.id!);
  }

  Future<void> refresh() async {
    setState(() {
      future = AppDatabase.instance.getObservationsForHike(widget.hike.id!);
    });
  }

  Future<void> addObs() async {
    final changed = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ObservationFormScreen(hikeId: widget.hike.id!)));
    if (changed == true) await refresh();
  }

  Future<void> editObs(Observation o) async {
    final changed = await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ObservationFormScreen(hikeId: widget.hike.id!, initial: o)));
    if (changed == true) await refresh();
  }

  Future<void> deleteObs(int id) async {
    await AppDatabase.instance.deleteObservation(id);
    await refresh();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.hike;
    return Scaffold(
      appBar: AppBar(
        title: Text(h.name),
        actions: [IconButton(onPressed: addObs, icon: const Icon(Icons.add))],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: Text('${h.location} • ${h.lengthKm} km • ${h.difficulty}')),
                IconButton(onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.check_circle)),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Observation>>(
              future: future,
              builder: (context, snap) {
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final items = snap.data!;
                if (items.isEmpty) return const Center(child: Text('Chưa có quan sát'));
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final o = items[i];
                      return Dismissible(
                        key: ValueKey(o.id),
                        background: Container(color: Colors.red),
                        onDismissed: (_) => deleteObs(o.id!),
                        child: ListTile(
                          title: Text(o.observation),
                          subtitle: Text('${o.time.day}/${o.time.month}/${o.time.year} ${o.time.hour.toString().padLeft(2, '0')}:${o.time.minute.toString().padLeft(2, '0')}'),
                          trailing: IconButton(onPressed: () => editObs(o), icon: const Icon(Icons.edit)),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
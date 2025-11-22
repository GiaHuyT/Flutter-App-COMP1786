import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/observation.dart';

class ObservationFormScreen extends StatefulWidget {
  final int hikeId;
  final Observation? initial;
  const ObservationFormScreen({super.key, required this.hikeId, this.initial});

  @override
  State<ObservationFormScreen> createState() => _ObservationFormScreenState();
}

class _ObservationFormScreenState extends State<ObservationFormScreen> {
  final formKey = GlobalKey<FormState>();
  final observationCtrl = TextEditingController();
  DateTime time = DateTime.now();
  final commentsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) {
      observationCtrl.text = i.observation;
      time = i.time;
      commentsCtrl.text = i.comments ?? '';
    }
  }

  @override
  void dispose() {
    observationCtrl.dispose();
    commentsCtrl.dispose();
    super.dispose();
  }

  Future<void> pickDateTime() async {
    final datePicked = await showDatePicker(
      context: context,
      initialDate: time,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
    );
    if (datePicked == null) return;
    if (!mounted) return;
    final timePicked = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(time));
    if (timePicked == null) return;
    if (!mounted) return;
    setState(() {
      time = DateTime(datePicked.year, datePicked.month, datePicked.day, timePicked.hour, timePicked.minute);
    });
  }

  Future<void> save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final obs = Observation(
      id: widget.initial?.id,
      hikeId: widget.hikeId,
      observation: observationCtrl.text.trim(),
      time: time,
      comments: commentsCtrl.text.trim().isEmpty ? null : commentsCtrl.text.trim(),
    );
    if (obs.id == null) {
      await AppDatabase.instance.insertObservation(obs);
    } else {
      await AppDatabase.instance.updateObservation(obs);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'Thêm quan sát' : 'Sửa quan sát')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: observationCtrl,
                decoration: const InputDecoration(labelText: 'Quan sát'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Bắt buộc' : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Thời gian'),
                      child: Text('${time.day}/${time.month}/${time.year} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'),
                    ),
                  ),
                  TextButton(onPressed: pickDateTime, child: const Text('Chọn')),
                ],
              ),
              TextFormField(
                controller: commentsCtrl,
                decoration: const InputDecoration(labelText: 'Ghi chú (tuỳ chọn)'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: save, child: const Text('Lưu')),
            ],
          ),
        ),
      ),
    );
  }
}
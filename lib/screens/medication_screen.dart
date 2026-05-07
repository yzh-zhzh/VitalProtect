import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/health_provider.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  
  Future<String?> _pickTime(BuildContext context, {String? initialTime}) async {
    TimeOfDay initial = TimeOfDay.now();
    if (initialTime != null) {
      try {
        final parts = initialTime.split(":");
        // Simple parser, assuming "HH:mm" or similar
        initial = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1].split(' ')[0]));
      } catch (e) {
        // Fallback to now if parse fails
      }
    }
    
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) return picked.format(context);
    return null;
  }

  void _showMedicationDialog({int? index}) {
    final provider = Provider.of<HealthProvider>(context, listen: false);
    final isEditing = index != null;
    
    final nameController = TextEditingController();
    final doseController = TextEditingController();
    String? selectedTime;

    if (isEditing) {
      final med = provider.medications[index];
      nameController.text = med.name;
      doseController.text = med.dose;
      selectedTime = med.time;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? "Edit Medication" : "Add Medication"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: "Medication Name")),
            TextField(controller: doseController, decoration: const InputDecoration(labelText: "Dosage (e.g., 500mg)")),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                final t = await _pickTime(context, initialTime: selectedTime);
                if (t != null) selectedTime = t;
              }, 
              child: Text(selectedTime ?? "Pick Time")
            )
          ],
        ),
        actions: [
          if (isEditing)
            TextButton(
              onPressed: () {
                provider.removeMedication(index);
                Navigator.pop(ctx);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && doseController.text.isNotEmpty && selectedTime != null) {
                if (isEditing) {
                  provider.updateMedication(index, nameController.text, doseController.text, selectedTime!);
                } else {
                  provider.addMedication(nameController.text, doseController.text, selectedTime!);
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // CONSUMER ensures we rebuild when medications change
    return Consumer<HealthProvider>(
      builder: (context, health, child) {
        final meds = health.medications;
        
        return Scaffold(
          appBar: AppBar(title: const Text("Medications")),
          body: meds.isEmpty 
            ? const Center(child: Text("No medications added.")) 
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: meds.length,
                itemBuilder: (context, index) {
                  final med = meds[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      onTap: () => _showMedicationDialog(index: index),
                      leading: CircleAvatar(
                        backgroundColor: med.taken ? Colors.green[100] : Colors.blue[100],
                        child: Icon(Icons.medication, color: med.taken ? Colors.green : Colors.blue),
                      ),
                      title: Text(med.name, style: TextStyle(
                        decoration: med.taken ? TextDecoration.lineThrough : null,
                        fontWeight: FontWeight.bold,
                      )),
                      subtitle: Text("${med.dose} • ${med.time}"),
                      trailing: Checkbox(
                        value: med.taken,
                        activeColor: Colors.green,
                        onChanged: (val) {
                          health.toggleMedicationTaken(index, val ?? false);
                        },
                      ),
                    ),
                  );
                },
              ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showMedicationDialog(),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
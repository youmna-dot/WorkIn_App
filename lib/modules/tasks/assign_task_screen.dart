// modules/tasks/assign_task_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:workin/core/services/hive_service.dart';
import 'package:workin/data/models/user_model.dart';
import 'package:workin/providers/jobs_provider.dart';

class AssignTaskScreen extends StatefulWidget {
  const AssignTaskScreen({super.key});

  @override
  State<AssignTaskScreen> createState() => _AssignTaskScreenState();
}

class _AssignTaskScreenState extends State<AssignTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  UserModel? _selectedFreelancer;
  DateTime? _selectedDeadline;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitTask() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedFreelancer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a freelancer."), backgroundColor: Colors.orange),
        );
        return;
      }
      if (_selectedDeadline == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a deadline."), backgroundColor: Colors.orange),
        );
        return;
      }

      setState(() => _isLoading = true);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      try {
        await jobProvider.assignTask(
          title: _titleController.text,
          description: _descriptionController.text,
          assignedToUserId: _selectedFreelancer!.key,
          deadline: _selectedDeadline!,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Task assigned successfully!"), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("An error occurred: $e"), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final contracts = Provider.of<JobProvider>(context, listen: false).contracts;
    final Box<UserModel> usersBox = HiveService.instance.getUsersBox();

    // ✅ تعديل هنا: ناخد كل الـ acceptedApplicantIds بدل ID واحد
    final acceptedIds = contracts.expand((job) => job.acceptedApplicantIds).toSet();

    final List<UserModel> acceptedFreelancers = [];
    for (var id in acceptedIds) {
      final user = usersBox.get(id);
      if (user != null) {
        acceptedFreelancers.add(user);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Assign a New Task", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (acceptedFreelancers.isEmpty)
                const Center(child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Text("You have no contracted freelancers to assign tasks to."),
                ))
              else
                DropdownButtonFormField<UserModel>(
                  value: _selectedFreelancer,
                  hint: const Text("Select a Freelancer"),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: Icon(Icons.person_outline, color: Colors.blue[800]),
                  ),
                  items: acceptedFreelancers.map((freelancer) {
                    return DropdownMenuItem<UserModel>(
                      value: freelancer,
                      child: Text(freelancer.fullName ?? "N/A"),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFreelancer = value;
                    });
                  },
                  validator: (value) => value == null ? 'Please select a freelancer' : null,
                ),
              const SizedBox(height: 16),
              _buildTextField(controller: _titleController, label: "Task Title", icon: Icons.title),
              const SizedBox(height: 16),
              _buildTextField(controller: _descriptionController, label: "Task Description", icon: Icons.description, maxLines: 4),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Colors.grey[400]!),
                  borderRadius: BorderRadius.circular(12)
                ),
                child: ListTile(
                  leading: Icon(Icons.calendar_today, color: Colors.blue[800]),
                  title: Text(_selectedDeadline == null
                      ? "Select Deadline"
                      : "Deadline: ${DateFormat.yMMMd().format(_selectedDeadline!)}"),
                  trailing: const Icon(Icons.edit, color: Colors.grey),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (pickedDate != null) {
                      setState(() {
                        _selectedDeadline = pickedDate;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitTask,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Assign Task", style: GoogleFonts.poppins(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue[800]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) => value == null || value.isEmpty ? 'This field is required' : null,
    );
  }
}

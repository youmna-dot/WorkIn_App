// modules/jobs/post_job_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:workin/data/models/job_model.dart';
import 'package:workin/providers/auth_provider.dart';
import 'package:workin/providers/jobs_provider.dart';

class PostJobScreen extends StatefulWidget {
  const PostJobScreen({super.key});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _monthlyRateController = TextEditingController();
  final _hourlyRateController = TextEditingController();

  JobType? _selectedJobType;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _monthlyRateController.dispose();
    _hourlyRateController.dispose();
    super.dispose();
  }

  // دالة لتحديث حقل الراتب عند تغيير نوع الوظيفة
  void _onJobTypeChanged(JobType? value) {
    if (value == null) return;
    setState(() {
      _selectedJobType = value;
      final company = Provider.of<AuthProvider>(context, listen: false).currentUser;
      if (company == null) return;

      // ملء الحقل المناسب بالقيمة الافتراضية
      if (_selectedJobType == JobType.fullTime) {
        _monthlyRateController.text = company.monthlyRate?.toStringAsFixed(0) ?? '0';
      } else if (_selectedJobType == JobType.partTime) {
        _hourlyRateController.text = company.hourlyRate?.toStringAsFixed(0) ?? '0';
      }
    });
  }

  Future<void> _submitJob() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedJobType == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select a job type."), backgroundColor: Colors.orange),
        );
        return;
      }

      setState(() => _isLoading = true);
      final jobProvider = Provider.of<JobProvider>(context, listen: false);
      try {
        await jobProvider.postJob(
          title: _titleController.text,
          description: _descriptionController.text,
          jobType: _selectedJobType!,
          // تمرير القيمة من الحقل المناسب فقط
          monthlyRate: _selectedJobType == JobType.fullTime ? double.tryParse(_monthlyRateController.text) : null,
          hourlyRate: _selectedJobType == JobType.partTime ? double.tryParse(_hourlyRateController.text) : null,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Job posted successfully!"), backgroundColor: Colors.green),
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
    return Scaffold(
      appBar: AppBar(
        title: Text("Post a New Job", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[800],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(controller: _titleController, label: "Job Title", icon: Icons.title),
              const SizedBox(height: 16),
              _buildTextField(controller: _descriptionController, label: "Job Description", icon: Icons.description, maxLines: 4),
              const SizedBox(height: 24),
              
              Text("Job Type", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[800])),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildJobTypeChip(JobType.fullTime, "Full-time")),
                  const SizedBox(width: 12),
                  Expanded(child: _buildJobTypeChip(JobType.partTime, "Part-time")),
                ],
              ),
              const SizedBox(height: 24),

              // --- العرض الديناميكي لحقول الراتب ---

              // عرض حقل الراتب الشهري فقط إذا كان النوع Full-time
              if (_selectedJobType == JobType.fullTime)
                _buildTextField(
                  controller: _monthlyRateController,
                  label: "Monthly Rate (\$)",
                  icon: Icons.calendar_month_outlined,
                  keyboardType: TextInputType.number,
                ),

              // عرض حقل معدل الساعة فقط إذا كان النوع Part-time
              if (_selectedJobType == JobType.partTime)
                _buildTextField(
                  controller: _hourlyRateController,
                  label: "Hourly Rate (\$)",
                  icon: Icons.hourglass_bottom_outlined,
                  keyboardType: TextInputType.number,
                ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitJob,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text("Post Job", style: GoogleFonts.poppins(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobTypeChip(JobType type, String label) {
    final isSelected = _selectedJobType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          _onJobTypeChanged(type);
        }
      },
      selectedColor: Colors.blue[800],
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
      avatar: Icon(isSelected ? Icons.check_circle : null, color: Colors.white, size: 18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue[800]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field is required';
        }
        return null;
      },
    );
  }
}

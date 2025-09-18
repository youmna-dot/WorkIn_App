// modules/auth/register/register_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:workin/data/models/user_model.dart';
import 'package:workin/modules/home/home_screen.dart';
import 'package:workin/providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  UserType? _selectedUserType;
  String email = '',
      password = '',
      fullName = '',
      jobTitle = '',
      cvText = '',
      companyName = '';
  int yearsOfExperience = 0;
  double monthlyRate = 0.0;
  double hourlyRate = 0.0;

  String _currentLang = 'en'; 

  Future<void> _handleRegister(AuthProvider authProvider) async {
    if (!_formKey.currentState!.validate() || _selectedUserType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_currentLang == 'en'
              ? "Please fill all required fields and select a user type."
              : "يرجى ملء جميع الحقول المطلوبة واختيار نوع المستخدم."),
          backgroundColor: Colors.orangeAccent,
        ),
      );
      return;
    }

    final newUser = UserModel(
      uid: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email.trim(),
      password: password.trim(),
      userType: _selectedUserType!,
      fullName: fullName.isNotEmpty ? fullName : null,
      jobTitle: jobTitle.isNotEmpty ? jobTitle : null,
      yearsOfExperience: yearsOfExperience,
      cvText: cvText.isNotEmpty ? cvText : null,
      monthlyRate: monthlyRate,
      hourlyRate: hourlyRate,
      companyName: companyName.isNotEmpty ? companyName : null,
    );

    final success = await authProvider.register(newUser);

    if (mounted) {
      if (success) {
        final user = authProvider.currentUser;
        if (user != null) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen(user: user)),
            (route) => false,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ??
                (_currentLang == 'en'
                    ? "An unknown error occurred."
                    : "حدث خطأ غير معروف.")),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: () {
              setState(() {
                _currentLang = _currentLang == 'en' ? 'ar' : 'en';
              });
            },
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF06B6D4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: screenHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Text(
                      _currentLang == 'en' ? "Create Account" : "إنشاء حساب",
                      style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentLang == 'en'
                          ? "Join our community and find your opportunity"
                          : "انضم إلى مجتمعنا واكتشف فرصتك",
                      style: GoogleFonts.poppins(
                          fontSize: 16, color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildUserTypeSelection(),
                              const SizedBox(height: 20),
                              if (_selectedUserType != null) ...[
                                _buildTextField(
                                    _currentLang == 'en' ? "Email" : "البريد الإلكتروني",
                                    Icons.email_outlined,
                                    (v) => email = v),
                                _buildTextField(
                                    _currentLang == 'en' ? "Password" : "كلمة المرور",
                                    Icons.lock_outline,
                                    (v) => password = v,
                                    isPassword: true),
                                if (_selectedUserType == UserType.freelancer)
                                  ..._buildFreelancerFields(),
                                if (_selectedUserType == UserType.companyOwner)
                                  ..._buildCompanyFields(),
                                const SizedBox(height: 20),
                                Consumer<AuthProvider>(
                                  builder: (context, provider, child) {
                                    return _buildRegisterButton(provider);
                                  },
                                ),
                              ]
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterButton(AuthProvider authProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF06B6D4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 5,
        ),
        onPressed: authProvider.isLoading ? null : () => _handleRegister(authProvider),
        child: authProvider.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                _currentLang == 'en' ? "Register" : "تسجيل",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  Widget _buildUserTypeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _currentLang == 'en' ? "I am a..." : "أنا...",
          style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E3A8A)),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _buildTypeCard(
                  _currentLang == 'en' ? 'Freelancer' : 'مستقل',
                  Icons.person_search,
                  UserType.freelancer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTypeCard(
                  _currentLang == 'en' ? 'Company Owner' : 'صاحب شركة',
                  Icons.business_center,
                  UserType.companyOwner,
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildTypeCard(String title, IconData icon, UserType userType) {
    final isSelected = _selectedUserType == userType;
    return GestureDetector(
      onTap: () => setState(() => _selectedUserType = userType),
      child: Card(
        elevation: isSelected ? 4 : 1,
        color: isSelected ? const Color(0xFFE0F7FA) : Colors.grey[100],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? const Color(0xFF06B6D4) : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon,
                  color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey[600],
                  size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: isSelected ? const Color(0xFF1E3A8A) : Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFreelancerFields() {
    return [
      _buildTextField(_currentLang == 'en' ? "Full Name" : "الاسم الكامل", Icons.person_outline, (v) => fullName = v),
      _buildTextField(_currentLang == 'en' ? "Job Title" : "المسمى الوظيفي", Icons.work_outline, (v) => jobTitle = v),
      _buildTextField(_currentLang == 'en' ? "Years of Experience" : "سنوات الخبرة", Icons.history_toggle_off, (v) => yearsOfExperience = int.tryParse(v) ?? 0, keyboardType: TextInputType.number),
      _buildTextField(_currentLang == 'en' ? "CV (Multiline Text)" : "السيرة الذاتية", Icons.description_outlined, (v) => cvText = v, maxLines: 3),
      _buildTextField(_currentLang == 'en' ? "Monthly Rate (\$)" : "الراتب الشهري (\$)", Icons.monetization_on_outlined, (v) => monthlyRate = double.tryParse(v) ?? 0.0, keyboardType: TextInputType.number),
      _buildTextField(_currentLang == 'en' ? "Hourly Rate (\$)" : "الراتب بالساعة (\$)", Icons.hourglass_bottom_outlined, (v) => hourlyRate = double.tryParse(v) ?? 0.0, keyboardType: TextInputType.number),
    ];
  }

  List<Widget> _buildCompanyFields() {
    return [
      _buildTextField(_currentLang == 'en' ? "Company Name" : "اسم الشركة", Icons.business_outlined, (v) => companyName = v),
      _buildTextField(_currentLang == 'en' ? "Monthly Rate (\$)" : "الراتب الشهري (\$)", Icons.calendar_today_outlined, (v) => monthlyRate = double.tryParse(v) ?? 0.0, keyboardType: TextInputType.number, isRequired: false, hintText: "0"),
      _buildTextField(_currentLang == 'en' ? "Hourly Rate (\$)" : "الراتب بالساعة (\$)", Icons.hourglass_bottom_outlined, (v) => hourlyRate = double.tryParse(v) ?? 0.0, keyboardType: TextInputType.number, isRequired: false, hintText: "0"),
    ];
  }

  Widget _buildTextField(String label, IconData icon, Function(String) onSave,
      {bool isPassword = false,
      int maxLines = 1,
      TextInputType? keyboardType,
      bool isRequired = true,
      String? hintText}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        maxLines: maxLines,
        obscureText: isPassword,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF1E3A8A)),
          labelText: label,
          hintText: hintText,
          labelStyle: GoogleFonts.poppins(color: Colors.grey[600]),
          filled: true,
          fillColor: Colors.grey[50],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF06B6D4), width: 2),
          ),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return _currentLang == 'en' ? 'This field is required' : 'هذا الحقل مطلوب';
          }
          return null;
        },
        onChanged: onSave,
      ),
    );
  }
}

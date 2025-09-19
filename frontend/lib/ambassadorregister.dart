import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ambassador.dart';
import 'ambassadorLogin.dart';

class AmbassadorRegisterPage extends StatefulWidget {
  final String language;
  
  const AmbassadorRegisterPage({super.key, required this.language});

  @override
  State<AmbassadorRegisterPage> createState() => _AmbassadorRegisterPageState();
}

class _AmbassadorRegisterPageState extends State<AmbassadorRegisterPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Form controllers - ONLY 4 FIELDS
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _aadhaarController = TextEditingController();
  
  // Auto-filled data from signup (non-editable)
  String _fullName = '';
  String _phone = '';
  String _address = '';
  String _occupation = '';
  
  // Form state
  bool _isLoading = false;
  String _message = '';
  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _checkExistingApplication();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _aadhaarController.dispose();
    super.dispose();
  }

  // Check if user already applied/approved
  Future<void> _checkExistingApplication() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasApplied = prefs.getBool('ambassador_applied') ?? false;
      final isApproved = prefs.getBool('ambassador_approved') ?? false;
      
      print('Checking Ambassador Status:');
      print('  - Has Applied: $hasApplied');
      print('  - Is Approved: $isApproved');
      
      // If already approved, navigate to login page immediately
      if (mounted && hasApplied && isApproved) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => AmbassadorLoginPage(language: widget.language),
              ),
            );
          }
        });
      }
    } catch (e) {
      print('❌ Error checking ambassador status: $e');
    }
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString('user_data');
      
      if (userDataString != null) {
        final userData = json.decode(userDataString);
        if (mounted) {
          setState(() {
            _fullName = userData['fullName'] ?? 'Demo User';
            _phone = userData['phone'] ?? '+91 9876543210';
            _address = userData['address'] ?? 'Demo Address, Kerala';
            _occupation = userData['occupation'] ?? 'Professional';
          });
        }
        print('✅ User data loaded successfully');
      } else {
        if (mounted) {
          setState(() {
            _fullName = 'Demo User';
            _phone = '+91 9876543210';
            _address = 'Demo Address, Kerala';
            _occupation = 'Software Developer';
          });
        }
        print('⚠️ Using demo data');
      }
    } catch (e) {
      print('❌ Error loading user data: $e');
      if (mounted) {
        setState(() {
          _fullName = 'Demo User';
          _phone = '+91 9876543210';
          _address = 'Demo Address, Kerala';
          _occupation = 'Professional';
        });
      }
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    
    setState(() => _message = message);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 14))),
          ],
        ),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccess(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message, style: const TextStyle(fontSize: 14))),
          ],
        ),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Navigate back to ambassador page properly
  void _navigateBack() {
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => AmbassadorPage(language: widget.language),
        ),
      );
    }
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate()) {
      _showError('Please fill all required fields correctly');
      return;
    }

    if (!mounted) return;
    setState(() => _isLoading = true);

    // Show processing dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Color(0xFF6B73FF)),
              const SizedBox(height: 16),
              Text(
                'Creating your ambassador account...',
                style: TextStyle(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      );
    }

    try {
      // Simulate processing
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted) return;
      
      // Save ambassador data
      final prefs = await SharedPreferences.getInstance();
      final ambassadorData = {
        'username': _usernameController.text.trim(),
        'password': _passwordController.text.trim(), // In real app, hash this
        'fullName': _fullName,
        'phone': _phone,
        'aadhaarNumber': _aadhaarController.text.trim().replaceAll(' ', ''),
        'address': _address,
        'occupation': _occupation,
        'applicationDate': DateTime.now().toIso8601String(),
        'status': 'approved', // Auto-approve for demo
        'ambassadorId': 'AMB-KL-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
        'trustScore': 85.0,
        'completedTasks': 0,
        'totalEarnings': 0.0,
        'isVerified': true, // Auto-verify without photos
      };
      
      await prefs.setString('ambassador_data', json.encode(ambassadorData));
      await prefs.setBool('ambassador_applied', true);
      await prefs.setBool('ambassador_approved', true);
      
      print('✅ Ambassador registration successful');
      
      // Close processing dialog - check mounted first
      if (mounted) {
        Navigator.pop(context); // Close dialog
        
        // Show success dialog instead of direct navigation
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle,
                      color: Colors.green[600],
                      size: 48,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Registration Successful!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Welcome to KERIS Ambassadors! Your account has been created successfully.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close success dialog
                        // Navigate to login page
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AmbassadorLoginPage(language: widget.language),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6B73FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(
                        'Continue to Login',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
      }
      
    } catch (e) {
      print('❌ Registration error: $e');
      
      // Close dialog if still mounted
      if (mounted) {
        Navigator.pop(context);
        _showError('Registration failed. Please try again.');
      }
    } finally {
      // Always reset loading state if mounted
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Aadhaar number validator
  String? _validateAadhaar(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your Aadhaar number';
    }
    
    // Remove spaces and check if 12 digits
    String cleanAadhaar = value.replaceAll(' ', '');
    if (cleanAadhaar.length != 12 || !RegExp(r'^\d{12}$').hasMatch(cleanAadhaar)) {
      return 'Please enter a valid 12-digit Aadhaar number';
    }
    
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _navigateBack();
        return false; // Prevent default back behavior
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFF6B73FF),
          elevation: 0,
          title: const Text(
            'Become an Ambassador', 
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _navigateBack,
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6B73FF).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.people_outline,
                          color: Color(0xFF6B73FF),
                          size: 40,
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      const Text(
                        'Join KERIS Ambassadors',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      const Text(
                        'Help migrant workers access healthcare and earn rewards for verified social impact',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF4A5568),
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),

                // Error message card
                if (_message.isNotEmpty) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      border: Border.all(color: Colors.red[300]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(_message, style: TextStyle(color: Colors.red[700], fontSize: 14)),
                        ),
                        IconButton(
                          onPressed: () {
                            if (mounted) setState(() => _message = '');
                          },
                          icon: Icon(Icons.close, color: Colors.red[600], size: 18),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ],

                // Auto-filled Information
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    border: Border.all(color: Colors.blue[200]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info, color: Colors.blue[600], size: 16),
                          const SizedBox(width: 8),
                          const Text(
                            'Information from your profile',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF6B73FF)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Name: $_fullName', style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748))),
                      const SizedBox(height: 4),
                      Text('Phone: $_phone', style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748))),
                      const SizedBox(height: 4),
                      Text('Address: $_address', style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748))),
                      const SizedBox(height: 4),
                      Text('Occupation: $_occupation', style: const TextStyle(fontSize: 14, color: Color(0xFF2D3748))),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),

                // ONLY 4 FORM FIELDS - Super Simple!
                
                // Username Field
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(
                    labelText: 'Username *',
                    hintText: 'Create a unique username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: Icon(Icons.person, color: Color(0xFF6B73FF)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
                    LengthLimitingTextInputFormatter(20),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    }
                    if (value.length < 3) {
                      return 'Username must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),

                // Password Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password *',
                    hintText: 'Minimum 6 characters',
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: const Icon(Icons.lock, color: Color(0xFF6B73FF)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible ? Icons.visibility : Icons.visibility_off,
                        color: const Color(0xFF6B73FF),
                      ),
                      onPressed: () {
                        if (mounted) setState(() => _passwordVisible = !_passwordVisible);
                      },
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),

                // Confirm Password Field
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: !_confirmPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password *',
                    hintText: 'Re-enter your password',
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF6B73FF)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _confirmPasswordVisible ? Icons.visibility : Icons.visibility_off,
                        color: const Color(0xFF6B73FF),
                      ),
                      onPressed: () {
                        if (mounted) setState(() => _confirmPasswordVisible = !_confirmPasswordVisible);
                      },
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 20),

                // Aadhaar Number Field
                TextFormField(
                  controller: _aadhaarController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      // Add spaces every 4 digits for better readability
                      String text = newValue.text.replaceAll(' ', '');
                      String formatted = '';
                      for (int i = 0; i < text.length; i++) {
                        if (i > 0 && i % 4 == 0) {
                          formatted += ' ';
                        }
                        formatted += text[i];
                      }
                      return TextEditingValue(
                        text: formatted,
                        selection: TextSelection.collapsed(offset: formatted.length),
                      );
                    }),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Aadhaar Number *',
                    hintText: '1234 5678 9012',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF6B73FF), width: 2),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    prefixIcon: Icon(Icons.credit_card, color: Color(0xFF6B73FF)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  validator: _validateAadhaar,
                ),
                
                const SizedBox(height: 32),

                // Success Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    border: Border.all(color: Colors.green[200]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green[600], size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Quick Registration',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.green[800]),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'No photos required! Just fill these 4 fields and you\'re ready to become an ambassador.',
                              style: TextStyle(fontSize: 12, color: Colors.green[700]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitApplication,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B73FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text('Creating Account...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ],
                          )
                        : const Text(
                            'Create Ambassador Account',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

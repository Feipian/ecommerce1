import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import 'OTP/otp_screen.dart';

class AddAddressPage extends StatefulWidget {
  final String? docId; // For edit mode
  final Map<String, dynamic>? existingData;
  const AddAddressPage({super.key, this.docId, this.existingData});


  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  String? _completePhoneNumber;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _altPhoneController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _houseController = TextEditingController();
  final TextEditingController _roadController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();


  // 🚀 NEW: Get the primary verified phone from the logged-in user
  final String? _verifiedUserPhone = FirebaseAuth.instance.currentUser?.phoneNumber;

  int _resendTime = 60; // Initial countdown time (e.g., 60 seconds)
  Timer? _timer;
  bool _isCodeSent = false; // Tracks if verification has been initiated

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String addressType = 'Home';

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    // Pre-fill fields when editing
    if (widget.existingData != null) {
      final data = widget.existingData!;
      _nameController.text = data['fullName'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _altPhoneController.text = data['altPhone'] ?? '';
      _pincodeController.text = data['pincode'] ?? '';
      _stateController.text = data['state'] ?? '';
      _cityController.text = data['city'] ?? '';
      _houseController.text = data['house'] ?? '';
      _roadController.text = data['road'] ?? '';
      _landmarkController.text = data['landmark'] ?? '';
      addressType = data['addressType'] ?? 'Home';
    }
  }


  // 🚀 NEW: Function to check if the current phone field value is verified
  bool _isCurrentPhoneVerified() {
    // Use _completePhoneNumber (from IntlPhoneField) if available, otherwise use text controller
    final currentPhone = _completePhoneNumber ?? _phoneController.text.trim();

    // The phone is verified if it matches the primary verified phone from Firebase
    // AND the phone field is not empty (ensures user hasn't deleted the number)
    return currentPhone.isNotEmpty && _verifiedUserPhone != null && currentPhone == _verifiedUserPhone;
  }

  void _startResendTimer() {
    _isCodeSent = true;
    _resendTime = 60; // Reset to 60 seconds
    _timer?.cancel(); // Cancel any existing timer

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendTime == 0) {
        setState(() {
          _timer?.cancel();
          _isCodeSent = false; // Allow resending
        });
      } else {
        setState(() {
          _resendTime--;
        });
      }
    });
  }

// ... (The entire AddAddressPage and _AddAddressPageState class definitions)

// Remove the existing _showCodeDialog method entirely!
// It is no longer needed.

// Replace your existing verifyPhone method with this:
  Future<void> verifyPhone() async {
    final user = FirebaseAuth.instance.currentUser;
    String? phone = _completePhoneNumber ?? _phoneController.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter your phone number")),
      );
      return;
    }

    // Set loading state while waiting for SMS
    setState(() => _isLoading = true);

    try {
      FirebaseAuth auth = FirebaseAuth.instance;

      await auth.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // ANDROID ONLY! Auto-verification
          await auth.currentUser?.linkWithCredential(credential);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Phone verified automatically")),

          );
          // If auto-verified, proceed to save address
          _saveAddress(skipVerification: true);
        },
        verificationFailed: (FirebaseAuthException error) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Verification failed: ${error.message}')),
          );
        },
        codeSent: (String verificationId, int? forceResendingToken) async {
          // 🚀 KEY CHANGE: Navigate to the new OtpScreen
          setState(() => _isLoading = false); // Stop loader on current page

          // 🚀 START THE TIMER HERE
          _startResendTimer();

          // Pass the verificationId and a callback to save the address later
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(
                verificationId: verificationId,
                // When the OTP is successfully entered, this function is called:
                onVerificationSuccess: () => _saveAddress(skipVerification: true),
              ),
            ),
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          setState(() => _isLoading = false);
        },
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Error verifying phone number")),
      );
    }
  }

  Future<void> _saveAddress({bool skipVerification = false}) async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to save your address.")),
      );
      return;
    }

    // Check if phone number is verified, and if not, verify it first.
    if (!skipVerification && (user.phoneNumber == null || user.phoneNumber!.isEmpty)) {
      await verifyPhone();
      return;
    }

    setState(() => _isLoading = true);

    final addressData = {
      'fullName': _nameController.text.trim(),
      'phone': _completePhoneNumber ?? _phoneController.text.trim(),
      'altPhone': _altPhoneController.text.trim(),
      'pincode': _pincodeController.text.trim(),
      'state': _stateController.text.trim(),
      'city': _cityController.text.trim(),
      'house': _houseController.text.trim(),
      'road': _roadController.text.trim(),
      'landmark': _landmarkController.text.trim(),
      'addressType': addressType,
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses');

      if (widget.docId != null) {
        // Update existing address
        await ref.doc(widget.docId).update(addressData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✏️ Address Updated Successfully")),
        );
      } else {
        // Add new address
        await ref.add(addressData);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("✅ Address Added Successfully"))
        );
      }

      Navigator.pop(context); // Go back to Address list page
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error saving address: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    final isEditMode = widget.docId != null;
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Address' : 'Add Address'),
        centerTitle: true,
        backgroundColor: Colors.grey.shade100,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('Full Name', _nameController),

              Padding(
                padding: const EdgeInsets.only(bottom: 14.0), // Keep consistent bottom padding
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center, // 🔑 Align items vertically centered
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 60, // 🔑 Explicitly set a consistent height for the IntlPhoneField
                        // This includes padding. Adjust if necessary for your overall design.
                        child: IntlPhoneField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            labelText: 'Phone Number *',
                            labelStyle: const TextStyle(color: Colors.black54),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12), // Adjust padding slightly
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.black26),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.black26),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Colors.black87),
                            ),
                            counterText: "", // 🚀 Hide the character counter
                          ),
                          initialCountryCode: 'US',
                          onChanged: (phone) {
                            _completePhoneNumber = phone.completeNumber;
                          },
                          validator: (value) {
                            if (value == null || value.number.isEmpty) {
                              return 'Please enter your phone number';
                            }
                            // You might want to add more robust phone number validation here
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    _buildVerificationWidget(),
                    
                    // // 🚀 VERIFY BUTTON - Optimized Alignment
                    // SizedBox(
                    //   height: 58, // 🔑 Slightly less than IntlPhoneField height,
                    //   // or try 60 if you want it to fill completely.
                    //   // This allows the Align widget to shift it.
                    //   child: Align( // 🔑 Use Align to adjust vertical position within its SizedBox
                    //     alignment: Alignment.center, // Center the button text/loader
                    //     child: ElevatedButton(
                    //       onPressed: (_isLoading || (_isCodeSent && _resendTime > 0))
                    //           ? null
                    //           : () {
                    //         // Validate only the phone field before calling verifyPhone
                    //         if (_formKey.currentState!.validate()) { // Validate form to catch phone number validation
                    //           if (_phoneController.text.trim().isNotEmpty) {
                    //             verifyPhone();
                    //           } else {
                    //             ScaffoldMessenger.of(context).showSnackBar(
                    //               const SnackBar(
                    //                   content: Text("Please enter a phone number to verify")),
                    //             );
                    //           }
                    //         }
                    //       },
                    //       style: ElevatedButton.styleFrom(
                    //         backgroundColor: Colors.black,
                    //         shape: RoundedRectangleBorder(
                    //           borderRadius: BorderRadius.circular(8),
                    //         ),
                    //         padding: const EdgeInsets.symmetric(horizontal: 12),
                    //       ),
                    //       child: _isLoading // Use _isLoading from AddAddressPage for overall loading, not _isVerifying from OtpScreen
                    //           ? const SizedBox(
                    //         width: 20, // Adjust size for better fit
                    //         height: 20,
                    //         child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    //       )
                    //           : Text(
                    //         _isCodeSent && _resendTime > 0
                    //             ? 'Resend ($_resendTime s)' // Shorter text for better fit
                    //             : _isCodeSent ? 'Resend' : 'Verify',
                    //         style: const TextStyle(color: Colors.white),
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ],
                ),
              ),

              _buildTextField('Alternate Phone number', _altPhoneController,
                  keyboardType: TextInputType.phone, required: false),
              _buildTextField('Pincode', _pincodeController,
                  keyboardType: TextInputType.number),
              Row(
                children: [
                  Expanded(child: _buildTextField('State', _stateController)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildTextField('City', _cityController)),
                ],
              ),
              _buildTextField('House No., Building Name', _houseController),
              _buildTextField('Road name, Area, Colony', _roadController),
              _buildTextField(
                  'Nearby Famous Shop / Landmark', _landmarkController),

              const SizedBox(height: 10),
              const Text(
                'Type of address',
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  _buildAddressTypeButton('Home', Icons.home_outlined),
                  const SizedBox(width: 12),
                  _buildAddressTypeButton('Work', Icons.work_outline),
                ],
              ),

              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveAddress,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      :  Text( isEditMode ? 'Update Address' : 'Save Address',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationWidget() {
    if (_isCurrentPhoneVerified()) {
      // Case 1: Phone is verified (show badge)
      return Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.shade400),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline, color: Colors.green, size: 20),
            Text(
              'Verified',
              style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    } else {
      // Case 2: Phone is NOT verified (show Verify/Resend button)
      return SizedBox(
        height: 58,
        child: Align(
          alignment: Alignment.center,
          child: ElevatedButton(
            onPressed: (_isLoading || (_isCodeSent && _resendTime > 0))
                ? null
                : () {
              if (_formKey.currentState!.validate()) {
                if (_phoneController.text.trim().isNotEmpty) {
                  verifyPhone();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter a phone number to verify")),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 10), // Reduced padding for shorter text
            ),
            child: _isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
            )
                : Text(
              _isCodeSent && _resendTime > 0
                  ? 'Resend ($_resendTime s)'
                  : _isCodeSent ? 'Resend' : 'Verify',
              style: const TextStyle(color: Colors.white, fontSize: 12), // Smaller font for timer
            ),
          ),
        ),
      );
    }
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType? keyboardType,
        bool required = true, // 👈 new optional flag
      }
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: required ? '$label *' : '$label',
          labelStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black26),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black26),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.black87),
          ),
        ),
        validator: (value) {
          if (required && (value == null || value.isEmpty)) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildAddressTypeButton(String type, IconData icon) {
    final bool selected = addressType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            addressType = type;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? Colors.black : Colors.black26,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : Colors.black54,
              ),
              const SizedBox(height: 4),
              Text(
                type,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
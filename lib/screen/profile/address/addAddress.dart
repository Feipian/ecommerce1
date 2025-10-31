import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

// 🚀 Imports from split files (Ensure these are in your project)
import 'package:ecommerce/data/location_data.dart';
import './addressFormWidgets.dart';
import './addressVerificationMixin.dart';

// ✅ Import the global data file




class AddAddressPage extends StatefulWidget {


  final String? docId;
  final Map<String, dynamic>? existingData;
  const AddAddressPage({super.key, this.docId, this.existingData});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage>
    with AddressVerificationMixin<AddAddressPage>
    implements AddressVerificationState {
  // --- 1. State Variables ---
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

  // ✅ List to hold cities based on the currently selected state
  List<String> _currentCities = [];

  String addressType = 'Home';
  bool _isLoading = false;

  String _selectedCountry = 'India'; // Default to a country
  Map<String, List<String>> _currentStateCityMap = GlobalLocationData.countryStateMap['India']!;
  List<String> _currentStates = GlobalLocationData.countryStateMap['India']!.keys.toList();


  // --- 2. Mixin requirements ---
  @override
  GlobalKey<FormState> get formKey => _formKey;
  @override
  String? get completePhoneNumber => _completePhoneNumber;
  @override
  TextEditingController get phoneController => _phoneController;
  @override
  void setLoader(bool loading) => setState(() => _isLoading = loading);
  @override
  void startTimer() => startResendTimer();
  @override
  void stopTimer() => cancelTimer();

  // --- 3. Lifecycle ---
  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      final data = widget.existingData!;
      _nameController.text = data['fullName'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _altPhoneController.text = data['altPhone'] ?? '';
      _pincodeController.text = data['pincode'] ?? '';
      _selectedCountry = data['country'] ?? 'India';
      _stateController.text = data['state'] ?? '';
      _cityController.text = data['city'] ?? '';

      // Set the active map based on the loaded country
      _currentStateCityMap = GlobalLocationData.getStatesForCountry(_selectedCountry);
      _currentStates = _currentStateCityMap.keys.toList();

      // ✅ Populate cities based on existing state for edit mode
      if (_stateController.text.isNotEmpty) {
        _currentCities =
            GlobalLocationData.indianStateCityMap[_stateController.text] ?? [];
      }

      _houseController.text = data['house'] ?? '';
      _roadController.text = data['road'] ?? '';
      _landmarkController.text = data['landmark'] ?? '';
      addressType = data['addressType'] ?? 'Home';
    }
  }

  @override
  void dispose() {
    cancelTimer();
    // Dispose all controllers
    _nameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _pincodeController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _houseController.dispose();
    _roadController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  // --- 4. Save Logic ---
  @override
  Future<void> saveAddress({bool skipVerification = false}) async {
    if (!_formKey.currentState!.validate()) return;

    // Optional: Add validation that State and City are selected
    if (_stateController.text.isEmpty || _cityController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both State and City.")),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to save your address.")),
      );
      return;
    }

    if (!skipVerification &&
        (user.phoneNumber == null || user.phoneNumber!.isEmpty)) {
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
      'country': _selectedCountry,
      'timestamp': FieldValue.serverTimestamp(),
    };

    try {
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses');

      if (widget.docId != null) {
        await ref.doc(widget.docId).update(addressData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✏️ Address Updated Successfully")),
        );
      } else {
        await ref.add(addressData);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Address Added Successfully")),
        );
      }

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Error saving address: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // --- 5. Build Method ---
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildTextField('Full Name', _nameController, context: context),
                const SizedBox(height: 12),

                /// ✅ Phone Number Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: SizedBox(
                        height: 75,
                        child: IntlPhoneField(
                          controller: _phoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number *',
                            labelStyle: TextStyle(color: Colors.black54),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(color: Colors.black26),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(color: Colors.black26),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.all(Radius.circular(8)),
                              borderSide: BorderSide(color: Colors.black87),
                            ),
                            counterText: "",
                          ),
                          initialCountryCode: 'IN',
                          keyboardType: TextInputType.phone,
                          onChanged: (phone) {
                            _completePhoneNumber = phone.completeNumber;
                            if (!isCurrentPhoneVerified()) {
                              setState(() {
                                cancelTimer();
                              });
                            }
                          },
                          validator: (value) {
                            if (value == null || value.number.isEmpty) {
                              return 'Please enter your phone number';
                            } else if (value.number.length != 10) {
                              return 'Phone number must be 10 digits';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 15),
                        child: buildVerificationWidget(
                          isCurrentPhoneVerified: isCurrentPhoneVerified(),
                          isLoading: _isLoading,
                          isCodeSent: isCodeSent,
                          resendTime: resendTime,
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              verifyPhone();
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                buildTextField(
                  'Alternate Phone Number',
                  _altPhoneController,
                  keyboardType: TextInputType.phone,
                  required: false,
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length != 10) {
                      return 'Must be 10 digits';
                    }
                    return null;
                  },
                  context: context,
                ),
                buildCountryDropdown(context), // New helper function for the dropdown

                const SizedBox(height: 12),
                buildTextField(
                  'Pincode',
                  _pincodeController,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your pincode';
                    } else if (value.length != 6) {
                      return 'Pincode must be 6 digits';
                    }
                    return null;
                  },
                  context: context,
                ),

                const SizedBox(height: 12),

                /// ✅ State Dropdown + City Dropdown (CASCADING)
                Row(
                  children: [
                    // --- 1. State Dropdown ---
                    Flexible(
                      child: Container(
                        height: 60,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: _stateController.text.isNotEmpty
                              ? _stateController.text
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'State *',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: InputBorder.none,
                            contentPadding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                          ),
                          items: _currentStates
                              .map((state) => DropdownMenuItem(
                            value: state,
                            child: Text(
                              state,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _stateController.text = value ?? '';
                              // ⚠️ Filter cities and reset city field
                              _currentCities = _currentStateCityMap[value] ?? [];
                              _cityController.text = '';
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a state';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // --- 2. City Dropdown ---
                    Flexible(
                      child: Container(
                        height: 60,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          // Only set initial value if it exists AND is in the current filtered list
                          value: _cityController.text.isNotEmpty && _currentCities.contains(_cityController.text)
                              ? _cityController.text
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'City *',
                            labelStyle: TextStyle(color: Colors.black54),
                            border: InputBorder.none,
                            contentPadding:
                            EdgeInsets.symmetric(vertical: 12, horizontal: 0),
                          ),
                          // Items are the filtered cities
                          items: _currentCities
                              .map((city) => DropdownMenuItem(
                            value: city,
                            child: Text(
                              city,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ))
                              .toList(),
                          // Disable if no state is selected
                          onChanged: _stateController.text.isEmpty
                              ? null
                              : (value) {
                            setState(() {
                              _cityController.text = value ?? '';
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a city';
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ],
                ),


                const SizedBox(height: 12),
                buildTextField(
                    'House No., Building Name', _houseController, context: context),
                const SizedBox(height: 12),
                buildTextField(
                    'Road name, Area, Colony', _roadController, context: context),
                const SizedBox(height: 12),
                buildTextField('Nearby Famous Shop / Landmark', _landmarkController,
                    context: context),

                const SizedBox(height: 20),
                const Text(
                  'Type of address',
                  style:
                  TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    buildAddressTypeButton('Home', Icons.home_outlined, addressType,
                            (type) => setState(() => addressType = type)),
                    const SizedBox(width: 12),
                    buildAddressTypeButton('Work', Icons.work_outline, addressType,
                            (type) => setState(() => addressType = type)),
                  ],
                ),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                      isEditMode ? 'Update Address' : 'Save Address',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget buildCountryDropdown(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.black26),
      ),
      child: DropdownButtonFormField<String>(
        isExpanded: true,
        value: _selectedCountry,
        decoration: const InputDecoration(
          labelText: 'Country *',
          labelStyle: TextStyle(color: Colors.black54),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 0),
        ),
        items: GlobalLocationData.availableCountries
            .map((country) => DropdownMenuItem(
          value: country,
          child: Text(
            country,
            overflow: TextOverflow.ellipsis,
          ),
        ))
            .toList(),
        onChanged: (value) {
          setState(() {
            _selectedCountry = value ?? 'India';

            // ⚠️ Reset State and City when Country changes
            _currentStateCityMap = GlobalLocationData.getStatesForCountry(_selectedCountry);
            _currentStates = _currentStateCityMap.keys.toList();
            _currentCities = [];
            _stateController.text = '';
            _cityController.text = '';

            // You may need to update the phone field's country code based on the selection
            // if you want to fully integrate it.
          });
        },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Please select a country';
          }
          return null;
        },
      ),
    );
  }
}
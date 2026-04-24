import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../core/palette.dart';
import '../state/cirq_state.dart';
import '../widgets/glow_circle.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  
  String _selectedCategory = 'Books';
  String _selectedCondition = 'Good';
  String _selectedYear = '2024';
  bool _isNegotiable = true;
  final _locationController = TextEditingController();
  XFile? _imageFile;
  bool _isSubmitting = false;

  final List<String> _categories = ['Books', 'Clothes', 'Electronics', 'Notes', 'Furniture', 'Other'];
  final List<String> _conditions = ['New', 'Like New', 'Good', 'Fair'];
  final List<String> _years = ['2024', '2023', '2022', '2021', '2020', 'Before 2020'];

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() => _imageFile = image);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a photo of the item!'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    
    final state = Provider.of<CirqState>(context, listen: false);
    final success = await state.addProduct(
      title: _titleController.text,
      price: double.tryParse(_priceController.text) ?? 0.0,
      category: _selectedCategory,
      condition: _selectedCondition,
      imageFile: _imageFile,
      description: _descController.text,
      campusLocation: _locationController.text,
      purchaseYear: _selectedYear,
      isNegotiable: _isNegotiable,
    );

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing added successfully!'), backgroundColor: Colors.green),
        );
        state.setTab(0); // Go back to Home
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to add listing. Please try again.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          const GlowCircle(top: -50, left: -50, color: Color(0x33E8703A)),
          const GlowCircle(bottom: 100, right: -50, color: Color(0x22F5956A)),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    const Text('Post a Listing', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kText, letterSpacing: -0.8)),
                    const Text('Sell items to your campus community', style: TextStyle(fontSize: 14, color: kSub)),
                    const SizedBox(height: 32),
                    
                    // Image Placeholder / Preview
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 220,
                        width: double.infinity,
                        decoration: Palette.glassBox(radius: 24, fill: kSurface, border: _imageFile != null ? kOrange : kBorder),
                        child: _imageFile == null 
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_a_photo_rounded, color: kOrange.withOpacity(0.5), size: 48),
                                const SizedBox(height: 12),
                                const Text('Add Product Photo', style: TextStyle(color: kSub, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            )
                          : Column(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                    child: Image.network(
                                      _imageFile!.path,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 50, color: kSub),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: const Text('Tap to change photo', style: TextStyle(color: kOrange, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                      ),
                    ),
                    
                    const SizedBox(height: 28),
                    _buildLabel('Item Title'),
                    _buildTextField(_titleController, 'e.g. Calculus Textbook, iPhone 13', (v) => v!.isEmpty ? 'Please enter a title' : null),
                    
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Price (₹)'),
                              _buildTextField(_priceController, '0.00', (v) => v!.isEmpty ? 'Required' : null, keyboardType: TextInputType.number),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Condition'),
                              _buildDropdown(_conditions, _selectedCondition, (v) => setState(() => _selectedCondition = v!)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Category'),
                              _buildDropdown(_categories, _selectedCategory, (v) => setState(() => _selectedCategory = v!)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Purchase Year'),
                              _buildDropdown(_years, _selectedYear, (v) => setState(() => _selectedYear = v!)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    _buildLabel('Campus Meetup Point'),
                    _buildTextField(_locationController, 'e.g. Library, Hostel 4, Main Gate', (v) => v!.isEmpty ? 'Meetup point is compulsory' : null),

                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: Palette.glassBox(radius: 20, fill: kSurface, border: kBorder),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Negotiable Price', style: TextStyle(color: kText, fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('Are you open to offers?', style: TextStyle(color: kSub, fontSize: 11)),
                            ],
                          ),
                          Switch(
                            value: _isNegotiable,
                            onChanged: (v) => setState(() => _isNegotiable = v),
                            activeColor: kOrange,
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                    _buildLabel('Description'),
                    _buildTextField(_descController, 'Tell us more about the item...', null, maxLines: 3),
                    
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kOrange,
                          foregroundColor: kWhite,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          elevation: 0,
                        ),
                        child: _isSubmitting 
                          ? const Center(child: CircularProgressIndicator(color: kWhite))
                          : const Text('Post Listing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(text, style: const TextStyle(color: kText, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, String? Function(String?)? validator, {TextInputType? keyboardType, int maxLines = 1}) {
    return Container(
      decoration: Palette.glassBox(radius: 16, fill: kSurface, border: kBorder),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(color: kText, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: kSub, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildDropdown(List<String> items, String value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: Palette.glassBox(radius: 16, fill: kSurface, border: kBorder),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: kSurface,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kSub),
          style: const TextStyle(color: kText, fontSize: 14),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

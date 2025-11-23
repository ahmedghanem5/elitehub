import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:carhup/features/user/data/models/car_model.dart';
import 'package:carhup/auth/admin/presentation/cubit/admin_car_cubit.dart';
import 'package:carhup/features/user/presentation/cubit/user_car_cubit.dart';

class AdminAddCarPage extends StatefulWidget {
  final Car? existingCar;

  const AdminAddCarPage({super.key, this.existingCar});

  @override
  State<AdminAddCarPage> createState() => _AdminAddCarPageState();
}

class _AdminAddCarPageState extends State<AdminAddCarPage> {
  // ---- Stepper ----
  int _currentStep = 0;

  // ---- Forms Keys لكل Step ----
  final GlobalKey<FormState> _step1Key = GlobalKey<FormState>();
  final GlobalKey<FormState> _step2Key = GlobalKey<FormState>();

  // ---- Controllers ----
  late TextEditingController _titleController;
  late TextEditingController _brandController;
  late TextEditingController _modelController;
  late TextEditingController _yearController;
  late TextEditingController _priceController;
  late TextEditingController _mileageController;
  late TextEditingController _descriptionController;

  // ---- Dropdown values ----
  final List<String> _gearTypes = const [
    'مانيوال',
    'أوتوماتيك',
    'نصف أوتوماتيك',
  ];
  final List<String> _fuelTypes = const [
    'بنزين',
    'ديزل',
    'غاز',
    'كهرباء',
    'هجين',
  ];
  final List<String> _conditions = const [
    'زيرو',
    'مستعمل',
  ];

  String? _selectedGearType;
  String? _selectedFuelType;
  String? _selectedCondition; // زيرو / مستعمل

  bool _isActive = true;

  // ---- Images ----
  final ImagePicker _picker = ImagePicker();
  List<String> _images = []; // paths أو URLs للصور

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final car = widget.existingCar;

    _titleController = TextEditingController(text: car?.title ?? '');
    _brandController = TextEditingController(text: car?.brand ?? '');
    _modelController = TextEditingController(text: car?.model ?? '');
    _yearController =
        TextEditingController(text: car != null ? car.year.toString() : '');
    _priceController =
        TextEditingController(text: car != null ? car.price.toString() : '');
    _mileageController =
        TextEditingController(text: car != null ? car.mileage.toString() : '');
    _descriptionController =
        TextEditingController(text: car?.description ?? '');

    _selectedGearType = car?.gearType;
    _selectedFuelType = car?.fuelType;
    _selectedCondition =
        car == null ? null : (car.isNew ? 'زيرو' : 'مستعمل');

    _isActive = car?.isActive ?? true;
    _images = List<String>.from(car?.images ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _priceController.dispose();
    _mileageController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ---------- Images ----------
  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 80);

    if (picked.isNotEmpty) {
      setState(() {
        _images.addAll(picked.map((x) => x.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  // ---------- Validation helpers ----------
  bool _validateStep1() {
    return _step1Key.currentState?.validate() ?? false;
  }

  bool _validateStep2({bool showMessages = true}) {
    final validForm = _step2Key.currentState?.validate() ?? false;
    if (!validForm) return false;

    if (_selectedGearType == null ||
        _selectedFuelType == null ||
        _selectedCondition == null) {
      if (showMessages) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('من فضلك اختر نوع الفتيس والوقود والحالة'),
          ),
        );
      }
      return false;
    }
    return true;
  }

  bool _validateImages({bool showMessages = true}) {
    if (_images.isEmpty) {
      if (showMessages) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('من فضلك اختر على الأقل صورة واحدة للعربية'),
          ),
        );
      }
      return false;
    }
    return true;
  }

  // ---------- رفع الصور على Supabase Storage ----------
  Future<List<String>> _uploadAllImages(String carId) async {
    final supabase = Supabase.instance.client;
    final urls = <String>[];

    for (int i = 0; i < _images.length; i++) {
      final path = _images[i];

      // لو الصورة أصلًا URL (في حالة التعديل) نخليها زي ما هي
      if (path.startsWith('http')) {
        urls.add(path);
        continue;
      }

      final file = File(path);
      if (!await file.exists()) continue;

      final ext = path.split('.').last;
      final filePathInBucket = '$carId/img_$i.$ext';

      // نرفع الملف على bucket اسمها 'cars'
      await supabase.storage.from('cars').upload(
            filePathInBucket,
            file,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );

      // نجيب رابط مباشر للصورة (bucket لازم تكون Public)
      final publicUrl =
          supabase.storage.from('cars').getPublicUrl(filePathInBucket);

      urls.add(publicUrl);
    }

    return urls;
  }

  // ---------- Save ----------
  Future<void> _save() async {
    final isEdit = widget.existingCar != null;

    final allValid = _validateStep1() &&
        _validateStep2(showMessages: false) &&
        _validateImages(showMessages: false);

    if (!allValid) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تأكد من إدخال جميع البيانات بشكل صحيح')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final isNew = _selectedCondition == 'زيرو';
      final carId = isEdit
          ? widget.existingCar!.id
          : DateTime.now().millisecondsSinceEpoch.toString();

      // 1) نرفع الصور ونجيب URLs من Supabase
      final imageUrls = await _uploadAllImages(carId);

      // 2) نكوّن كائن العربية بالـ URLs
      final car = Car(
        id: carId,
        title: _titleController.text.trim(),
        brand: _brandController.text.trim(),
        model: _modelController.text.trim(),
        year: int.tryParse(_yearController.text.trim()) ?? 0,
        price: int.tryParse(_priceController.text.trim()) ?? 0,
        mileage: int.tryParse(_mileageController.text.trim()) ?? 0,
        gearType: _selectedGearType ?? '',
        fuelType: _selectedFuelType ?? '',
        isNew: isNew,
        images: imageUrls,
        description: _descriptionController.text.trim(),
        isActive: _isActive,
      );

      final adminCubit = context.read<AdminCarCubit>();

      if (isEdit) {
        await adminCubit.updateCar(car);
      } else {
        await adminCubit.addCar(car);
      }

      // بعد ما نخلص من الريبو، نعمل refresh لليوزر
      try {
        await context.read<UserCarCubit>().loadCars();
      } catch (_) {}

      if (!mounted) return;

      // نرجع لليستة
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حصل خطأ أثناء رفع الصور: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // ---------- Stepper actions ----------
  void _onStepContinue() {
    if (_currentStep == 0) {
      if (_validateStep1()) {
        setState(() => _currentStep = 1);
      }
      return;
    }

    if (_currentStep == 1) {
      if (_validateStep2()) {
        setState(() => _currentStep = 2);
      }
      return;
    }

    if (_currentStep == 2) {
      if (_validateImages()) {
        _save();
      }
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  // ---------- Steps UI ----------
  List<Step> _buildSteps(bool isEdit) {
    return [
      Step(
        title: const Text('البيانات'),
        isActive: _currentStep >= 0,
        state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _step1Key,
          child: Column(
            children: [
              _buildTextField(
                _titleController,
                'عنوان الإعلان / العربية',
              ),
              _buildTextField(
                _brandController,
                'الماركة',
              ),
              _buildTextField(
                _modelController,
                'الموديل',
              ),
              _buildTextField(
                _yearController,
                'سنة الصنع',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك أدخل سنة الصنع';
                  }
                  final year = int.tryParse(value);
                  if (year == null) {
                    return 'من فضلك أدخل رقم صحيح';
                  }
                  if (value.length != 4 ||
                      year < 1980 ||
                      year > DateTime.now().year + 1) {
                    return 'من فضلك أدخل سنة صحيحة مثل 2020';
                  }
                  return null;
                },
              ),
              _buildTextField(
                _priceController,
                'السعر',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك أدخل السعر';
                  }
                  final price = int.tryParse(value);
                  if (price == null) {
                    return 'من فضلك أدخل رقم صحيح';
                  }
                  if (price <= 0) {
                    return 'السعر يجب أن يكون أكبر من صفر';
                  }
                  return null;
                },
              ),
              _buildTextField(
                _mileageController,
                'الكيلومتر',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك أدخل الكيلومتر';
                  }
                  final km = int.tryParse(value);
                  if (km == null) {
                    return 'من فضلك أدخل رقم صحيح';
                  }
                  if (km < 0) {
                    return 'الكيلومتر لا يمكن أن يكون أقل من صفر';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      Step(
        title: const Text('المواصفات'),
        isActive: _currentStep >= 1,
        state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        content: Form(
          key: _step2Key,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildDropdown<String>(
                label: 'نوع الفتيس',
                value: _selectedGearType,
                items: _gearTypes,
                onChanged: (v) => setState(() => _selectedGearType = v),
              ),
              const SizedBox(height: 12),
              _buildDropdown<String>(
                label: 'نوع الوقود',
                value: _selectedFuelType,
                items: _fuelTypes,
                onChanged: (v) => setState(() => _selectedFuelType = v),
              ),
              const SizedBox(height: 12),
              _buildDropdown<String>(
                label: 'الحالة',
                value: _selectedCondition,
                items: _conditions,
                onChanged: (v) => setState(() => _selectedCondition = v),
              ),
              const SizedBox(height: 16),
              _buildTextField(
                _descriptionController,
                'الوصف',
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'من فضلك أدخل وصف للعربية';
                  }
                  if (value.trim().length < 10) {
                    return 'الوصف يجب أن يكون أكثر من 10 حروف';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('مفعل (ظاهر للمستخدم)'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
            ],
          ),
        ),
      ),
      Step(
        title: const Text('الصور'),
        isActive: _currentStep >= 2,
        state: _currentStep == 2 ? StepState.indexed : StepState.disabled,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'صور العربية',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('إضافة صور'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_images.isNotEmpty)
              SizedBox(
                height: 100,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final path = _images[index];
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: _buildPreviewImage(path),
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: InkWell(
                            onTap: () => _removeImage(index),
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black54,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              )
            else
              Container(
                height: 80,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F1F),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'لم يتم اختيار صور بعد',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              isEdit
                  ? 'راجع البيانات ثم اضغط حفظ التعديلات'
                  : 'راجع البيانات ثم اضغط إضافة العربية',
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingCar != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'تعديل عربية' : 'إضافة عربية'),
      ),
      body: BlocListener<AdminCarCubit, AdminCarState>(
        listener: (context, state) {
          if (state is AdminCarError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _isSaving ? null : _onStepContinue,
          onStepCancel: _isSaving ? null : _onStepCancel,
          type: StepperType.vertical,
          steps: _buildSteps(isEdit),
          controlsBuilder: (context, details) {
            final isLast = _currentStep == 2;
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _onStepContinue,
                      child: _isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              isLast
                                  ? (isEdit ? 'حفظ التعديلات' : 'إضافة العربية')
                                  : 'التالي',
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: _isSaving ? null : _onStepCancel,
                      child: const Text('السابق'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ---------- Widgets helpers ----------
  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return 'من فضلك أدخل $label';
              }
              return null;
            },
      ),
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items
          .map(
            (e) => DropdownMenuItem<T>(
              value: e,
              child: Text(e.toString()),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildPreviewImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(path, fit: BoxFit.cover);
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
    );
  }
}

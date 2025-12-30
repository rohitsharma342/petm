import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';

class PetProfileScreen extends StatefulWidget {
  final Pet? pet;

  const PetProfileScreen({Key? key, this.pet}) : super(key: key);

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _ageController = TextEditingController();
  final _dataService = DataService();
  
  String _selectedSpecies = 'Dog';
  String _avatarUrl = '';
  bool _isLoading = false;
  bool _isEditing = false;

  final List<String> _defaultAvatars = [
    'https://images.unsplash.com/photo-1552053831-71594a27632d?w=200',
    'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=200',
    'https://images.unsplash.com/photo-1518717758536-85ae29035b6d?w=200',
    'https://images.unsplash.com/photo-1574158622682-e40e69881006?w=200',
    'https://images.unsplash.com/photo-1583337130417-3346a1be7dee?w=200',
    'https://images.unsplash.com/photo-1601758228041-f3b2795255f1?w=200',
    'https://images.unsplash.com/photo-1425082661705-1834bfd09dca?w=200',
    'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?w=200',
  ];

  @override
  void initState() {
    super.initState();
    _isEditing = widget.pet != null;
    
    if (widget.pet != null) {
      _populateFields();
    } else {
      _avatarUrl = _defaultAvatars.first;
    }
  }

  void _populateFields() {
    final pet = widget.pet!;
    _nameController.text = pet.name;
    _breedController.text = pet.breed;
    _ageController.text = pet.age.toString();
    _selectedSpecies = pet.species;
    _avatarUrl = pet.avatarUrl.isNotEmpty ? pet.avatarUrl : _defaultAvatars.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _savePet() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final pet = Pet(
        id: widget.pet?.id ?? '',
        name: _nameController.text.trim(),
        species: _selectedSpecies,
        breed: _breedController.text.trim(),
        age: int.parse(_ageController.text),
        avatarUrl: _avatarUrl,
        createdAt: widget.pet?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (_isEditing) {
        await _dataService.updatePet(pet);
      } else {
        await _dataService.addPet(pet);
      }

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save pet: ${e.toString()}'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deletePet() async {
    if (widget.pet == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Pet'),
        content: Text(
          'Are you sure you want to delete ${widget.pet!.name}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppConstants.errorColor,
            ),
            child: Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _dataService.deletePet(widget.pet!.id);
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete pet: ${e.toString()}'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        height: 300,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Avatar',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _defaultAvatars.length,
                itemBuilder: (context, index) {
                  final avatarUrl = _defaultAvatars[index];
                  final isSelected = _avatarUrl == avatarUrl;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _avatarUrl = avatarUrl;
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(
                                color: AppConstants.primaryColor,
                                width: 3,
                              )
                            : null,
                      ),
                      child: ClipOval(
                        child: Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppConstants.primaryColor.withOpacity(0.1),
                              child: Icon(
                                Icons.pets,
                                color: AppConstants.primaryColor,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Pet' : 'Add Pet'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline),
              onPressed: _isLoading ? null : _deletePet,
              color: AppConstants.errorColor,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppConstants.paddingMedium),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildAvatarSection(),
              SizedBox(height: 32),
              _buildPetDetailsForm(),
              SizedBox(height: 32),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _showAvatarPicker,
            child: Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _avatarUrl.isNotEmpty
                        ? Image.network(
                            _avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppConstants.primaryColor.withOpacity(0.1),
                                child: Icon(
                                  Icons.pets,
                                  size: 60,
                                  color: AppConstants.primaryColor,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: AppConstants.primaryColor.withOpacity(0.1),
                            child: Icon(
                              Icons.pets,
                              size: 60,
                              color: AppConstants.primaryColor,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppConstants.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.edit,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap to change avatar',
            style: TextStyle(
              color: AppConstants.subtitleColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPetDetailsForm() {
    return Column(
      children: [
        TextFormField(
          controller: _nameController,
          validator: Validators.validatePetName,
          decoration: InputDecoration(
            labelText: 'Pet Name',
            prefixIcon: Icon(Icons.pets),
          ),
        ),
        SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedSpecies,
          onChanged: (value) {
            setState(() {
              _selectedSpecies = value!;
            });
          },
          decoration: InputDecoration(
            labelText: 'Species',
            prefixIcon: Icon(Icons.category),
          ),
          items: AppConstants.petSpecies.map((species) {
            return DropdownMenuItem(
              value: species,
              child: Text(species),
            );
          }).toList(),
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _breedController,
          validator: (value) => Validators.validateRequired(value, 'Breed'),
          decoration: InputDecoration(
            labelText: 'Breed',
            prefixIcon: Icon(Icons.info_outline),
          ),
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _ageController,
          validator: Validators.validateAge,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Age (years)',
            prefixIcon: Icon(Icons.cake),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        CustomButton(
          text: _isEditing ? 'Save Changes' : 'Add Pet',
          onPressed: _isLoading ? null : _savePet,
          isLoading: _isLoading,
          width: double.infinity,
        ),
        SizedBox(height: 12),
        CustomButton(
          text: 'Cancel',
          isOutlined: true,
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          width: double.infinity,
        ),
      ],
    );
  }
}
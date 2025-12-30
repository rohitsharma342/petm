import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../models/pet.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';

class TaskCreationScreen extends StatefulWidget {
  final Task? task;

  const TaskCreationScreen({Key? key, this.task}) : super(key: key);

  @override
  State<TaskCreationScreen> createState() => _TaskCreationScreenState();
}

class _TaskCreationScreenState extends State<TaskCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  final _dataService = DataService();
  
  String _selectedType = AppConstants.taskTypes.first;
  String _selectedPetId = '';
  String _repeatFrequency = AppConstants.repeatFrequencies.first;
  DateTime _scheduledTime = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  List<Pet> _pets = [];
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadPets();
    _isEditing = widget.task != null;
    
    if (widget.task != null) {
      _populateFields();
    }
  }

  void _loadPets() {
    setState(() {
      _pets = _dataService.pets;
      if (_pets.isNotEmpty && _selectedPetId.isEmpty) {
        _selectedPetId = _pets.first.id;
      }
    });
  }

  void _populateFields() {
    final task = widget.task!;
    _nameController.text = task.name;
    _notesController.text = task.notes ?? '';
    _selectedType = task.type;
    _selectedPetId = task.petId;
    _repeatFrequency = task.repeatFrequency;
    _scheduledTime = task.scheduledTime;
    _selectedTime = TimeOfDay.fromDateTime(task.scheduledTime);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please add a pet first'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final scheduledDateTime = DateTime(
        _scheduledTime.year,
        _scheduledTime.month,
        _scheduledTime.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final task = Task(
        id: widget.task?.id ?? '',
        petId: _selectedPetId,
        name: _nameController.text.trim(),
        type: _selectedType,
        scheduledTime: scheduledDateTime,
        repeatFrequency: _repeatFrequency,
        isCompleted: widget.task?.isCompleted ?? false,
        completedAt: widget.task?.completedAt,
        createdAt: widget.task?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      if (_isEditing) {
        await _dataService.updateTask(task);
      } else {
        await _dataService.addTask(task);
      }

      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save task: ${e.toString()}'),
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

  Future<void> _deleteTask() async {
    if (widget.task == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Task'),
        content: Text(
          'Are you sure you want to delete this task? This action cannot be undone.',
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
      await _dataService.deleteTask(widget.task!.id);
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete task: ${e.toString()}'),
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

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _scheduledTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _scheduledTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : 'Create Task'),
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(Icons.delete_outline),
              onPressed: _isLoading ? null : _deleteTask,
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
              _buildTaskDetailsForm(),
              SizedBox(height: 24),
              _buildScheduleSection(),
              SizedBox(height: 32),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDetailsForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Task Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppConstants.textColor,
          ),
        ),
        SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          validator: Validators.validateTaskName,
          decoration: InputDecoration(
            labelText: 'Task Name',
            prefixIcon: Icon(Icons.task_alt),
          ),
        ),
        SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedType,
          onChanged: (value) {
            setState(() {
              _selectedType = value!;
            });
          },
          decoration: InputDecoration(
            labelText: 'Task Type',
            prefixIcon: Icon(Icons.category),
          ),
          items: AppConstants.taskTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(type),
            );
          }).toList(),
        ),
        SizedBox(height: 16),
        if (_pets.isNotEmpty)
          DropdownButtonFormField<String>(
            value: _selectedPetId,
            onChanged: (value) {
              setState(() {
                _selectedPetId = value!;
              });
            },
            decoration: InputDecoration(
              labelText: 'Pet',
              prefixIcon: Icon(Icons.pets),
            ),
            items: _pets.map((pet) {
              return DropdownMenuItem(
                value: pet.id,
                child: Text(pet.name),
              );
            }).toList(),
          )
        else
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: AppConstants.errorColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_outlined,
                  color: AppConstants.errorColor,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No pets available. Please add a pet first.',
                    style: TextStyle(
                      color: AppConstants.errorColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: 16),
        TextFormField(
          controller: _notesController,
          decoration: InputDecoration(
            labelText: 'Notes (optional)',
            prefixIcon: Icon(Icons.notes),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildScheduleSection() {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schedule',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppConstants.textColor,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 20),
                      SizedBox(width: 12),
                      Text(
                        dateFormat.format(_scheduledTime),
                        style: TextStyle(
                          fontSize: 16,
                          color: AppConstants.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: _selectTime,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.access_time, size: 20),
                      SizedBox(width: 12),
                      Text(
                        _selectedTime.format(context),
                        style: TextStyle(
                          fontSize: 16,
                          color: AppConstants.textColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _repeatFrequency,
          onChanged: (value) {
            setState(() {
              _repeatFrequency = value!;
            });
          },
          decoration: InputDecoration(
            labelText: 'Repeat',
            prefixIcon: Icon(Icons.repeat),
          ),
          items: AppConstants.repeatFrequencies.map((frequency) {
            return DropdownMenuItem(
              value: frequency,
              child: Text(frequency),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        CustomButton(
          text: _isEditing ? 'Save Changes' : 'Create Task',
          onPressed: _isLoading ? null : _saveTask,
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
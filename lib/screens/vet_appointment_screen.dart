import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../models/pet.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/appointment_card.dart';

class VetAppointmentScreen extends StatefulWidget {
  final Appointment? selectedAppointment;

  const VetAppointmentScreen({Key? key, this.selectedAppointment}) : super(key: key);

  @override
  State<VetAppointmentScreen> createState() => _VetAppointmentScreenState();
}

class _VetAppointmentScreenState extends State<VetAppointmentScreen> {
  final _dataService = DataService();
  List<Appointment> _appointments = [];
  List<Pet> _pets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    
    if (widget.selectedAppointment != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showAppointmentDetails(widget.selectedAppointment!);
      });
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    await Future.delayed(Duration(milliseconds: 300));
    
    setState(() {
      _appointments = _dataService.appointments;
      _pets = _dataService.pets;
      _isLoading = false;
    });
  }

  void _showAppointmentDetails(Appointment appointment) {
    final pet = _dataService.getPetById(appointment.petId);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AppointmentDetailsModal(
        appointment: appointment,
        pet: pet,
        onEdit: () => _editAppointment(appointment),
        onDelete: () => _deleteAppointment(appointment),
      ),
    );
  }

  void _editAppointment(Appointment appointment) {
    Navigator.pop(context);
    _showCreateEditDialog(appointment: appointment);
  }

  Future<void> _deleteAppointment(Appointment appointment) async {
    Navigator.pop(context);
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Appointment'),
        content: Text(
          'Are you sure you want to delete this appointment? This action cannot be undone.',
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

    if (confirmed == true) {
      try {
        await _dataService.deleteAppointment(appointment.id);
        _loadData();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment deleted successfully'),
            backgroundColor: AppConstants.successColor,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete appointment'),
            backgroundColor: AppConstants.errorColor,
          ),
        );
      }
    }
  }

  void _showCreateEditDialog({Appointment? appointment}) {
    showDialog(
      context: context,
      builder: (context) => _CreateEditAppointmentDialog(
        appointment: appointment,
        pets: _pets,
        onSave: (newAppointment) async {
          try {
            if (appointment != null) {
              await _dataService.updateAppointment(newAppointment);
            } else {
              await _dataService.addAppointment(newAppointment);
            }
            _loadData();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  appointment != null
                      ? 'Appointment updated successfully'
                      : 'Appointment created successfully',
                ),
                backgroundColor: AppConstants.successColor,
              ),
            );
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to save appointment'),
                backgroundColor: AppConstants.errorColor,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Vet Appointments'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _appointments.isEmpty
                  ? _buildEmptyState()
                  : _buildAppointmentsList(),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateEditDialog(),
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: AppConstants.subtitleColor,
            ),
            SizedBox(height: 16),
            Text(
              'No Appointments',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppConstants.textColor,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Tap the + button to schedule your first vet appointment',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppConstants.subtitleColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsList() {
    final sortedAppointments = List<Appointment>.from(_appointments)
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    
    return ListView.builder(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: sortedAppointments.length,
      itemBuilder: (context, index) {
        final appointment = sortedAppointments[index];
        final pet = _dataService.getPetById(appointment.petId);
        
        return AppointmentCard(
          appointment: appointment,
          pet: pet,
          onTap: () => _showAppointmentDetails(appointment),
        );
      },
    );
  }
}

class _AppointmentDetailsModal extends StatelessWidget {
  final Appointment appointment;
  final Pet? pet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AppointmentDetailsModal({
    Key? key,
    required this.appointment,
    this.pet,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final timeFormat = DateFormat('HH:mm');
    
    return Container(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  appointment.title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppConstants.textColor,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildDetailRow(Icons.pets, 'Pet', pet?.name ?? 'Unknown Pet'),
          _buildDetailRow(Icons.access_time, 'Time', timeFormat.format(appointment.dateTime)),
          _buildDetailRow(Icons.calendar_today, 'Date', dateFormat.format(appointment.dateTime)),
          _buildDetailRow(Icons.local_hospital, 'Veterinarian', appointment.vetName),
          _buildDetailRow(Icons.location_on, 'Address', appointment.vetAddress),
          if (appointment.notes.isNotEmpty)
            _buildDetailRow(Icons.notes, 'Notes', appointment.notes),
          SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Edit',
                  onPressed: onEdit,
                  isOutlined: true,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  text: 'Delete',
                  onPressed: onDelete,
                  backgroundColor: AppConstants.errorColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: AppConstants.subtitleColor,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppConstants.subtitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppConstants.textColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateEditAppointmentDialog extends StatefulWidget {
  final Appointment? appointment;
  final List<Pet> pets;
  final Function(Appointment) onSave;

  const _CreateEditAppointmentDialog({
    Key? key,
    this.appointment,
    required this.pets,
    required this.onSave,
  }) : super(key: key);

  @override
  State<_CreateEditAppointmentDialog> createState() => _CreateEditAppointmentDialogState();
}

class _CreateEditAppointmentDialogState extends State<_CreateEditAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _vetNameController = TextEditingController();
  final _vetAddressController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedPetId = '';
  DateTime _selectedDate = DateTime.now().add(Duration(days: 1));
  TimeOfDay _selectedTime = TimeOfDay(hour: 9, minute: 0);
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.pets.isNotEmpty) {
      _selectedPetId = widget.pets.first.id;
    }
    
    if (widget.appointment != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final appointment = widget.appointment!;
    _titleController.text = appointment.title;
    _vetNameController.text = appointment.vetName;
    _vetAddressController.text = appointment.vetAddress;
    _notesController.text = appointment.notes;
    _selectedPetId = appointment.petId;
    _selectedDate = appointment.dateTime;
    _selectedTime = TimeOfDay.fromDateTime(appointment.dateTime);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _vetNameController.dispose();
    _vetAddressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final appointment = Appointment(
      id: widget.appointment?.id ?? '',
      petId: _selectedPetId,
      title: _titleController.text.trim(),
      dateTime: dateTime,
      vetName: _vetNameController.text.trim(),
      vetAddress: _vetAddressController.text.trim(),
      notes: _notesController.text.trim(),
      isCompleted: widget.appointment?.isCompleted ?? false,
      createdAt: widget.appointment?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    widget.onSave(appointment);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    
    return Dialog(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.appointment != null ? 'Edit Appointment' : 'New Appointment',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _titleController,
                  validator: (value) => Validators.validateRequired(value, 'Title'),
                  decoration: InputDecoration(
                    labelText: 'Appointment Title',
                    prefixIcon: Icon(Icons.title),
                  ),
                ),
                SizedBox(height: 16),
                if (widget.pets.isNotEmpty)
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
                    items: widget.pets.map((pet) {
                      return DropdownMenuItem(
                        value: pet.id,
                        child: Text(pet.name),
                      );
                    }).toList(),
                  ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selectDate,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Date',
                            prefixIcon: Icon(Icons.calendar_today),
                          ),
                          child: Text(
                            dateFormat.format(_selectedDate),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: _selectTime,
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Time',
                            prefixIcon: Icon(Icons.access_time),
                          ),
                          child: Text(
                            _selectedTime.format(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _vetNameController,
                  validator: (value) => Validators.validateRequired(value, 'Veterinarian name'),
                  decoration: InputDecoration(
                    labelText: 'Veterinarian Name',
                    prefixIcon: Icon(Icons.local_hospital),
                  ),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _vetAddressController,
                  validator: (value) => Validators.validateRequired(value, 'Address'),
                  decoration: InputDecoration(
                    labelText: 'Clinic Address',
                    prefixIcon: Icon(Icons.location_on),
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
                SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        text: 'Cancel',
                        isOutlined: true,
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        text: widget.appointment != null ? 'Save' : 'Create',
                        onPressed: _isLoading ? null : _save,
                        isLoading: _isLoading,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
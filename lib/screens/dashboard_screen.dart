import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../services/data_service.dart';
import '../models/pet.dart';
import '../models/task.dart';
import '../models/appointment.dart';
import '../widgets/pet_avatar.dart';
import '../widgets/task_item.dart';
import '../widgets/appointment_card.dart';
import 'pet_profile_screen.dart';
import 'task_creation_screen.dart';
import 'vet_appointment_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dataService = DataService();
  final _searchController = TextEditingController();
  List<Pet> _pets = [];
  List<Task> _todayTasks = [];
  List<Appointment> _upcomingAppointments = [];
  String _searchQuery = '';
  Pet? _selectedPet;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(Duration(milliseconds: 500));
      
      setState(() {
        _pets = _dataService.pets;
        _todayTasks = _dataService.getTodayTasks();
        _upcomingAppointments = _dataService.getUpcomingAppointments();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Task> get _filteredTasks {
    if (_searchQuery.isEmpty && _selectedPet == null) {
      return _todayTasks;
    }
    
    return _todayTasks.where((task) {
      bool matchesSearch = true;
      bool matchesPet = true;
      
      if (_searchQuery.isNotEmpty) {
        matchesSearch = task.name.toLowerCase().contains(_searchQuery) ||
                       task.type.toLowerCase().contains(_searchQuery);
      }
      
      if (_selectedPet != null) {
        matchesPet = task.petId == _selectedPet!.id;
      }
      
      return matchesSearch && matchesPet;
    }).toList();
  }

  Future<void> _toggleTaskCompletion(String taskId) async {
    try {
      await _dataService.toggleTaskCompletion(taskId);
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update task'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  void _selectPet(Pet? pet) {
    setState(() {
      _selectedPet = pet;
    });
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Logout'),
        content: Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _dataService.logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => LoginScreen()),
                (route) => false,
              );
            },
            child: Text(
              'Logout',
              style: TextStyle(color: AppConstants.errorColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: Text('Dashboard'),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                Icon(Icons.notifications_outlined),
                if (_upcomingAppointments.length > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppConstants.errorColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => VetAppointmentScreen()),
              ).then((_) => _loadData());
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                _logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(AppConstants.paddingMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    SizedBox(height: 24),
                    _buildPetsSection(),
                    SizedBox(height: 24),
                    _buildTasksSection(),
                    SizedBox(height: 24),
                    _buildAppointmentsSection(),
                  ],
                ),
              ),
            ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: 'add_task',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskCreationScreen()),
              ).then((_) => _loadData());
            },
            backgroundColor: AppConstants.accentColor,
            child: Icon(Icons.add_task, color: Colors.white),
          ),
          SizedBox(height: 12),
          FloatingActionButton(
            heroTag: 'add_pet',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PetProfileScreen(),
                ),
              ).then((_) => _loadData());
            },
            child: Icon(Icons.pets),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search pets or tasks',
          prefixIcon: Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildPetsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Pets',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppConstants.textColor,
              ),
            ),
            if (_selectedPet != null)
              TextButton(
                onPressed: () => _selectPet(null),
                child: Text('Show All'),
              ),
          ],
        ),
        SizedBox(height: 12),
        if (_pets.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(
                color: Colors.grey.shade200,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.pets_outlined,
                  size: 48,
                  color: AppConstants.subtitleColor,
                ),
                SizedBox(height: 12),
                Text(
                  'No pets added yet',
                  style: TextStyle(
                    color: AppConstants.subtitleColor,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first pet',
                  style: TextStyle(
                    color: AppConstants.subtitleColor,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _pets.length,
              itemBuilder: (context, index) {
                final pet = _pets[index];
                return PetAvatar(
                  pet: pet,
                  size: 70,
                  isSelected: _selectedPet?.id == pet.id,
                  onTap: () {
                    if (_selectedPet?.id == pet.id) {
                      _selectPet(null);
                    } else {
                      _selectPet(pet);
                    }
                  },
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildTasksSection() {
    final filteredTasks = _filteredTasks;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Tasks',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppConstants.textColor,
          ),
        ),
        SizedBox(height: 12),
        if (filteredTasks.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.task_alt_outlined,
                  size: 48,
                  color: AppConstants.subtitleColor,
                ),
                SizedBox(height: 12),
                Text(
                  _searchQuery.isNotEmpty || _selectedPet != null
                      ? 'No tasks match your filter'
                      : 'No tasks for today',
                  style: TextStyle(
                    color: AppConstants.subtitleColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              final pet = _dataService.getPetById(task.petId);
              return TaskItem(
                task: task,
                pet: pet,
                onToggle: () => _toggleTaskCompletion(task.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskCreationScreen(task: task),
                    ),
                  ).then((_) => _loadData());
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildAppointmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Appointments',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppConstants.textColor,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => VetAppointmentScreen()),
                ).then((_) => _loadData());
              },
              child: Text('View All'),
            ),
          ],
        ),
        SizedBox(height: 12),
        if (_upcomingAppointments.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppConstants.surfaceColor,
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 48,
                  color: AppConstants.subtitleColor,
                ),
                SizedBox(height: 12),
                Text(
                  'No upcoming appointments',
                  style: TextStyle(
                    color: AppConstants.subtitleColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _upcomingAppointments.take(3).length,
            itemBuilder: (context, index) {
              final appointment = _upcomingAppointments[index];
              final pet = _dataService.getPetById(appointment.petId);
              return AppointmentCard(
                appointment: appointment,
                pet: pet,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VetAppointmentScreen(
                        selectedAppointment: appointment,
                      ),
                    ),
                  ).then((_) => _loadData());
                },
              );
            },
          ),
      ],
    );
  }
}
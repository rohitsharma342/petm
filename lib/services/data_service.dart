import '../models/pet.dart';
import '../models/task.dart';
import '../models/appointment.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  List<Pet> _pets = [];
  List<Task> _tasks = [];
  List<Appointment> _appointments = [];
  bool _isAuthenticated = false;

  void initializeMockData() {
    final now = DateTime.now();
    
    _pets = [
      Pet(
        id: '1',
        name: 'Buddy',
        species: 'Dog',
        breed: 'Golden Retriever',
        age: 3,
        avatarUrl: 'https://images.unsplash.com/photo-1552053831-71594a27632d?w=200',
        createdAt: now.subtract(Duration(days: 30)),
        updatedAt: now,
      ),
      Pet(
        id: '2',
        name: 'Luna',
        species: 'Cat',
        breed: 'Persian',
        age: 2,
        avatarUrl: 'https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=200',
        createdAt: now.subtract(Duration(days: 15)),
        updatedAt: now,
      ),
      Pet(
        id: '3',
        name: 'Charlie',
        species: 'Dog',
        breed: 'Labrador',
        age: 5,
        avatarUrl: 'https://images.unsplash.com/photo-1518717758536-85ae29035b6d?w=200',
        createdAt: now.subtract(Duration(days: 60)),
        updatedAt: now,
      ),
    ];

    _tasks = [
      Task(
        id: '1',
        petId: '1',
        name: 'Morning Walk',
        type: 'Walking',
        scheduledTime: DateTime(now.year, now.month, now.day, 7, 0),
        repeatFrequency: 'Daily',
        isCompleted: false,
        createdAt: now.subtract(Duration(days: 5)),
        updatedAt: now,
        notes: 'Take Buddy for a 30-minute walk',
      ),
      Task(
        id: '2',
        petId: '1',
        name: 'Feed Breakfast',
        type: 'Feeding',
        scheduledTime: DateTime(now.year, now.month, now.day, 8, 0),
        repeatFrequency: 'Daily',
        isCompleted: true,
        completedAt: DateTime(now.year, now.month, now.day, 8, 15),
        createdAt: now.subtract(Duration(days: 5)),
        updatedAt: now,
      ),
      Task(
        id: '3',
        petId: '2',
        name: 'Brush Fur',
        type: 'Grooming',
        scheduledTime: DateTime(now.year, now.month, now.day, 18, 0),
        repeatFrequency: 'Daily',
        isCompleted: false,
        createdAt: now.subtract(Duration(days: 3)),
        updatedAt: now,
      ),
      Task(
        id: '4',
        petId: '2',
        name: 'Evening Feed',
        type: 'Feeding',
        scheduledTime: DateTime(now.year, now.month, now.day, 19, 0),
        repeatFrequency: 'Daily',
        isCompleted: false,
        createdAt: now.subtract(Duration(days: 2)),
        updatedAt: now,
      ),
      Task(
        id: '5',
        petId: '3',
        name: 'Training Session',
        type: 'Training',
        scheduledTime: DateTime(now.year, now.month, now.day, 16, 0),
        repeatFrequency: 'Weekly',
        isCompleted: false,
        createdAt: now.subtract(Duration(days: 1)),
        updatedAt: now,
        notes: 'Practice sit and stay commands',
      ),
    ];

    _appointments = [
      Appointment(
        id: '1',
        petId: '1',
        title: 'Annual Checkup',
        dateTime: now.add(Duration(days: 7, hours: 10)),
        vetName: 'Dr. Sarah Wilson',
        vetAddress: '123 Pet Care Street, Pet City',
        notes: 'Annual vaccination and health checkup',
        createdAt: now.subtract(Duration(days: 14)),
        updatedAt: now,
      ),
      Appointment(
        id: '2',
        petId: '2',
        title: 'Dental Cleaning',
        dateTime: now.add(Duration(days: 3, hours: 14)),
        vetName: 'Dr. Michael Brown',
        vetAddress: '456 Animal Hospital Ave, Pet City',
        notes: 'Routine dental cleaning and checkup',
        createdAt: now.subtract(Duration(days: 7)),
        updatedAt: now,
      ),
      Appointment(
        id: '3',
        petId: '1',
        title: 'Follow-up Visit',
        dateTime: now.add(Duration(days: 14, hours: 9)),
        vetName: 'Dr. Sarah Wilson',
        vetAddress: '123 Pet Care Street, Pet City',
        notes: 'Follow-up on previous treatment',
        createdAt: now.subtract(Duration(days: 2)),
        updatedAt: now,
      ),
    ];
  }

  bool get isAuthenticated => _isAuthenticated;
  List<Pet> get pets => List.unmodifiable(_pets);
  List<Task> get tasks => List.unmodifiable(_tasks);
  List<Appointment> get appointments => List.unmodifiable(_appointments);

  Future<bool> login(String email, String password) async {
    await Future.delayed(Duration(milliseconds: 800));
    
    if (email == 'demo@petm.com' && password == 'password') {
      _isAuthenticated = true;
      initializeMockData();
      return true;
    }
    return false;
  }

  void logout() {
    _isAuthenticated = false;
    _pets.clear();
    _tasks.clear();
    _appointments.clear();
  }

  Future<Pet> addPet(Pet pet) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newPet = pet.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _pets.add(newPet);
    return newPet;
  }

  Future<Pet> updatePet(Pet pet) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index != -1) {
      final updatedPet = pet.copyWith(updatedAt: DateTime.now());
      _pets[index] = updatedPet;
      return updatedPet;
    }
    throw Exception('Pet not found');
  }

  Future<void> deletePet(String petId) async {
    await Future.delayed(Duration(milliseconds: 300));
    _pets.removeWhere((pet) => pet.id == petId);
    _tasks.removeWhere((task) => task.petId == petId);
    _appointments.removeWhere((appointment) => appointment.petId == petId);
  }

  Future<Task> addTask(Task task) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newTask = task.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _tasks.add(newTask);
    return newTask;
  }

  Future<Task> updateTask(Task task) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      final updatedTask = task.copyWith(updatedAt: DateTime.now());
      _tasks[index] = updatedTask;
      return updatedTask;
    }
    throw Exception('Task not found');
  }

  Future<Task> toggleTaskCompletion(String taskId) async {
    await Future.delayed(Duration(milliseconds: 200));
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _tasks[index];
      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        completedAt: !task.isCompleted ? DateTime.now() : null,
        updatedAt: DateTime.now(),
      );
      _tasks[index] = updatedTask;
      return updatedTask;
    }
    throw Exception('Task not found');
  }

  Future<void> deleteTask(String taskId) async {
    await Future.delayed(Duration(milliseconds: 300));
    _tasks.removeWhere((task) => task.id == taskId);
  }

  Future<Appointment> addAppointment(Appointment appointment) async {
    await Future.delayed(Duration(milliseconds: 300));
    final newAppointment = appointment.copyWith(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _appointments.add(newAppointment);
    return newAppointment;
  }

  Future<Appointment> updateAppointment(Appointment appointment) async {
    await Future.delayed(Duration(milliseconds: 300));
    final index = _appointments.indexWhere((a) => a.id == appointment.id);
    if (index != -1) {
      final updatedAppointment = appointment.copyWith(updatedAt: DateTime.now());
      _appointments[index] = updatedAppointment;
      return updatedAppointment;
    }
    throw Exception('Appointment not found');
  }

  Future<void> deleteAppointment(String appointmentId) async {
    await Future.delayed(Duration(milliseconds: 300));
    _appointments.removeWhere((appointment) => appointment.id == appointmentId);
  }

  List<Task> getTasksForPet(String petId) {
    return _tasks.where((task) => task.petId == petId).toList();
  }

  List<Appointment> getAppointmentsForPet(String petId) {
    return _appointments.where((appointment) => appointment.petId == petId).toList();
  }

  List<Task> getTodayTasks() {
    final today = DateTime.now();
    return _tasks.where((task) {
      return task.scheduledTime.year == today.year &&
             task.scheduledTime.month == today.month &&
             task.scheduledTime.day == today.day;
    }).toList();
  }

  List<Appointment> getUpcomingAppointments() {
    final now = DateTime.now();
    return _appointments.where((appointment) {
      return appointment.dateTime.isAfter(now) && !appointment.isCompleted;
    }).toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Pet? getPetById(String petId) {
    try {
      return _pets.firstWhere((pet) => pet.id == petId);
    } catch (e) {
      return null;
    }
  }
}
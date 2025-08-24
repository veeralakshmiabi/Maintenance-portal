
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/plant.dart';
import '../models/notification.dart' as notification_model;
import '../models/work_order.dart';

class ApiService {
  // Base URL for the backend API
  final String baseUrl = 'http://localhost:8000';
  
  // Connect to the backend API for login
  Future<Map<String, dynamic>> login(String employeeId, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'MAIN_ENGINEER': employeeId,
          'PASSWORD': password,
        }),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        // Handle error responses
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'status': errorData['message'] ?? 'Login failed',
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
    } catch (e) {
      // Handle exceptions
      return {
        'success': false,
        'status': 'Connection error: ${e.toString()}',
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  Future<PlantListResponse> getPlantList(String mainEngineer) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/plantlist'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'engineer': mainEngineer,
        }),
      );
      
      if (response.statusCode == 200) {
        return PlantListResponse.fromJson(jsonDecode(response.body));
      } else {
        // Handle error responses
        return PlantListResponse(
          success: false,
          engineer: mainEngineer,
          count: 0,
          plants: [],
          timestamp: DateTime.now().toIso8601String(),
        );
      }
    } catch (e) {
      // Handle exceptions
      return PlantListResponse(
        success: false,
        engineer: mainEngineer,
        count: 0,
        plants: [],
        timestamp: DateTime.now().toIso8601String(),
      );
    }
  }

  Future<PlantDetailsResponse> getPlantDetails(String werks) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/plantdetails'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'plant': werks,
        }),
      );
      
      if (response.statusCode == 200) {
        return PlantDetailsResponse.fromJson(jsonDecode(response.body));
      } else {
        // Handle error responses
        return PlantDetailsResponse(
          success: false,
          plant: werks,
          count: 0,
          plants: [],
          timestamp: DateTime.now().toIso8601String(),
        );
      }
    } catch (e) {
      // Handle exceptions
      return PlantDetailsResponse(
        success: false,
        plant: werks,
        count: 0,
        plants: [],
        timestamp: DateTime.now().toIso8601String(),
      );
    }
  }

Future<notification_model.NotificationResponse> getNotifications(String iwerk) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/notifications'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'plant': iwerk}),
    );
    
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return notification_model.NotificationResponse.fromJson(jsonResponse);
    } else {
      print('Error response: ${response.statusCode}, ${response.body}');
      return notification_model.NotificationResponse(
        success: false,
        plant: iwerk,
        count: 0,
        notifications: [],
        timestamp: DateTime.now().toIso8601String(),
      );
    }
  } catch (e) {
    print('Exception in getNotifications: $e');
    return notification_model.NotificationResponse(
      success: false,
      plant: iwerk,
      count: 0,
      notifications: [],
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}

  Future<WorkOrderResponse> getWorkOrders(String plant, String employeeId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/workorder'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'plant': plant,
        }),
      );
      
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return WorkOrderResponse.fromJson({
          'success': jsonResponse['success'],
          'plant': jsonResponse['plant'],
          'count': jsonResponse['count'],
          'workOrders': jsonResponse['notifications'], // Matching backend response field
        });
      } else {
        return WorkOrderResponse(
          success: false,
          plant: plant,
          count: 0,
          workOrders: [],
        );
      }
    } catch (e) {
      return WorkOrderResponse(
        success: false,
        plant: plant,
        count: 0,
        workOrders: [],
      );
    }
  }
}
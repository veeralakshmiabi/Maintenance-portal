class Notification {
  final String qmnum;
  final String iwerk;
  final String iloan;
  final String equnr;
  final String ingrp;
  final String ausvn;
  final String qmart;
  final String auztv;
  final String artpr;
  final String qmtxt;
  final String priok;
  final String qmdab;

  // Additional properties needed for UI
  String get notificationNumber => qmnum;
  String get description => qmtxt;
  String get equipmentId => equnr.replaceAll('OR00000', '');
  String get equipmentDescription => 'Equipment $equipmentId';
  String get eqktx => 'Equipment $equipmentId';
  String get functionalLocation => iloan;
  String get funcloc => iloan;
  String get createdOn => qmdab;
  String get createdBy => 'System';
  String get notificationType => qmart;
  String get priority => priok;
  String get plant => iwerk;
  String get workCenter => ingrp;
  String get damageCode => '001';
  String get damageDescription => 'Equipment Damage';
  String get causeCode => '002';
  String get causeDescription => 'Wear and Tear';
  String get status => 'Outstanding';
  String get longText => 'Detailed description for notification $qmnum: $qmtxt\n\nThis equipment requires immediate attention due to $damageDescription. The cause appears to be $causeDescription. Please inspect and repair as soon as possible.';

  Notification({
    required this.qmnum,
    required this.iwerk,
    required this.iloan,
    required this.equnr,
    required this.ingrp,
    required this.ausvn,
    required this.qmart,
    required this.auztv,
    required this.artpr,
    required this.qmtxt,
    required this.priok,
    required this.qmdab,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      qmnum: json['qmnum'] ?? '',
      iwerk: json['iwerk'] ?? '',
      iloan: json['iloan'] ?? '',
      equnr: json['equnr'] ?? '',
      ingrp: json['ingrp'] ?? '',
      ausvn: json['ausvn'] ?? '',
      qmart: json['qmart'] ?? '',
      auztv: json['auztv'] ?? '',
      artpr: json['artpr'] ?? '',
      qmtxt: json['qmtxt'] ?? '',
      priok: json['priok'] ?? '',
      qmdab: json['qmdab'] ?? '',
    );
  }

  // Helper method to determine priority level
  String get priorityLevel {
    if (priok == 'H' || priok == '1') return 'High';
    if (priok == 'M' || priok == '2') return 'Medium';
    if (priok == 'L' || priok == '3') return 'Low';
    return 'Normal';
  }

  // Helper method to get color based on priority
  int get priorityColor {
    if (priok == 'H' || priok == '1') return 0xFFE53935; // Red
    if (priok == 'M' || priok == '2') return 0xFFFFA726; // Orange
    if (priok == 'L' || priok == '3') return 0xFF43A047; // Green
    return 0xFF42A5F5; // Blue for normal
  }
}

class NotificationResponse {
  final bool success;
  final String plant;
  final int count;
  final List<Notification> notifications;
  final String timestamp;

  NotificationResponse({
    required this.success,
    required this.plant,
    required this.count,
    required this.notifications,
    required this.timestamp,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      success: json['success'] ?? false,
      plant: json['plant'] ?? '',
      count: json['count'] ?? 0,
      notifications: (json['notifications'] as List<dynamic>?)
              ?.map((notification) => Notification.fromJson(notification))
              .toList() ?? [],
      timestamp: json['timestamp'] ?? DateTime.now().toIso8601String(),
    );
  }
}
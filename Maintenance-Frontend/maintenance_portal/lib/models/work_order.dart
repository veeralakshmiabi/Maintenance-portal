class WorkOrder {
  final String aufnr;
  final String auart;
  final String ktext;
  final String autyp;
  final String bukrs;
  final String sowrk;
  final String werks;
  final String kappl;
  final String kalsm;
  final String vaplz;
  final String kostl;
  final String erdat;
  final String objnr;
  final String kokrs;
  
  // Additional properties needed for UI
  String get orderNumber => aufnr;
  String get description => ktext;
  String get equipmentId => objnr.replaceAll('OR00000', '');
  String get equipmentDescription => 'Equipment $equipmentId';
  String get functionalLocation => sowrk;
  String get createdOn => erdat;
  String get createdBy => 'System';
  String get dueDate => erdat; // Using creation date as due date for mock
  String get priority => autyp == '30' ? 'Medium' : 'High';
  String get orderType => auart;
  String get status => _getStatus();
  String get longText => 'Detailed description for work order $aufnr: $ktext';
  List<Map<String, String>> get operations => _getOperations();
  
  WorkOrder({
    required this.aufnr,
    required this.auart,
    required this.ktext,
    required this.autyp,
    required this.bukrs,
    required this.sowrk,
    required this.werks,
    required this.kappl,
    required this.kalsm,
    required this.vaplz,
    required this.kostl,
    required this.erdat,
    required this.objnr,
    required this.kokrs,
  });
  
  String _getStatus() {
    // Mock status based on order number for demonstration
    final lastDigit = int.tryParse(aufnr.substring(aufnr.length - 1)) ?? 0;
    if (lastDigit < 3) return 'Open';
    if (lastDigit < 7) return 'In Progress';
    return 'Completed';
  }
  
  List<Map<String, String>> _getOperations() {
    // Mock operations for demonstration
    return [
      {
        'description': 'Inspection',
        'workCenter': 'MAINT-$werks',
        'duration': '2 hours',
        'status': 'Completed',
        'notes': 'Initial inspection completed'
      },
      {
        'description': 'Repair',
        'workCenter': 'MAINT-$werks',
        'duration': '4 hours',
        'status': status == 'Completed' ? 'Completed' : (status == 'In Progress' ? 'In Progress' : 'Pending'),
        'notes': ''
      },
      {
        'description': 'Testing',
        'workCenter': 'MAINT-$werks',
        'duration': '1 hour',
        'status': status == 'Completed' ? 'Completed' : 'Pending',
        'notes': ''
      }
    ];
  }

  factory WorkOrder.fromJson(Map<String, dynamic> json) {
    return WorkOrder(
      aufnr: json['aufnr'] ?? '',
      auart: json['auart'] ?? '',
      ktext: json['ktext'] ?? '',
      autyp: json['autyp'] ?? '',
      bukrs: json['bukrs'] ?? '',
      sowrk: json['sowrk'] ?? '',
      werks: json['werks'] ?? '',
      kappl: json['kappl'] ?? '',
      kalsm: json['kalsm'] ?? '',
      vaplz: json['vaplz'] ?? '',
      kostl: json['kostl'] ?? '',
      erdat: json['erdat'] ?? '',
      objnr: json['objnr'] ?? '',
      kokrs: json['kokrs'] ?? '',
    );
  }
}

class WorkOrderResponse {
  final bool success;
  final String plant;
  final int count;
  final List<WorkOrder> workOrders;

  WorkOrderResponse({
    required this.success,
    required this.plant,
    required this.count,
    required this.workOrders,
  });

  factory WorkOrderResponse.fromJson(Map<String, dynamic> json) {
    return WorkOrderResponse(
      success: json['success'] ?? false,
      plant: json['plant'] ?? '',
      count: json['count'] ?? 0,
      workOrders: (json['workOrders'] as List<dynamic>?)
              ?.map((workOrder) => WorkOrder.fromJson(workOrder))
              .toList() ?? [],
    );
  }
}
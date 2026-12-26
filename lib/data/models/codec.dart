import '../../domain/entities/entities.dart';

typedef Json = Map<String, dynamic>;

class Codec {
  static UserProfile user(String id, Json j) => UserProfile(
    id: id,
    name: j['name'],
    email: j['email'],
    role: UserRole.values.byName(j['role']),
    administrationId: j['administrationId'],
    phone: j['phone'] ?? '',
  );
  static Json userMap(UserProfile u) => {
    'name': u.name,
    'email': u.email,
    'role': u.role.name,
    'administrationId': u.administrationId,
    'phone': u.phone,
  };
  static Administration administration(String id, Json j) => Administration(
    id: id,
    name: j['name'],
    address: j['address'],
    hours: j['hours'],
  );
  static AdministrativeService service(String id, Json j) =>
      AdministrativeService(
        id: id,
        name: j['name'],
        category: j['category'],
        description: j['description'],
        administrationId: j['administrationId'],
        documents: List<String>.from(j['documents']),
        duration: j['duration'],
        icon: j['icon'],
        active: j['active'],
      );
  static Json serviceMap(AdministrativeService s) => {
    'name': s.name,
    'category': s.category,
    'description': s.description,
    'administrationId': s.administrationId,
    'documents': s.documents,
    'duration': s.duration,
    'icon': s.icon,
    'active': s.active,
  };
  static TimeSlot slot(String id, Json j) => TimeSlot(
    id: id,
    serviceId: j['serviceId'],
    administrationId: j['administrationId'],
    start: date(j['start']),
    capacity: j['capacity'],
    bookedCount: j['bookedCount'],
    active: j['active'],
  );
  static Json slotMap(TimeSlot s) => {
    'serviceId': s.serviceId,
    'administrationId': s.administrationId,
    'start': s.start.toUtc().millisecondsSinceEpoch,
    'capacity': s.capacity,
    'bookedCount': s.bookedCount,
    'active': s.active,
    'lockId': (s.start.toUtc().millisecondsSinceEpoch ~/ 1800000).toString(),
    'lastAppointmentId': '',
  };
  static DateTime date(dynamic v) =>
      DateTime.fromMillisecondsSinceEpoch(v as int, isUtc: true);
  static Appointment appointment(String id, Json j) => Appointment(
    id: id,
    reference: j['reference'],
    userId: j['userId'],
    serviceId: j['serviceId'],
    administrationId: j['administrationId'],
    slotId: j['slotId'],
    start: date(j['start']),
    status: AppointmentStatus.values.byName(j['status']),
    qrRef: j['qrRef'],
    createdAt: date(j['createdAt']),
    updatedAt: date(j['updatedAt']),
  );
  static Json appointmentMap(Appointment a) => {
    'reference': a.reference,
    'userId': a.userId,
    'serviceId': a.serviceId,
    'administrationId': a.administrationId,
    'slotId': a.slotId,
    'start': a.start.millisecondsSinceEpoch,
    'status': a.status.name,
    'qrRef': a.qrRef,
    'createdAt': a.createdAt.millisecondsSinceEpoch,
    'updatedAt': a.updatedAt.millisecondsSinceEpoch,
    'lockId': (a.start.millisecondsSinceEpoch ~/ 1800000).toString(),
  };
  static InboxNotification notification(String id, Json j) => InboxNotification(
    id: id,
    userId: j['userId'],
    title: j['title'],
    body: j['body'],
    createdAt: date(j['createdAt']),
  );
}

enum UserRole { citizen, agent }

enum AppointmentStatus { confirmed, cancelled, completed, expired }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.role = UserRole.citizen,
    this.administrationId,
    this.phone = '',
  });
  final String id, name, email, phone;
  final UserRole role;
  final String? administrationId;
  bool get isAgent => role == UserRole.agent;
}

class Administration {
  const Administration({
    required this.id,
    required this.name,
    required this.address,
    required this.hours,
  });
  final String id, name, address, hours;
}

class Category {
  const Category(this.id, this.name);
  final String id, name;
}

class AdministrativeService {
  const AdministrativeService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.administrationId,
    required this.documents,
    required this.duration,
    required this.icon,
    this.active = true,
  });
  final String id, name, category, description, administrationId, icon;
  final List<String> documents;
  final int duration;
  final bool active;
}

class TimeSlot {
  const TimeSlot({
    required this.id,
    required this.serviceId,
    required this.administrationId,
    required this.start,
    required this.capacity,
    this.bookedCount = 0,
    this.active = true,
  });
  final String id, serviceId, administrationId;
  final DateTime start;
  final int capacity, bookedCount;
  final bool active;
  DateTime get end => start.add(const Duration(minutes: 30));
  bool availableAt(DateTime now) =>
      active && start.isAfter(now) && bookedCount < capacity;
}

class Appointment {
  const Appointment({
    required this.id,
    required this.reference,
    required this.userId,
    required this.serviceId,
    required this.administrationId,
    required this.slotId,
    required this.start,
    required this.status,
    required this.qrRef,
    required this.createdAt,
    required this.updatedAt,
  });
  final String id,
      reference,
      userId,
      serviceId,
      administrationId,
      slotId,
      qrRef;
  final DateTime start, createdAt, updatedAt;
  final AppointmentStatus status;
  AppointmentStatus effectiveStatus(DateTime now) =>
      status == AppointmentStatus.confirmed &&
          start.add(const Duration(minutes: 30)).isBefore(now)
      ? AppointmentStatus.expired
      : status;
}

class InboxNotification {
  const InboxNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
  });
  final String id, userId, title, body;
  final DateTime createdAt;
}

class Catalogue {
  const Catalogue(
    this.administrations,
    this.categories,
    this.services,
    this.slots,
  );
  final List<Administration> administrations;
  final List<Category> categories;
  final List<AdministrativeService> services;
  final List<TimeSlot> slots;
}

import '../../core/errors/app_exception.dart';
import '../entities/entities.dart';

class BookingPolicy {
  static void citizen(UserProfile user) {
    if (user.isAgent) {
      throw const AppException('Cette action est réservée aux citoyens.');
    }
  }

  static void agent(UserProfile user, String administration) {
    if (!user.isAgent || user.administrationId != administration) {
      throw const AppException(
        'Vous ne pouvez pas intervenir dans cette administration.',
      );
    }
  }

  static void available(TimeSlot slot, DateTime now) {
    if (!slot.availableAt(now)) {
      throw const AppException(
        'Ce créneau est passé, fermé ou complet. Choisissez-en un autre.',
      );
    }
  }

  static void change(UserProfile user, Appointment a, DateTime now) {
    citizen(user);
    if (a.userId != user.id) {
      throw const AppException('Ce rendez-vous ne vous appartient pas.');
    }
    if (a.status != AppointmentStatus.confirmed) {
      throw const AppException('Ce rendez-vous ne peut plus être modifié.');
    }
    if (!a.start.isAfter(now.add(const Duration(hours: 2)))) {
      throw const AppException(
        'Annulation et déplacement possibles jusqu’à 2 heures avant le rendez-vous.',
      );
    }
  }

  static void validate(UserProfile user, Appointment a, DateTime now) {
    agent(user, a.administrationId);
    if (a.status != AppointmentStatus.confirmed) {
      throw const AppException('QR annulé, expiré ou déjà utilisé.');
    }
    // Validation uniquement dans la fenêtre du créneau : évite les validations anticipées.
    if (now.isBefore(a.start) ||
        !now.isBefore(a.start.add(const Duration(minutes: 30)))) {
      throw const AppException(
        'Validation autorisée uniquement pendant le créneau de 30 minutes.',
      );
    }
  }

  static void slot(TimeSlot slot) {
    if (slot.start.toUtc().millisecondsSinceEpoch % 1800000 != 0 ||
        slot.capacity < 1 ||
        slot.capacity > 50 ||
        slot.capacity < slot.bookedCount) {
      throw const AppException(
        'Créneau de 30 minutes aligné sur :00 ou :30 ; capacité entre 1 et 50, supérieure aux réservations.',
      );
    }
  }
}

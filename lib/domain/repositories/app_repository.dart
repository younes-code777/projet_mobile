import '../entities/entities.dart';

abstract interface class AppRepository {
  Future<UserProfile?> restoreSession();
  Future<UserProfile> signIn(String email, String password);
  Future<UserProfile> demoSignIn({required bool agent});
  Future<UserProfile> register(String name, String email, String password);
  Future<void> resetPassword(String email);
  Future<void> signOut();
  Future<UserProfile> updateProfile(
    UserProfile user,
    String name,
    String phone,
  );
  Future<Catalogue> catalogue();
  Future<List<Appointment>> appointments(UserProfile user);
  Future<List<InboxNotification>> notifications(UserProfile user);
  Future<Appointment> book(UserProfile user, TimeSlot slot);
  Future<void> cancel(UserProfile user, Appointment appointment);
  Future<Appointment> reschedule(
    UserProfile user,
    Appointment appointment,
    TimeSlot slot,
  );
  Future<Appointment> verifyQr(
    UserProfile user,
    String qr, {
    bool complete = false,
  });
  Future<void> saveSlot(UserProfile agent, TimeSlot slot);
  Future<void> saveService(UserProfile agent, AdministrativeService service);
}

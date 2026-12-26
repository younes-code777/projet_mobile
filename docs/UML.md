# Diagrammes de conception

Le fichier `uml/use_cases.puml` contient également le diagramme de cas d’utilisation en notation UML PlantUML avec acteurs et frontière du système. Les fichiers Mermaid ci-dessous se rendent directement sur GitHub.

## classes

```mermaid
classDiagram
 class AppRepository {
  <<interface>>
  +catalogue()
  +book(user, slot)
  +cancel(user, appointment)
  +reschedule(user, appointment, slot)
  +verifyQr(agent, qr)
 }
 class LocalRepository {
  -Database db
 }
 class FirebaseRepository {
  -FirebaseAuth auth
  -FirebaseFirestore store
 }
 class BookingPolicy {
  +available(slot, now)
  +change(user, appointment, now)
  +validate(agent, appointment, now)
 }
 class UserProfile {
  +String id
  +UserRole role
  +String administrationId
 }
 class Administration {
  +String id
  +String name
  +String address
  +String hours
 }
 class Category {
  +String id
  +String name
 }
 class AdministrativeService {
  +String id
  +String administrationId
  +List~String~ documents
  +int duration
  +bool active
 }
 class TimeSlot {
  +DateTime start
  +int capacity
  +int bookedCount
  +bool active
 }
 class Appointment {
  +String reference
  +String qrRef
  +AppointmentStatus status
  +DateTime createdAt
  +DateTime updatedAt
 }
 AppRepository <|.. LocalRepository
 AppRepository <|.. FirebaseRepository
 LocalRepository ..> BookingPolicy
 FirebaseRepository ..> BookingPolicy
 Administration "1" --> "0..*" AdministrativeService
 Category "1" --> "0..*" AdministrativeService
 UserProfile "1" --> "0..*" Appointment
 AdministrativeService "1" --> "0..*" TimeSlot
 TimeSlot "1" --> "0..*" Appointment

```

## reservation

```mermaid
sequenceDiagram
 actor C as Citoyen
 participant UI as BookingScreen
 participant R as AppRepository
 participant DB as SQLite ou Firestore
 C->>UI: Choisir date et créneau
 UI->>C: Afficher récapitulatif
 C->>UI: Confirmer
 UI->>R: book(user,slot)
 R->>DB: Début transaction
 R->>DB: Relire créneau et verrou citoyen
 alt Capacité disponible et aucun conflit
 R->>DB: Écrire rendez-vous, compteur, verrou et QR
 DB-->>R: Commit atomique
 R-->>UI: Rendez-vous confirmé
 UI->>C: Afficher QR et programmer rappels
 else Conflit ou créneau passé
 DB-->>R: Refus sans modification
 R-->>UI: Erreur compréhensible
 UI-->>C: Choisir un autre créneau
 end

```

## use_cases

```mermaid
flowchart LR
 C[Citoyen] --> A([S'authentifier])
 C --> B([Consulter catalogue])
 C --> R([Réserver un créneau])
 C --> M([Annuler ou déplacer])
 C --> Q([Présenter confirmation QR])
 C --> P([Modifier profil et paramètres])
 G[Agent attribué] --> A
 G --> D([Consulter planning et statistiques])
 G --> S([Gérer services et créneaux])
 G --> V([Vérifier et valider le QR])
 V --> H([Contrôler administration, date et statut])

```

## validation_qr

```mermaid
sequenceDiagram
 actor A as Agent
 participant UI as ScannerScreen
 participant R as AppRepository
 participant DB as Stockage
 A->>UI: Scanner ou coller référence opaque
 UI->>R: verifyQr(agent,qr)
 R->>DB: Chercher rendez-vous autorisé
 R->>R: Contrôler rôle, administration, horaire, statut
 R-->>UI: Résultat sans consommer
 A->>UI: Valider la présence
 UI->>R: verifyQr(complete:true)
 R->>DB: Transaction, relire statut
 alt Toujours confirmé et dans le créneau
 R->>DB: Passer à effectué
 DB-->>UI: Commit confirmé
 else Déjà utilisé ou non autorisé
 DB-->>UI: Refus
 end

```


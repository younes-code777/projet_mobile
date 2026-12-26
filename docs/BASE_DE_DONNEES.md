# Schéma et contraintes

En SQLite, `documents(collection TEXT,id TEXT,payload TEXT)` possède une clé primaire composée. Le JSON conserve les mêmes champs que Firestore, ce qui permet de partager les conversions. Les transactions garantissent l’écriture atomique. Les préférences de langue/thème utilisent SharedPreferences ; elles ne stockent aucune réservation.

| Collection | Champs principaux et types | Relations |
|---|---|---|
| users | name/email/phone: string, role: citizen ou agent, administrationId: string? | uid Authentication |
| administrations | name, address, hours: string | services.administrationId |
| categories | name: string | services.category |
| services | name/category/description/icon: string, documents: string[], duration: int, active: bool, administrationId: string | administration |
| time_slots | serviceId/administrationId/lockId/lastAppointmentId: string, start: int UTC ms, capacity/bookedCount: int, active: bool | service |
| appointments | reference/userId/serviceId/administrationId/slotId/qrRef/lockId/status: string ; start/createdAt/updatedAt: int UTC ms | citoyen et créneau |
| notifications | userId/title/body: string, createdAt: int UTC ms | citoyen |
| users/{uid}/occupied | appointmentId: string ; ID = start UTC ms / 1800000 | verrou personnel |
| qr_refs | appointmentId: string ; ID = référence QR | index unique opaque |

Le QR ne contient aucun nom, CIN ou téléphone. Les index composites sont dans `firestore.indexes.json` : rendez-vous par userId/start, administrationId/start et administrationId/qrRef ; notifications par userId/createdAt.

Les règles interdisent les écritures de catalogue aux citoyens et la modification du rôle à tous les clients. L’agent peut modifier seulement les services et créneaux attribués, sans réécrire leurs compteurs. Les citoyens doivent écrire simultanément rendez-vous, compteur, verrou et référence QR. L’annulation et le déplacement doivent libérer l’ancien verrou et diminuer l’ancien compteur. Les règles empêchent les lectures des autres citoyens.

Les compteurs enregistrent les réservations non annulées, y compris celles effectuées. Ils ne sont pas un nombre de personnes actuellement présentes. La capacité d’une plage passée n’est jamais réouverte pour réserver rétroactivement.

Le peuplement doit être exécuté sur un émulateur ou un projet de démonstration vide. Les documents existants ne doivent pas être écrasés. L’attribution d’un agent nécessite un script Admin SDK de confiance, hors application.

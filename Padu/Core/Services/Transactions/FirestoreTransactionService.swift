import FirebaseCore
@preconcurrency import FirebaseFirestore
import Foundation

/// Firestore implementation of `TransactionService`.
///
/// Records live in `transactions/{recordId}` with a copy of the pair's `memberIds`,
/// so only the two partners can read them (see firestore.rules).
/// Receipt photos live in `receiptPhotos/{recordId}` as a compressed JPEG (Spark plan,
/// no Cloud Storage needed), and are removed after the next month's recap.
@MainActor
final class FirestoreTransactionService: TransactionService {
    private func collection() -> CollectionReference? {
        guard FirebaseApp.app() != nil else { return nil }
        return Firestore.firestore().collection("transactions")
    }

    private func photos() -> CollectionReference? {
        guard FirebaseApp.app() != nil else { return nil }
        return Firestore.firestore().collection("receiptPhotos")
    }

    func transactionUpdates(userId: String, pairId: String) -> AsyncThrowingStream<[TransactionRecord], any Error> {
        AsyncThrowingStream { continuation in
            guard let collection = collection() else {
                continuation.finish()
                return
            }

            // The query must match the security rule (member of the record), so filter by
            // memberIds on the server and by pair on the phone. No extra index needed.
            let registration = collection
                .whereField("memberIds", arrayContains: userId)
                .addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                    if let error {
                        continuation.finish(throwing: error)
                        return
                    }
                    guard let snapshot else { return }

                    let records = snapshot.documents
                        .filter { $0.data()["pairId"] as? String == pairId }
                        .compactMap(TransactionRecord.init(document:))
                        .sorted { $0.date == $1.date ? $0.createdAt > $1.createdAt : $0.date > $1.date }
                    continuation.yield(records)
                }

            let box = TransactionListenerBox(registration)
            continuation.onTermination = { _ in box.remove() }
        }
    }

    func add(_ record: TransactionRecord, pair: Pair, authorId: String) {
        // Not awaited on purpose: Firestore keeps the write on the phone until it is online.
        collection()?.document(record.id.uuidString).setData(Self.newRecordFields(record, pair: pair, authorId: authorId))
    }

    /// Same as `add`, but waits until the server has it. Used by the Share Extension,
    /// which may be closed right after saving.
    func addAndWait(_ record: TransactionRecord, pair: Pair, authorId: String) async throws {
        guard let collection = collection() else { throw URLError(.cannotConnectToHost) }
        try await collection.document(record.id.uuidString)
            .setData(Self.newRecordFields(record, pair: pair, authorId: authorId))
    }

    private static func newRecordFields(_ record: TransactionRecord, pair: Pair, authorId: String) -> [String: Any] {
        var data = editableFields(of: record)
        data["pairId"] = pair.id
        data["memberIds"] = pair.memberIds
        data["authorId"] = authorId
        data["personName"] = record.person
        data["role"] = record.role.rawValue
        data["createdAt"] = Timestamp(date: record.createdAt)
        return data
    }

    func update(_ record: TransactionRecord) {
        collection()?.document(record.id.uuidString).updateData(Self.editableFields(of: record))
    }

    func deleteRecords(authoredBy userId: String) async throws {
        guard let collection = collection() else { return }
        let snapshot = try await collection
            .whereField("memberIds", arrayContains: userId)
            .getDocuments()

        let mine = snapshot.documents.filter { $0.data()["authorId"] as? String == userId }

        // Satu batch Firestore maksimal 500 operasi, dan tiap catatan butuh dua (catatan + foto)
        for chunk in stride(from: 0, to: mine.count, by: 200).map({ mine[$0..<min($0 + 200, mine.count)] }) {
            let batch = Firestore.firestore().batch()
            for document in chunk {
                batch.deleteDocument(document.reference)
                if let photos = photos() {
                    batch.deleteDocument(photos.document(document.documentID))
                }
            }
            try await batch.commit()
        }
    }

    // MARK: - Receipt photos

    func uploadPhoto(_ jpeg: Data, recordId: UUID, pair: Pair, authorId: String) async throws {
        guard let photos = photos() else { return }
        try await photos.document(recordId.uuidString).setData([
            "jpeg": jpeg,
            "pairId": pair.id,
            "memberIds": pair.memberIds,
            "authorId": authorId,
            "createdAt": FieldValue.serverTimestamp()
        ])
    }

    func photo(recordId: UUID) async throws -> Data? {
        guard let photos = photos() else { return nil }
        let snapshot = try await photos.document(recordId.uuidString).getDocument()
        return snapshot.data()?["jpeg"] as? Data
    }

    func removePhoto(recordId: UUID) async throws {
        guard let photos = photos(), let collection = collection() else { return }
        let batch = Firestore.firestore().batch()
        batch.deleteDocument(photos.document(recordId.uuidString))
        batch.updateData([
            "hasPhoto": false,
            "updatedAt": FieldValue.serverTimestamp()
        ], forDocument: collection.document(recordId.uuidString))
        try await batch.commit()
    }

    private static func editableFields(of record: TransactionRecord) -> [String: Any] {
        [
            "title": record.title,
            "amountIdr": record.amount,
            "date": Timestamp(date: record.date),
            "category": record.category.rawValue,
            "note": record.note,
            "hasPhoto": record.hasPhoto,
            "updatedAt": FieldValue.serverTimestamp()
        ]
    }
}

/// Lets the Firestore listener be removed from the stream's termination handler.
private final class TransactionListenerBox: @unchecked Sendable {
    private let registration: any ListenerRegistration

    init(_ registration: any ListenerRegistration) {
        self.registration = registration
    }

    func remove() {
        registration.remove()
    }
}

private extension TransactionRecord {
    init?(document: QueryDocumentSnapshot) {
        let data = document.data(with: .estimate)
        guard let id = UUID(uuidString: document.documentID),
              let title = data["title"] as? String,
              let amount = (data["amountIdr"] as? NSNumber)?.intValue,
              let date = (data["date"] as? Timestamp)?.dateValue() else { return nil }

        self.init(
            id: id,
            title: title,
            amount: amount,
            date: date,
            person: data["personName"] as? String ?? "",
            role: PartnerRole(rawValue: data["role"] as? String ?? "") ?? .husband,
            category: ExpenseCategory(rawValue: data["category"] as? String ?? "") ?? .essential,
            note: data["note"] as? String ?? "",
            hasPhoto: data["hasPhoto"] as? Bool ?? false,
            // True while the write is still on this phone (offline)
            isWaitingToSync: document.metadata.hasPendingWrites,
            isUploading: false,
            createdAt: (data["createdAt"] as? Timestamp)?.dateValue() ?? date,
            authorId: data["authorId"] as? String
        )
    }
}

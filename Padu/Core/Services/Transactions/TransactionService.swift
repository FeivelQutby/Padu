import Foundation

/// The contract for shared expense records.
///
/// `FirestoreTransactionService` implements it today. Your own backend can
/// implement the same protocol later without touching `TransactionStore` or any View.
@MainActor
protocol TransactionService: AnyObject {
    /// Live list of the pair's records, newest first. Includes changes made offline.
    func transactionUpdates(userId: String, pairId: String) -> AsyncThrowingStream<[TransactionRecord], any Error>

    /// Adds a record for the pair. Works offline: the write is queued and sent later.
    func add(_ record: TransactionRecord, pair: Pair, authorId: String)

    /// Saves edits to title, amount, date, category and note. Works offline.
    func update(_ record: TransactionRecord)

    /// Removes every record this user wrote. Call before deleting the account.
    func deleteRecords(authoredBy userId: String) async throws

    // MARK: Receipt photos

    /// Uploads a compressed receipt photo for a record. Throws if it could not be sent.
    func uploadPhoto(_ jpeg: Data, recordId: UUID, pair: Pair, authorId: String) async throws

    /// Downloads a receipt photo. nil if there is none (or it was removed after the recap).
    func photo(recordId: UUID) async throws -> Data?

    /// Removes the photo and marks the record as "photo removed".
    func removePhoto(recordId: UUID) async throws
}

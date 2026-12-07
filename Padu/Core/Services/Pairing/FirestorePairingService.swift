import FirebaseCore
@preconcurrency import FirebaseFirestore
import Foundation

/// Firestore implementation of `PairingService`.
///
/// This is the ONLY file in the app that imports FirebaseFirestore.
///
/// Data layout (see firestore.rules for who may read and write what):
/// - `profiles/{userId}`: name, role, incomeIdr, pairId
/// - `pairs/{pairId}`: memberIds (max 2), inviteCode, createdBy, pairedAt, inviteSharedAt
/// - `inviteCodes/{code}`: pairId, inviterId, inviterName
@MainActor
final class FirestorePairingService: PairingService {
    /// No 0/O or 1/I, so codes are easy to read out loud and type.
    private static let codeAlphabet = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
    private static let codeLength = 6

    /// Firebase is only configured when the real app launches (see MyApp), not in SwiftUI previews.
    private func database() throws -> Firestore {
        guard FirebaseApp.app() != nil else { throw PairingError.unknown }
        return Firestore.firestore()
    }

    private func profiles(_ db: Firestore) -> CollectionReference { db.collection("profiles") }
    private func pairs(_ db: Firestore) -> CollectionReference { db.collection("pairs") }
    private func inviteCodes(_ db: Firestore) -> CollectionReference { db.collection("inviteCodes") }

    // MARK: - Profile

    func loadProfile(userId: String) async throws -> UserProfile? {
        do {
            let snapshot = try await profiles(database()).document(userId).getDocument()
            return UserProfile(snapshot: snapshot)
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    func saveProfile(_ profile: UserProfile, inviteCode: String?) async throws {
        do {
            let db = try database()
            let batch = db.batch()
            batch.setData([
                "name": profile.name,
                "role": profile.role.rawValue,
                "incomeIdr": profile.incomeIdr,
                "banks": profile.banks,
                "notifyPartnerPayments": profile.notifyPartnerPayments,
                "updatedAt": FieldValue.serverTimestamp()
            ], forDocument: profiles(db).document(profile.id), merge: true)

            if let inviteCode {
                batch.updateData(["inviterName": profile.name], forDocument: inviteCodes(db).document(inviteCode))
            }
            try await batch.commit()
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    func profileUpdates(userId: String) -> AsyncThrowingStream<UserProfile?, any Error> {
        documentUpdates(try? profiles(database()).document(userId)) { UserProfile(snapshot: $0) }
    }

    func pairUpdates(pairId: String) -> AsyncThrowingStream<Pair?, any Error> {
        documentUpdates(try? pairs(database()).document(pairId)) { Pair(snapshot: $0) }
    }

    // MARK: - Inviting

    func createInvite(for profile: UserProfile) async throws {
        let db = try database()
        let userId = profile.id
        let profileRef = profiles(db).document(userId)

        // A random code can collide with an existing one; try a few times.
        for _ in 0..<5 {
            let code = Self.makeCode()
            let codeRef = inviteCodes(db).document(code)
            let pairRef = pairs(db).document()

            let result = try await transact(db) { transaction in
                let profileSnapshot = try transaction.getDocument(profileRef)
                guard profileSnapshot.exists else { throw PairingError.unknown }
                // Already has a pair (maybe created a moment ago by another call): nothing to do.
                if profileSnapshot.data()?["pairId"] as? String != nil { return "done" }
                if try transaction.getDocument(codeRef).exists { return "collision" }

                transaction.setData([
                    "memberIds": [userId],
                    "inviteCode": code,
                    "createdBy": userId,
                    "createdAt": FieldValue.serverTimestamp()
                ], forDocument: pairRef)
                transaction.setData([
                    "pairId": pairRef.documentID,
                    "inviterId": userId,
                    "inviterName": profile.name,
                    "createdAt": FieldValue.serverTimestamp()
                ], forDocument: codeRef)
                transaction.updateData([
                    "pairId": pairRef.documentID,
                    "updatedAt": FieldValue.serverTimestamp()
                ], forDocument: profileRef)
                return "done"
            }
            if result != "collision" { return }
        }
        throw PairingError.unknown
    }

    func markInviteShared(pairId: String) async throws {
        do {
            try await pairs(database()).document(pairId).updateData([
                "inviteSharedAt": FieldValue.serverTimestamp()
            ])
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    // MARK: - Joining

    func lookUpInvite(code: String, userId: String) async throws -> InviteLookup {
        do {
            let db = try database()
            let codeSnapshot = try await inviteCodes(db).document(code).getDocument()
            guard let invite = InviteLookup(snapshot: codeSnapshot) else { throw PairingError.codeNotFound }
            guard invite.inviterId != userId else { throw PairingError.ownInvite }

            let pairSnapshot = try await pairs(db).document(invite.pairId).getDocument()
            guard let pair = Pair(snapshot: pairSnapshot) else { throw PairingError.codeNotFound }
            guard !pair.memberIds.contains(userId) else { throw PairingError.alreadyPaired }
            guard !pair.isComplete else { throw PairingError.inviteFull }

            if let ownPairId = try await loadProfile(userId: userId)?.pairId,
               let ownPair = Pair(snapshot: try await pairs(db).document(ownPairId).getDocument()),
               ownPair.isComplete {
                throw PairingError.alreadyPaired
            }
            return invite
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    func redeemInvite(code: String, userId: String) async throws {
        let db = try database()
        let codeRef = inviteCodes(db).document(code)
        let profileRef = profiles(db).document(userId)
        let pairsRef = pairs(db)
        let codesRef = inviteCodes(db)

        _ = try await transact(db) { transaction in
            // All reads first, as Firestore transactions require.
            guard let invite = InviteLookup(snapshot: try transaction.getDocument(codeRef)) else {
                throw PairingError.codeNotFound
            }
            guard invite.inviterId != userId else { throw PairingError.ownInvite }

            let pairRef = pairsRef.document(invite.pairId)
            guard let pair = Pair(snapshot: try transaction.getDocument(pairRef)) else {
                throw PairingError.codeNotFound
            }
            guard !pair.memberIds.contains(userId) else { throw PairingError.alreadyPaired }
            guard !pair.isComplete else { throw PairingError.inviteFull }

            guard let profile = UserProfile(snapshot: try transaction.getDocument(profileRef)) else {
                throw PairingError.unknown
            }
            var ownEmptyPair: Pair?
            if let ownPairId = profile.pairId, ownPairId != pair.id,
               let ownPair = Pair(snapshot: try transaction.getDocument(pairsRef.document(ownPairId))) {
                guard !ownPair.isComplete else { throw PairingError.alreadyPaired }
                ownEmptyPair = ownPair
            }

            // Writes
            transaction.updateData([
                "memberIds": pair.memberIds + [userId],
                "pairedAt": FieldValue.serverTimestamp()
            ], forDocument: pairRef)
            transaction.updateData([
                "pairId": pair.id,
                "updatedAt": FieldValue.serverTimestamp()
            ], forDocument: profileRef)

            // The user's own invite is no longer needed.
            if let ownEmptyPair {
                transaction.deleteDocument(pairsRef.document(ownEmptyPair.id))
                transaction.deleteDocument(codesRef.document(ownEmptyPair.inviteCode))
            }
            return "done"
        }
    }

    // MARK: - Leaving

    /// Leaving dissolves the pair. The partner's app notices the pair is gone and
    /// gives them a fresh invite code (see `PairingStore`).
    func leavePair(pairId: String, userId: String) async throws {
        let db = try database()
        let pairRef = pairs(db).document(pairId)
        let profileRef = profiles(db).document(userId)
        let codesRef = inviteCodes(db)

        _ = try await transact(db) { transaction in
            let pair = Pair(snapshot: try transaction.getDocument(pairRef))
            let profile = UserProfile(snapshot: try transaction.getDocument(profileRef))

            // Only clear it if it still points here; the user may have joined another pair meanwhile.
            if profile?.pairId == pairId {
                transaction.updateData([
                    "pairId": NSNull(),
                    "updatedAt": FieldValue.serverTimestamp()
                ], forDocument: profileRef)
            }

            if let pair, pair.memberIds.contains(userId) {
                transaction.deleteDocument(pairRef)
                transaction.deleteDocument(codesRef.document(pair.inviteCode))
            }
            return "done"
        }
    }

    // MARK: - Recap date

    func proposeRecapDate(_ date: Date, pairId: String, userId: String) async throws {
        do {
            try await pairs(database()).document(pairId).updateData([
                "proposedRecapDate": Timestamp(date: date),
                "recapProposedBy": userId,
                "recapProposedAt": FieldValue.serverTimestamp()
            ])
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    func resolveRecapProposal(pairId: String, accept: Bool) async throws {
        let db = try database()
        let pairRef = pairs(db).document(pairId)

        _ = try await transact(db) { transaction in
            // Pakai usulan yang ada di server saat ini, bukan yang terakhir dilihat di layar
            guard let pair = Pair(snapshot: try transaction.getDocument(pairRef)),
                  let proposed = pair.proposedRecapDate else { return "done" }

            var fields: [AnyHashable: Any] = [
                "proposedRecapDate": FieldValue.delete(),
                "recapProposedBy": FieldValue.delete(),
                "recapProposedAt": FieldValue.delete()
            ]
            if accept {
                fields["recapDate"] = Timestamp(date: proposed)
            }
            transaction.updateData(fields, forDocument: pairRef)
            return "done"
        }
    }

    func deleteUserData(userId: String, pairId: String?) async throws {
        if let pairId {
            try await leavePair(pairId: pairId, userId: userId)
        }
        do {
            try await profiles(database()).document(userId).delete()
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    // MARK: - Helpers

    private static func makeCode() -> String {
        String((0..<codeLength).map { _ in codeAlphabet[Int.random(in: 0..<codeAlphabet.count)] })
    }

    /// Runs a transaction whose body may throw `PairingError`, and returns the body's string result.
    private func transact(
        _ db: Firestore,
        _ body: @escaping (Transaction) throws -> String
    ) async throws -> String? {
        do {
            let result = try await db.runTransaction { transaction, errorPointer in
                do {
                    return try body(transaction)
                } catch {
                    errorPointer?.pointee = PairingError(firestoreError: error).nsError
                    return nil
                }
            }
            return result as? String
        } catch {
            throw PairingError(firestoreError: error)
        }
    }

    private func documentUpdates<Value: Sendable>(
        _ reference: DocumentReference?,
        map: @escaping (DocumentSnapshot) -> Value?
    ) -> AsyncThrowingStream<Value?, any Error> {
        AsyncThrowingStream { continuation in
            guard let reference else {
                continuation.finish()
                return
            }
            let registration = reference.addSnapshotListener(includeMetadataChanges: true) { snapshot, error in
                if let error {
                    continuation.finish(throwing: PairingError(firestoreError: error))
                    return
                }
                guard let snapshot else { return }
                // "Nggak ada" menurut cache belum tentu benar (misalnya lagi offline), tunggu jawaban server
                if !snapshot.exists, snapshot.metadata.isFromCache, !snapshot.metadata.hasPendingWrites {
                    return
                }
                continuation.yield(map(snapshot))
            }
            let box = ListenerBox(registration)
            continuation.onTermination = { _ in box.remove() }
        }
    }
}

/// Lets the Firestore listener be removed from the stream's termination handler.
private final class ListenerBox: @unchecked Sendable {
    private let registration: any ListenerRegistration

    init(_ registration: any ListenerRegistration) {
        self.registration = registration
    }

    func remove() {
        registration.remove()
    }
}

// MARK: - Translation between Firestore and app types

private extension UserProfile {
    init?(snapshot: DocumentSnapshot) {
        guard snapshot.exists, let data = snapshot.data(), let name = data["name"] as? String else { return nil }
        self.init(
            id: snapshot.documentID,
            name: name,
            role: PartnerRole(rawValue: data["role"] as? String ?? "") ?? .husband,
            incomeIdr: (data["incomeIdr"] as? NSNumber)?.intValue ?? 0,
            pairId: data["pairId"] as? String,
            banks: data["banks"] as? [String] ?? [],
            notifyPartnerPayments: data["notifyPartnerPayments"] as? Bool ?? true
        )
    }
}

private extension Pair {
    init?(snapshot: DocumentSnapshot) {
        // "estimate" fills in server timestamps that are still being written.
        guard snapshot.exists,
              let data = snapshot.data(with: .estimate),
              let memberIds = data["memberIds"] as? [String],
              let inviteCode = data["inviteCode"] as? String else { return nil }
        self.init(
            id: snapshot.documentID,
            memberIds: memberIds,
            inviteCode: inviteCode,
            createdBy: data["createdBy"] as? String ?? "",
            pairedAt: (data["pairedAt"] as? Timestamp)?.dateValue(),
            inviteSharedAt: (data["inviteSharedAt"] as? Timestamp)?.dateValue(),
            recapDate: (data["recapDate"] as? Timestamp)?.dateValue(),
            proposedRecapDate: (data["proposedRecapDate"] as? Timestamp)?.dateValue(),
            recapProposedBy: data["recapProposedBy"] as? String,
            recapProposedAt: (data["recapProposedAt"] as? Timestamp)?.dateValue()
        )
    }
}

private extension InviteLookup {
    init?(snapshot: DocumentSnapshot) {
        guard snapshot.exists,
              let data = snapshot.data(),
              let pairId = data["pairId"] as? String,
              let inviterId = data["inviterId"] as? String else { return nil }
        self.init(
            code: snapshot.documentID,
            pairId: pairId,
            inviterId: inviterId,
            inviterName: data["inviterName"] as? String ?? "Your partner"
        )
    }
}

private extension PairingError {
    static let domain = "Padu.Pairing"

    var nsError: NSError {
        NSError(domain: Self.domain, code: rawValue)
    }

    init(firestoreError error: any Error) {
        if let pairingError = error as? PairingError {
            self = pairingError
            return
        }
        let nsError = error as NSError
        if nsError.domain == Self.domain, let pairingError = PairingError(rawValue: nsError.code) {
            self = pairingError
        } else if nsError.domain == FirestoreErrorDomain,
                  nsError.code == FirestoreErrorCode.Code.unavailable.rawValue {
            self = .network
        } else {
            self = .unknown
        }
    }
}

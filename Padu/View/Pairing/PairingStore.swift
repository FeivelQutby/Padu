//
//  PairingStore.swift
//  Padu
//
//  Created by Feivel Qutby on 03/12/26.
//

import SwiftUI

// Status pairing disimpan di sini supaya tetap jalan walaupun PairingView sudah ditutup.
// Data profil dan pairing sekarang asli dari backend (lihat PairingService).
@MainActor
@Observable
final class PairingStore {
    enum Status {
        case notInvited, waiting, joining, paired, completed
    }

    private(set) var status: Status = .notInvited

    var isPaired: Bool {
        status == .paired || status == .completed
    }

    /// false sampai data profil dan pair pertama kali terbaca setelah login
    private(set) var isLoaded = false

    private(set) var profile: UserProfile?
    private(set) var partnerProfile: UserProfile?
    private var pair: Pair?

    var pairedSince: Date? {
        pair?.isComplete == true ? pair?.pairedAt : nil
    }

    // MARK: Profil sendiri (diubah dari Manage, langsung disimpan)

    var userName: String {
        get { profile?.name ?? "" }
        set { updateProfile { $0.name = newValue } }
    }

    var userRole: PartnerRole {
        get { profile?.role ?? .husband }
        set { updateProfile { $0.role = newValue } }
    }

    var userIncome: Int {
        get { profile?.incomeIdr ?? 0 }
        set { updateProfile { $0.incomeIdr = newValue } }
    }

    // MARK: Partner

    /// Undangan yang lagi dibuka (dari kode atau link), dipakai sebelum paired
    private var pendingInvite: InviteLookup?

    var partnerName: String {
        partnerProfile?.name ?? pendingInvite?.inviterName ?? "Partner"
    }

    var partnerIncome: Int {
        partnerProfile?.incomeIdr ?? 0
    }

    var partnerRole: PartnerRole {
        partnerProfile?.role ?? (userRole == .husband ? .wife : .husband)
    }

    // Nama orang yang dipasangkan, dilihat dari sisi user
    var pairedWithName: String {
        partnerName
    }

    // MARK: Undangan

    /// Kode undangan siap dibagikan
    var isInviteReady: Bool {
        pair != nil && !isPaired
    }

    var inviteCode: String {
        pair?.inviteCode ?? "······"
    }

    // Link undangan tanpa "https://", dibuka langsung ke app (Universal Link)
    var inviteLink: String {
        InviteLink.displayText(for: inviteCode)
    }

    // Kode dari link undangan yang belum ditampilkan
    var linkCode: String?

    // true kalau user yang gabung ke undangan partnernya
    private(set) var isInvitee = false

    // MARK: Tanggal recap (belum lewat backend, masih lokal)

    // Tanggal recap yang sudah disepakati, awalnya akhir bulan ini
    private(set) var recapDate = Calendar.current.dateInterval(of: .month, for: .now)?
        .end.addingTimeInterval(-1) ?? .now
    // Usulan yang masih menunggu jawaban partner
    private(set) var proposedRecapDate: Date?
    private var recapTask: Task<Void, Never>?

    // MARK: Backend

    private let service: any PairingService
    private var userId: String?
    private var profileTask: Task<Void, Never>?
    private var pairTask: Task<Void, Never>?
    private var partnerTask: Task<Void, Never>?
    private var listeningPairId: String?
    private var listeningPartnerId: String?
    private var isCreatingInvite = false

    init(service: any PairingService) {
        self.service = service
    }

    /// Dipakai di Preview: isi contoh supaya desain tetap kelihatan
    convenience init() {
        self.init(service: FirestorePairingService())
        #if DEBUG
        if ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1" {
            profile = UserProfile(id: "preview-me", name: "Dimas", role: .husband, incomeIdr: 9_000_000, pairId: "preview")
            partnerProfile = UserProfile(id: "preview-partner", name: "Sari", role: .wife, incomeIdr: 6_000_000, pairId: "preview")
            pair = Pair(id: "preview", memberIds: ["preview-me"], inviteCode: "K7M2QX", createdBy: "preview-me")
            isLoaded = true
        }
        #endif
    }

    // MARK: - Mulai dan berhenti

    /// Dipanggil setiap user login atau logout (lihat RootView).
    /// - Parameter createProfileIfMissing: true untuk user yang sudah selesai register
    ///   sebelum profil disimpan di backend, supaya tetap punya profil.
    func start(user: AppUser?, createProfileIfMissing: Bool) async {
        stopListening()
        clearData()
        userId = user?.id

        guard let user else {
            isLoaded = true
            return
        }

        // Cuma dibuat kalau benar-benar belum ada (bukan karena gagal baca), supaya data lama nggak ketimpa
        if createProfileIfMissing {
            do {
                if try await service.loadProfile(userId: user.id) == nil {
                    let fallback = UserProfile(id: user.id, name: user.displayName ?? "Me",
                                               role: .husband, incomeIdr: 0, pairId: nil)
                    try await service.saveProfile(fallback, inviteCode: nil)
                }
            } catch {}
        }
        guard userId == user.id else { return }
        listenToProfile(userId: user.id)
    }

    /// Simpan data dari register
    func completeRegistration(_ draft: ProfileDraft) async {
        guard let userId else { return }
        var updated = profile ?? UserProfile(id: userId, name: draft.name, role: draft.role,
                                             incomeIdr: draft.incomeIdr, pairId: nil)
        updated.name = draft.name
        updated.role = draft.role
        updated.incomeIdr = draft.incomeIdr
        profile = updated
        try? await service.saveProfile(updated, inviteCode: ownInviteCode)
    }

    // MARK: - Mengundang

    // Link undangan: https://padu-9ad8e.web.app/join/KODE atau padu://join/KODE
    func receive(_ url: URL) -> Bool {
        guard let code = InviteLink.code(from: url), !isPaired else { return false }
        linkCode = code
        return true
    }

    func inviteSent() {
        guard let pair, status == .notInvited || status == .waiting else { return }
        withAnimation { status = .waiting }
        Task { try? await service.markInviteShared(pairId: pair.id) }
    }

    // MARK: - Bergabung

    /// Cek kode tanpa bergabung. nil artinya valid, dan nama pengundang jadi `partnerName`.
    func lookUp(code: String) async -> InviteError? {
        guard let userId else { return .unknown }
        do {
            pendingInvite = try await service.lookUpInvite(code: code, userId: userId)
            return nil
        } catch {
            return InviteError(error)
        }
    }

    /// Gabung ke undangan partner. nil artinya berhasil; layar paired muncul sendiri
    /// begitu data pair-nya terbaca.
    func join(code: String) async -> InviteError? {
        guard let userId else { return .unknown }
        let previousStatus = status
        isInvitee = true
        withAnimation { status = .joining }

        do {
            try await service.redeemInvite(code: code, userId: userId)
            return nil
        } catch {
            isInvitee = false
            withAnimation { status = previousStatus }
            return InviteError(error)
        }
    }

    // MARK: - Putus dan hapus

    /// Keluar dari pasangan. Partner otomatis balik ke "Not paired".
    func unpair() async throws {
        guard let userId, let pairId = profile?.pairId else { return }
        try await service.leavePair(pairId: pairId, userId: userId)
        isInvitee = false
    }

    /// Hapus semua data user di backend. Dipanggil sebelum akun dihapus.
    func deleteMyData() async throws {
        guard let userId else { return }
        stopListening()
        try await service.deleteUserData(userId: userId, pairId: profile?.pairId)
    }

    // Dipakai waktu akun dihapus
    func reset() {
        stopListening()
        clearData()
        userId = nil
    }

    // Dipanggil setelah user lihat layar paired
    func acknowledgePaired() {
        if let pair, let key = acknowledgedKey {
            UserDefaults.standard.set(pair.id, forKey: key)
        }
        withAnimation { status = .completed }
    }

    // MARK: - Tanggal recap

    func proposeRecapDate(_ date: Date) {
        guard !Calendar.current.isDate(date, inSameDayAs: recapDate) else { return }
        withAnimation { proposedRecapDate = date }

        // Pura-pura partnernya setuju setelah beberapa detik (belum lewat backend)
        recapTask?.cancel()
        recapTask = Task {
            do {
                try await Task.sleep(for: .seconds(10))
                withAnimation {
                    recapDate = date
                    proposedRecapDate = nil
                }
            } catch {}
        }
    }

    // Info yang dibagikan ke Share Extension
    func paymentContext(isSignedIn: Bool) -> PaymentContext {
        PaymentContext(userName: userName, userRole: userRole, partnerName: partnerName,
                       isPaired: isPaired && isSignedIn)
    }

    // MARK: - Listener

    private func listenToProfile(userId: String) {
        let stream = service.profileUpdates(userId: userId)
        profileTask = Task { [weak self] in
            do {
                for try await profile in stream {
                    self?.apply(profile: profile)
                }
            } catch {
                self?.isLoaded = true
            }
        }
    }

    private func listenToPair(pairId: String?) {
        guard pairId != listeningPairId else { return }
        pairTask?.cancel()
        listeningPairId = pairId
        guard let pairId else { return }

        let stream = service.pairUpdates(pairId: pairId)
        pairTask = Task { [weak self] in
            do {
                for try await pair in stream {
                    self?.apply(pair: pair, pairId: pairId)
                }
            } catch {
                self?.isLoaded = true
            }
        }
    }

    private func listenToPartner(partnerId: String?) {
        guard partnerId != listeningPartnerId else { return }
        partnerTask?.cancel()
        listeningPartnerId = partnerId
        guard let partnerId else {
            partnerProfile = nil
            return
        }

        let stream = service.profileUpdates(userId: partnerId)
        partnerTask = Task { [weak self] in
            do {
                for try await partner in stream {
                    self?.partnerProfile = partner
                }
            } catch {}
        }
    }

    private func apply(profile: UserProfile?) {
        self.profile = profile

        // Profil belum ada: user baru yang masih register
        guard let profile else {
            listenToPair(pairId: nil)
            pair = nil
            updateStatus()
            isLoaded = true
            return
        }

        listenToPair(pairId: profile.pairId)
        if profile.pairId == nil {
            pair = nil
            updateStatus()
            isLoaded = true
            // Setiap user punya kode undangan sendiri sampai berpasangan
            Task { await ensureInvite() }
        }
    }

    private func apply(pair: Pair?, pairId: String) {
        guard let pair else {
            // Pair dihapus karena partner memutus pasangan: lepas, lalu dapat kode baru
            self.pair = nil
            listenToPartner(partnerId: nil)
            updateStatus()
            isLoaded = true
            if let userId, profile?.pairId == pairId {
                Task { try? await service.leavePair(pairId: pairId, userId: userId) }
            }
            return
        }

        self.pair = pair
        listenToPartner(partnerId: userId.flatMap { pair.partnerId(of: $0) })
        updateStatus()
        isLoaded = true
    }

    private func updateStatus() {
        let newStatus: Status
        if let pair, pair.isComplete {
            newStatus = acknowledgedPairId == pair.id ? .completed : .paired
        } else if status == .joining {
            return
        } else {
            newStatus = pair?.inviteSharedAt != nil ? .waiting : .notInvited
        }
        if newStatus != status {
            withAnimation { status = newStatus }
        }
    }

    private func ensureInvite() async {
        guard let profile, profile.pairId == nil, !isCreatingInvite, status != .joining else { return }
        isCreatingInvite = true
        defer { isCreatingInvite = false }
        try? await service.createInvite(for: profile)
    }

    private func updateProfile(_ change: (inout UserProfile) -> Void) {
        guard var updated = profile else { return }
        change(&updated)
        profile = updated
        let inviteCode = ownInviteCode
        Task { try? await service.saveProfile(updated, inviteCode: inviteCode) }
    }

    /// Kode undangan milik user sendiri yang masih terbuka, supaya nama di undangan ikut berubah
    private var ownInviteCode: String? {
        guard let pair, !pair.isComplete, pair.createdBy == userId else { return nil }
        return pair.inviteCode
    }

    private var acknowledgedKey: String? {
        userId.map { "acknowledgedPairId.\($0)" }
    }

    private var acknowledgedPairId: String? {
        acknowledgedKey.flatMap { UserDefaults.standard.string(forKey: $0) }
    }

    private func stopListening() {
        profileTask?.cancel()
        pairTask?.cancel()
        partnerTask?.cancel()
        profileTask = nil
        pairTask = nil
        partnerTask = nil
        listeningPairId = nil
        listeningPartnerId = nil
    }

    private func clearData() {
        recapTask?.cancel()
        profile = nil
        partnerProfile = nil
        pair = nil
        pendingInvite = nil
        proposedRecapDate = nil
        linkCode = nil
        isInvitee = false
        isLoaded = false
        status = .notInvited
    }
}

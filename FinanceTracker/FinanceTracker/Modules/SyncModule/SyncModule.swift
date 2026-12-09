// ./FinanceTracker/FinanceTracker/Modules/SyncModule/SyncModule.swift

import Foundation
import CryptoKit
import OSLog



private struct ServerFileInfo: Decodable {
    let sha256: String?
    let updated_at: TimeInterval?
}


private struct ServerHashesResponse: Decodable {
    let transactions: ServerFileInfo?
    let places: ServerFileInfo?
}


private struct UploadRequest: Encodable {
    let file: String
    let content: String  // base64
}


private struct UploadResponse: Decodable {
    let status: String
}


private struct DownloadResponse: Decodable {
    let file: String
    let content: String  // base64
}


@MainActor
final class SyncModule {
    private let dataModule: DataModule
    private let network: NetworkManager
    private let keychain: KeychainService
    private var timer: Timer?
    private let interval: TimeInterval
    private var lastKnownHash: [String: String] = [:]


    private func last_uploaded_at(for file: String) -> TimeInterval? {
        let key = "sync.lastUploadedAt.\(file)"
        let value = UserDefaults.standard.double(forKey: key)

        return value > 0 ? value : nil
    }


    private func set_last_uploaded_at(_ ts: TimeInterval, for file: String) {
        UserDefaults.standard.set(ts, forKey: "sync.lastUploadedAt.\(file)")
    }


    init(dataModule: DataModule, network: NetworkManager = .shared, keychain: KeychainService = .shared, interval: TimeInterval = 5) {
        self.dataModule = dataModule
        self.network = network
        self.keychain = keychain
        self.interval = interval
    }


    func start() {
        AppLogger.sync.info("SyncModule started (interval: \(self.interval)s)")
        Task { await self.tick() }
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self else {
                return
            }
            Task { await self.tick() }
        }
    }


    func stop() {
        timer?.invalidate()
        timer = nil
        AppLogger.sync.info("SyncModule stopped")
    }


    private func tick() async {
        guard let token = keychain.readToken() else {
            AppLogger.sync.warning("No token - skip sync")

            return
        }

        AppLogger.sync.debug("Sync tick started")

        async let txCheck = sync_file("transactions", token: token)
        async let placeCheck = sync_file("places", token: token)
        await (_, _) = (txCheck, placeCheck)

        AppLogger.sync.debug("Sync tick finished")
    }


    private func sync_file(_ file: String, token: String) async {
        guard let localURL = local_url(for: file) else {
            return
        }

        dataModule.ensureFileExists(for: file)

        guard let localData = try? Data(contentsOf: localURL) else {
            AppLogger.sync.warning("[\(file)] cannot read local file")

            return
        }

        let currentHash = sha256(localData)
        let previousHash = lastKnownHash[file]

        let serverInfo = await fetch_server_info(file, token: token)
        let serverHash = serverInfo?.sha256
        let serverTs = serverInfo?.updated_at

        AppLogger.sync.debug("[\(file)] current=\(currentHash.prefix(8)) previous=\(previousHash?.prefix(8) ?? "nil") server=\(serverHash?.prefix(8) ?? "null")")

        if serverHash == nil {
            AppLogger.sync.info("[\(file)] no server copy - initial upload")
            await upload(file, data: localData, token: token)

        } else if previousHash == nil {
            AppLogger.sync.info("[\(file)] cold start - downloading from server")
            await apply_download(file, token: token, localURL: localURL)

        } else if currentHash != previousHash {
            if let serverTs, let localTs = last_uploaded_at(for: file), serverTs > localTs {
                AppLogger.sync.info("[\(file)] local changed but server is newer (serverTs=\(serverTs) > localTs=\(localTs)) - downloading")
                await apply_download(file, token: token, localURL: localURL)
            } else {
                AppLogger.sync.info("[\(file)] local change detected - uploading")
                await upload(file, data: localData, token: token)
            }

        } else if serverHash != currentHash {
            AppLogger.sync.info("[\(file)] server has newer version - downloading")
            await apply_download(file, token: token, localURL: localURL)

        } else {
            lastKnownHash[file] = currentHash
        }
    }


    private func fetch_server_info(_ file: String, token: String) async -> ServerFileInfo? {
        do {
            let url = "\(API.Sync.hashes)?file=\(file)"
            let response: ServerFileInfo = try await network.get(url: url, token: token)

            return response
        } catch {
            AppLogger.sync.error("[\(file)] fetchServerHash error: \(error)")

            return nil
        }
    }


    private func upload(_ file: String, data: Data, token: String) async {
        do {
            let body = UploadRequest(file: file, content: data.base64EncodedString())
            let response: UploadResponse = try await network.post(url: API.Sync.upload, body: body, token: token)
            guard response.status == "ok" else {
                AppLogger.sync.error("[\(file)] upload rejected by server")

                return
            }
            let uploadedAt = Date().timeIntervalSince1970
            set_last_uploaded_at(uploadedAt, for: file)
            lastKnownHash[file] = sha256(data)
            AppLogger.sync.info("[\(file)] upload success (ts=\(uploadedAt))")
        } catch {
            AppLogger.sync.error("[\(file)] upload error: \(error)")
        }
    }


    private func apply_download(_ file: String, token: String, localURL: URL) async {
        do {
            let url = "\(API.Sync.download)?file=\(file)"
            let response: DownloadResponse = try await network.get(url: url, token: token)

            guard let data = Data(base64Encoded: response.content) else {
                AppLogger.sync.error("[\(file)] invalid base64 in download response")

                return
            }

            try data.write(to: localURL, options: .atomic)

            switch file {
            case "transactions":
                dataModule.reloadTransactions()
            default:
                break
            }

            lastKnownHash[file] = sha256(data)
            AppLogger.sync.info("[\(file)] download & apply success")
        } catch {
            AppLogger.sync.error("[\(file)] download error: \(error)")
        }
    }


    private func local_url(for file: String) -> URL? {
        switch file {
        case "transactions": return dataModule.transactionsFileURL
        case "places": return dataModule.placesFileURL
        default: return nil
        }
    }


    private func sha256(_ data: Data) -> String {
        let digest = SHA256.hash(data: data)

        return digest.map { String(format: "%02x", $0) }.joined()
    }
}

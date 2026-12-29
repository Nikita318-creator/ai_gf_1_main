import Foundation
import AppTrackingTransparency
import FirebaseDatabase
import Network

final class BackendService {
    static let shared = BackendService()
    
    private let ref = Database.database().reference()
    private let cacheKey = "cached_base_data_model"
    private let monitor = NWPathMonitor()
    private var isConnectedToNetwork: Bool = true

    /// Флаг готовности базовых данных после попытки загрузки (включая кэш/fallback)
    private(set) var isBaseDataReady: Bool = false

    // Default fallback values
    var currentData: BaseDataModel = .default

    private init() {
        startNetworkMonitoring()
    }

    private func startNetworkMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isConnectedToNetwork = path.status == .satisfied
        }
        let queue = DispatchQueue(label: "NetworkMonitorQueue")
        monitor.start(queue: queue)
    }

    /// Главная функция получения данных
    func fetchBaseData() async -> BaseDataModel {
        isBaseDataReady = false
        defer { isBaseDataReady = true }

        // 1. Сразу проверяем и подтягиваем кэш
        if let cachedData = loadFromCache() {
            self.currentData = cachedData
            print("ℹ️ [BackendService] Сразу применили данные из кэша.")
        }

        // 2. Идем в сетевой запрос, если есть интернет
        if isConnectedToNetwork {
            do {
                let freshData = try await fetchFromRealtimeDatabase()
                
                if freshData.isExpectReset {
                    print("⚠️ [BackendService] Получен isExpectReset = true. Обновляем данные.")
                    saveToCache(freshData)
                    self.currentData = freshData
                    Task { @MainActor in
                        startFlaerApps()
                    }
                    return freshData
                } else {
                    print("ℹ️ [BackendService] isExpectReset = false, оставляем текущий кэш.")
                    Task { @MainActor in
                        startFlaerApps()
                    }
                    return self.currentData
                }
            } catch {
                print("⚠️ [BackendService] Ошибка загрузки с RTDB: \(error.localizedDescription)")
            }
        } else {
            print("⚠️ [BackendService] Нет подключения к интернету.")
        }

        return self.currentData
    }

    private func startFlaerApps() {
        //            let idfa = ASIdentifierManager.shared().advertisingIdentifier.uuidString
        //            print("[IDFA] *********666666: \(idfa)")
        AppsFlyerAdapter.shared.configure(devKey: currentData.devKey ?? "")
        
        ATTrackingManager.requestTrackingAuthorization { status in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                AppsFlyerAdapter.shared.start()
            }
        }
    }
    
    private func fetchFromRealtimeDatabase() async throws -> BaseDataModel {
        let snapshot = try await ref.child("config").child("myData2").getData()
        
        guard snapshot.exists(), let dict = snapshot.value as? [String: Any] else {
            throw NSError(
                domain: "BackendService",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Данные в RTDB отсутствуют или имеют неверный формат"]
            )
        }
        
        let jsonData = try JSONSerialization.data(withJSONObject: dict, options: [])
        return try JSONDecoder().decode(BaseDataModel.self, from: jsonData)
    }

    private func saveToCache(_ model: BaseDataModel) {
        guard let encoded = try? JSONEncoder().encode(model) else { return }
        UserDefaults.standard.set(encoded, forKey: cacheKey)
    }

    private func loadFromCache() -> BaseDataModel? {
        guard let data = UserDefaults.standard.data(forKey: cacheKey),
              let decoded = try? JSONDecoder().decode(BaseDataModel.self, from: data) else {
            return nil
        }
        return decoded
    }
}

// MARK: - Default Values Extension

extension BaseDataModel {
    static var `default`: BaseDataModel {
        BaseDataModel(
            isLimitesSpent: true,
            isExpectReset: false,
            aiLink: "",
            mainString: "",
            secondString: "",
            audioToken: "",
            aiText: "",
            aiTextM: "",
            aiTextE: "",
            aiTextA: "",
            aiTextToUser: "",
            picTail: "",
            videoWhiteTail: "",
            videoBlackTail: "",
            videoAnimTail: "",
            devKey: "",
            number: 3,
        )
    }
}

struct BaseDataModel: Codable {
    let isLimitesSpent: Bool
    let isExpectReset: Bool
    let aiLink: String
    let mainString: String
    let secondString: String
    let audioToken: String
    let aiText: String
    let aiTextM: String
    let aiTextE: String
    let aiTextA: String
    let aiTextToUser: String
    let picTail: String
    let videoWhiteTail: String
    let videoBlackTail: String
    let videoAnimTail: String
    let devKey: String?
    let number: Int?
}

import Foundation
import StoreKit
import UIKit

@MainActor
final class AIRequestLimitManager {
    
    static let shared = AIRequestLimitManager()
    
    private var maxFreeRequests: Int {
        return BackendService.shared.currentData.number ?? 3
    }
    
    private let countKey = "free_ai_requests_count"
    private let lastDateKey = "last_ai_request_date"
    private let totalRequestsKey = "total_ai_requests_lifetime_count"
    
    private init() {}
    
    /// Проверяет, может ли пользователь сделать запрос (Премиум или осталось < 3 бесплатных)
    func canMakeRequest() -> Bool {
        if AppHudAdapter.shared.hasActiveSubscription {
            return true
        }
        
        resetCountIfNewDay()
        
        let currentCount = UserDefaults.standard.integer(forKey: countKey)
        return currentCount < maxFreeRequests
    }
    
    /// Вызывается при успешном отправлении запроса к ИИ
    func registerRequest() {
        let totalCount = UserDefaults.standard.integer(forKey: totalRequestsKey) + 1
        UserDefaults.standard.set(totalCount, forKey: totalRequestsKey)
        
        if totalCount == 2 {
            requestAppReview()
        }
        
        guard !AppHudAdapter.shared.hasActiveSubscription else { return }
        
        resetCountIfNewDay()
        
        let currentCount = UserDefaults.standard.integer(forKey: countKey)
        UserDefaults.standard.set(currentCount + 1, forKey: countKey)
        UserDefaults.standard.set(Date(), forKey: lastDateKey)
    }
    
    /// Возвращает количество оставшихся бесплатных запросов на сегодня
    func remainingFreeRequests() -> Int {
        if AppHudAdapter.shared.hasActiveSubscription {
            return Int.max
        }
        
        resetCountIfNewDay()
        let currentCount = UserDefaults.standard.integer(forKey: countKey)
        return max(0, maxFreeRequests - currentCount)
    }
    
    // MARK: - Private Helpers
    
    private func requestAppReview() {
        let activeScene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
        
        guard let scene = activeScene else { return }
        
        if #available(iOS 18.0, *) {
            AppStore.requestReview(in: scene)
        } else {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
    
    /// Сбрасывает счётчик, если наступил новый календарный день
    private func resetCountIfNewDay() {
        guard let lastDate = UserDefaults.standard.object(forKey: lastDateKey) as? Date else {
            // Первый запуск — инициализируем дату
            UserDefaults.standard.set(Date(), forKey: lastDateKey)
            UserDefaults.standard.set(0, forKey: countKey)
            return
        }
        
        if !Calendar.current.isDateInToday(lastDate) {
            // День сменился — обнуляем счётчик и обновляем дату
            UserDefaults.standard.set(0, forKey: countKey)
            UserDefaults.standard.set(Date(), forKey: lastDateKey)
        }
    }
}

import AppsFlyerLib
import UIKit

final class AppsFlyerAdapter: NSObject {
    
    static let shared = AppsFlyerAdapter()
    
    private override init() {
        super.init()
    }
    
    func configure(devKey: String) {
        AppsFlyerLib.shared().initialize(devKey: devKey, appId: "6836543438")
        AppsFlyerLib.shared().delegate = self
                
        #if DEBUG
        AppsFlyerLib.shared().isDebug = true
        #endif
    }
    
    func start() {
        AppsFlyerLib.shared().start()
    }
    
    func track(price: Double, currency: String, productId: String) {
        let values: [String: Any] = [
            AFEventParamContentId: productId,
            AFEventParamContentType: "paidUser",
            AFEventParamRevenue: price,
            AFEventParamCurrency: currency,
        ]
        
        AppsFlyerLib.shared().logEvent(AFEventPurchase, withValues: values)
    }
}

// MARK: - AppsFlyerLibDelegate
extension AppsFlyerAdapter: AppsFlyerLibDelegate {
    
    func onConversionDataSuccess(_ conversionInfo: [AnyHashable : Any]) {
       
    }
    
    func onConversionDataFail(_ error: Error) {

    }
}

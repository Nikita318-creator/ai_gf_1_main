import UIKit

class MyGovnoSingltone {
    static let shared = MyGovnoSingltone()
    
    var selectedAICompanion: CharactersDataModel?
    var isExpectedPaywall: Bool = false
    var currentMessageFirst: Bool = false
    var voiceChatToggleOn: Bool = false
    var userLang = ""
    var countOfMessagesInOngoingChat: Int = 0

    var hasAIText: Bool {
        !BackendService.shared.currentData.aiText.isEmpty
    }
}

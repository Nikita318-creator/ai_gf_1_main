import UIKit

final class SplashViewController: UIViewController {

    var onFinish: (() -> Void)?

    private let waitForBackendData: Bool
    private let normalDelay: TimeInterval = 2.0
    private let pollInterval: TimeInterval = 1.0
    private let maxWaitTime: TimeInterval = 7.0

    private var elapsedTime: TimeInterval = 0
    private var pollTimer: Timer?
    private var fallbackWorkItem: DispatchWorkItem?
    private var didFinish = false

    init(waitForBackendData: Bool) {
        self.waitForBackendData = waitForBackendData
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stopTimers()
    }

    override func loadView() {
        self.view = SplashView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        if waitForBackendData {
            startPollingForBackendData()
        } else {
            startNormalTimer()
        }
    }

    private func startNormalTimer() {
        let workItem = DispatchWorkItem { [weak self] in
            self?.finishSplash()
        }
        fallbackWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + normalDelay, execute: workItem)
    }

    private func startPollingForBackendData() {
        if BackendService.shared.isBaseDataReady {
            finishSplash()
            return
        }

        let timer = Timer(timeInterval: pollInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.elapsedTime += self.pollInterval

            if BackendService.shared.isBaseDataReady || self.elapsedTime >= self.maxWaitTime {
                self.finishSplash()
            }
        }
        pollTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func finishSplash() {
        guard !didFinish else { return }
        didFinish = true
        stopTimers()
        onFinish?()
    }

    private func stopTimers() {
        pollTimer?.invalidate()
        pollTimer = nil
        fallbackWorkItem?.cancel()
        fallbackWorkItem = nil
    }
}

import UIKit
import StoreKit
import SnapKit

final class PaywallView: UIView {
    
    enum Constants {
        static let termsMainUrl = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
        static let privacyPolicyMainUrl = "https://sites.google.com/view/pprockstart666"
    }
    
    // MARK: - Properties
    
    var purchasedHandler: (() -> Void)?
    var onPaywallClosedHandler: (() -> Void)?
    weak var vc: UIViewController?
    
    private var selectedProductId: String = PaywallIDs.big {
        didSet {
            updateSelectionState()
        }
    }
    
    private let gradientLayer = CAGradientLayer()
    
    // MARK: - UI Elements
    
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.image = UIImage(named: !BackendService.shared.currentData.aiText.isEmpty ? "icon114" : "icon12")
        return imageView
    }()
    
    private let gradientOverlayView: UIView = {
        let view = UIView()
        return view
    }()
    
    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        button.setImage(UIImage(systemName: "xmark", withConfiguration: config), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        button.layer.cornerRadius = 18
        return button
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Unlock Deeper Interactions"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Unlimited chats and media — go as deep as you like"
        label.font = .systemFont(ofSize: 15, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // Cards
    private let weeklyCard = SubscriptionCardView(
        title: "Weekly Plan",
        badgeText: nil
    )
    
    private let yearlyCard = SubscriptionCardView(
        title: "Yearly Plan",
        badgeText: "BEST VALUE"
    )
    
    private lazy var cardsStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [weeklyCard, yearlyCard])
        stackView.axis = .vertical
        stackView.spacing = 18
        stackView.distribution = .fillEqually
        return stackView
    }()
    
    private let continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Continue", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = .white
        button.layer.cornerRadius = 26
        return button
    }()
    
    // Bottom Bar (Restore / Terms / Privacy)
    private let restoreButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Restore", for: .normal)
        button.setTitleColor(UIColor.white.withAlphaComponent(0.6), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 12, weight: .regular)
        return button
    }()
    
    private let termsButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Terms of Use", for: .normal)
        button.setTitleColor(UIColor.white.withAlphaComponent(0.6), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 12, weight: .regular)
        return button
    }()
    
    private let privacyButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Privacy Policy", for: .normal)
        button.setTitleColor(UIColor.white.withAlphaComponent(0.6), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 12, weight: .regular)
        return button
    }()
    
    private lazy var bottomLinksStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [termsButton, restoreButton, privacyButton])
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .equalSpacing
        return stackView
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupActions()
        configurePrices()
        updateSelectionState()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = gradientOverlayView.bounds
    }
    
    // MARK: - Setup Methods
    
    private func setupUI() {
        backgroundColor = .black
        
        addSubview(backgroundImageView)
        addSubview(gradientOverlayView)
        addSubview(closeButton)
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(cardsStackView)
        addSubview(continueButton)
        addSubview(bottomLinksStackView)
        addSubview(loadingIndicator)
        
        gradientLayer.colors = [
            UIColor.clear.cgColor,
            UIColor.black.withAlphaComponent(0.6).cgColor,
            UIColor.black.withAlphaComponent(0.95).cgColor
        ]
        gradientLayer.locations = [0.0, 0.4, 1.0]
        gradientOverlayView.layer.addSublayer(gradientLayer)
        
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        gradientOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        closeButton.snp.makeConstraints { make in
            make.top.equalTo(safeAreaLayoutGuide.snp.top).offset(12)
            make.trailing.equalToSuperview().inset(16)
            make.size.equalTo(36)
        }
        
        bottomLinksStackView.snp.makeConstraints { make in
            make.bottom.equalTo(safeAreaLayoutGuide.snp.bottom).inset(12)
            make.centerX.equalToSuperview()
        }
        
        continueButton.snp.makeConstraints { make in
            make.bottom.equalTo(bottomLinksStackView.snp.top).offset(-16)
            make.leading.trailing.equalToSuperview().inset(24)
            make.height.equalTo(54)
        }
        
        cardsStackView.snp.makeConstraints { make in
            make.bottom.equalTo(continueButton.snp.top).offset(-24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        weeklyCard.snp.makeConstraints { make in
            make.height.equalTo(72)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.bottom.equalTo(cardsStackView.snp.top).offset(-28)
            make.leading.trailing.equalToSuperview().inset(24)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.bottom.equalTo(subtitleLabel.snp.top).offset(-8)
            make.leading.trailing.equalToSuperview().inset(24)
        }
        
        loadingIndicator.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }
    
    private func setupActions() {
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        continueButton.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
        restoreButton.addTarget(self, action: #selector(restorePurchaseTapped), for: .touchUpInside)
        termsButton.addTarget(self, action: #selector(termsTapped), for: .touchUpInside)
        privacyButton.addTarget(self, action: #selector(privacyTapped), for: .touchUpInside)
        
        weeklyCard.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(weeklyCardTapped)))
        yearlyCard.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(yearlyCardTapped)))
    }
    
    // MARK: - Price Fetching
    
    func refreshPrices() {
        configurePrices()
    }
    
    private func configurePrices() {
        let weeklyProduct = getProduct(for: PaywallIDs.small)
        let yearlyProduct = getProduct(for: PaywallIDs.big)
        
        let weeklyPrice = weeklyProduct?.displayPrice ?? "--"
        let yearlyPrice = yearlyProduct?.displayPrice ?? "--"
        
        weeklyCard.setPrice(mainPrice: "\(weeklyPrice)", period: "/ week", equivalentPerWeek: nil)
        
        let yearlyPerWeekText: String?
        if let yearlyProduct {
            let perWeekDecimal = yearlyProduct.price / Decimal(52)
            let formattedPerWeek = yearlyProduct.priceFormatStyle.format(perWeekDecimal)
            yearlyPerWeekText = "Just \(formattedPerWeek) / week"
        } else {
            yearlyPerWeekText = nil
        }
        
        yearlyCard.setPrice(mainPrice: "\(yearlyPrice)", period: "/ year", equivalentPerWeek: yearlyPerWeekText)
    }
    
    private func getProduct(for currentProductId: String) -> Product? {
        AppHudAdapter.shared.getProducts().first(where: { $0.id == currentProductId })
    }
    
    // MARK: - Selection State
    
    private func updateSelectionState() {
        weeklyCard.setSelected(selectedProductId == PaywallIDs.small)
        yearlyCard.setSelected(selectedProductId == PaywallIDs.big)
    }
    
    // MARK: - User Actions
    
    @objc private func weeklyCardTapped() {
        selectedProductId = PaywallIDs.small
    }
    
    @objc private func yearlyCardTapped() {
        selectedProductId = PaywallIDs.big
    }
    
    @objc private func closeTapped() {
        onPaywallClosedHandler?()
        self.removeFromSuperview()
    }
    
    @objc private func continueTapped() {
        purchaseSubsInAppStore(productIdentifier: selectedProductId)
    }
    
    @objc private func termsTapped() {
        openUrl(Constants.termsMainUrl)
    }
    
    @objc private func privacyTapped() {
        openUrl(Constants.privacyPolicyMainUrl)
    }
    
    private func openUrl(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
    
    // MARK: - Purchases & Restore
    
    private func purchaseSubsInAppStore(productIdentifier: String) {
        showLoadingIndicator()
        
        AppHudAdapter.shared.purchase(productId: productIdentifier) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .error:
                    self?.hideLoadingIndicator()
                case .paid, .restoredOld:
                    AppsFlyerAdapter.shared.track(
                        price: 8,
                        currency: "USD",
                        productId: productIdentifier
                    )
                    
                    self?.purchasedHandler?()
                    self?.hideLoadingIndicator()
                    self?.onPaywallClosedHandler?()
                }
            }
        }
    }
    
    @objc private func restorePurchaseTapped() {
        showLoadingIndicator()
        
        AppHudAdapter.shared.restorePurchases() { [weak self] result in
            DispatchQueue.main.async {
                self?.hideLoadingIndicator()
                switch result {
                case .error: break
                case .paid, .restoredOld:
                    self?.onPaywallClosedHandler?()
                }
            }
        }
    }
    
    // MARK: - Loading Indicator
    
    private func showLoadingIndicator() {
        loadingIndicator.startAnimating()
        isUserInteractionEnabled = false
    }
    
    private func hideLoadingIndicator() {
        loadingIndicator.stopAnimating()
        isUserInteractionEnabled = true
    }
}

// MARK: - Helper SubscriptionCardView

private final class SubscriptionCardView: UIView {
    
    private let cardContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        view.layer.cornerRadius = 16
        view.layer.borderWidth = 2
        view.layer.borderColor = UIColor.clear.cgColor
        return view
    }()
    
    private let titleBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.9)
        label.textAlignment = .center
        label.layer.cornerRadius = 6
        label.clipsToBounds = true
        return label
    }()
    
    private let mainPriceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .white
        return label
    }()
    
    private let periodLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.75)
        return label
    }()
    
    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 10, weight: .bold)
        label.textColor = .black
        label.backgroundColor = UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0) // Gold
        label.textAlignment = .center
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        return label
    }()
    
    private let equivalentPerWeekLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = UIColor(red: 1.0, green: 0.8, blue: 0.0, alpha: 1.0) // Gold
        label.textAlignment = .right
        label.isHidden = true
        return label
    }()
    
    private lazy var leftPriceStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [mainPriceLabel, periodLabel])
        stack.axis = .horizontal
        stack.spacing = 4
        stack.alignment = .firstBaseline
        return stack
    }()
    
    private lazy var rightStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [badgeLabel, equivalentPerWeekLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.alignment = .trailing
        return stack
    }()
    
    init(title: String, badgeText: String?) {
        super.init(frame: .zero)
        titleBadgeLabel.text = "  \(title.uppercased())  "
        
        if let badgeText = badgeText {
            badgeLabel.text = "  \(badgeText)  "
            badgeLabel.isHidden = false
        } else {
            badgeLabel.isHidden = true
        }
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        backgroundColor = .clear
        clipsToBounds = false
        
        addSubview(cardContainerView)
        cardContainerView.addSubview(leftPriceStackView)
        cardContainerView.addSubview(rightStackView)
        addSubview(titleBadgeLabel)
        
        cardContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        titleBadgeLabel.snp.makeConstraints { make in
            make.leading.equalTo(cardContainerView.snp.leading).offset(14)
            make.centerY.equalTo(cardContainerView.snp.top)
            make.height.equalTo(20)
        }
        
        leftPriceStackView.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(2)
            make.leading.equalToSuperview().offset(16)
        }
        
        rightStackView.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(2)
            make.trailing.equalToSuperview().inset(16)
            make.leading.greaterThanOrEqualTo(leftPriceStackView.snp.trailing).offset(8)
        }
        
        badgeLabel.snp.makeConstraints { make in
            make.height.equalTo(18)
        }
    }
    
    func setPrice(mainPrice: String, period: String, equivalentPerWeek: String?) {
        mainPriceLabel.text = mainPrice
        periodLabel.text = period
        
        if let equivalentPerWeek, !equivalentPerWeek.isEmpty {
            equivalentPerWeekLabel.text = equivalentPerWeek
            equivalentPerWeekLabel.isHidden = false
        } else {
            equivalentPerWeekLabel.text = nil
            equivalentPerWeekLabel.isHidden = true
        }
    }
    
    func setSelected(_ isSelected: Bool) {
        if isSelected {
            cardContainerView.layer.borderColor = UIColor.systemPink.cgColor
            cardContainerView.backgroundColor = UIColor.systemPink.withAlphaComponent(0.2)
            titleBadgeLabel.textColor = .systemPink
        } else {
            cardContainerView.layer.borderColor = UIColor.clear.cgColor
            cardContainerView.backgroundColor = UIColor.white.withAlphaComponent(0.12)
            titleBadgeLabel.textColor = .white
        }
    }
}

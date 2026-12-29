import UIKit
import SnapKit

enum PathBase {
    static let path = "HttpsNo"
}

final class HomeViewController: UIViewController {

    // MARK: - Sections Enum

    private enum Section: Int, CaseIterable {
        case questBanner = 0
        case characters = 1
    }

    // MARK: - Categories Enum

    private enum CategoryType: Int, CaseIterable {
        case lifelike = 0
        case anime
        case experienced
        case drama

        var title: String {
            switch self {
            case .lifelike: return "Lifelike"
            case .anime: return "Anime"
            case .experienced: return "Experienced"
            case .drama: return "Drama"
            }
        }

        ///  ID ботов для каждой категории
        var allowedIDs: Set<Int> {
            switch self {
            case .lifelike:
                return [27, 1, 28, 2, 3, 4]
            case .anime:
                return [11, 29, 30, 12, 31, 32]
            case .experienced:
                return [34, 35, 36]
            case .drama:
                return [33]
            }
        }

        var allowedIDs2: Set<Int> {
            switch self {
            case .lifelike:
                return Set(0...10)
            case .anime:
                return Set(11...20)
            case .experienced:
                return Set(21...25)
            case .drama:
                return [26]
            }
        }
    }

    // MARK: - Constants

    private enum Constants {
        static let hasSeenSwipeHintKey = "hasSeenSwipeHintKey"
        static let hasCompletedOnboardingKey = "hasCompletedOnboardingKey"
    }

    private var shouldShowQuestBanner: Bool {
        BackendService.shared.currentData.aiText.isEmpty
    }

    // MARK: - Data

    private lazy var allRoles: [RoleModel] = getRandomAvatars()
    private var filteredRoles: [RoleModel] = []
    private var storedRightBarButtonItems: [UIBarButtonItem]?
    private var currentCategory: CategoryType = .lifelike
    private lazy var sizingCell = InstagramFeedCell(frame: .zero)
    private lazy var sizingBannerCell = ChronosQuestBannerCell(frame: .zero)

    // MARK: - UI Elements

    let paywallView = PaywallView()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 8
        layout.minimumInteritemSpacing = 0
        layout.sectionInset = UIEdgeInsets(top: 8, left: 0, bottom: 24, right: 0)

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = BasePalitColors.background
        cv.isPagingEnabled = false
        cv.showsVerticalScrollIndicator = true
        cv.contentInsetAdjustmentBehavior = .automatic
        cv.register(ChronosQuestBannerCell.self, forCellWithReuseIdentifier: ChronosQuestBannerCell.reuseIdentifier)
        cv.register(InstagramFeedCell.self, forCellWithReuseIdentifier: InstagramFeedCell.reuseIdentifier)
        cv.delegate = self
        cv.dataSource = self
        return cv
    }()

    // Кнопка переключения категорий
    private lazy var categoryMenuButton: UIButton = {
        var config = UIButton.Configuration.tinted()
        config.baseBackgroundColor = BasePalitColors.primary
        config.baseForegroundColor = BasePalitColors.primary
        config.cornerStyle = .capsule
        config.buttonSize = .small
        config.image = UIImage(systemName: "chevron.down")
        config.imagePlacement = .trailing
        config.imagePadding = 6

        config.contentInsets = NSDirectionalEdgeInsets(
            top: 4,
            leading: 12,
            bottom: 4,
            trailing: 10
        )

        let button = UIButton(configuration: config)
        button.showsMenuAsPrimaryAction = true

        button.titleLabel?.numberOfLines = 1
        button.titleLabel?.lineBreakMode = .byTruncatingTail

        button.frame = CGRect(x: 0, y: 0, width: 135, height: 32)
        button.snp.makeConstraints { make in
            make.width.equalTo(135)
            make.height.equalTo(32)
        }

        return button
    }()

    // Ненавязчивая всплывашка с подсказкой
    private let hintToastView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.cardBackground.withAlphaComponent(0.95)
        view.layer.cornerRadius = 20
        view.layer.borderWidth = 1
        view.layer.borderColor = BasePalitColors.primary.cgColor
        view.clipsToBounds = true
        view.alpha = 0
        return view
    }()

    private let hintIconImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .bold)
        iv.image = UIImage(systemName: "arrow.down", withConfiguration: config)?
            .withTintColor(BasePalitColors.primary, renderingMode: .alwaysOriginal)
        iv.contentMode = .scaleAspectFit
        return iv
    }()

    private let hintLabel: UILabel = {
        let label = UILabel()
        label.text = "Scroll down to see more"
        label.textColor = BasePalitColors.textPrimary
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        return label
    }()

    private var hintTopConstraint: Constraint?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        filterRoles(for: .lifelike, animated: false)
        setupUI()
        setupNavigationBar()
        iPadCheck()
        
        if !UserDefaults.standard.bool(forKey: Constants.hasCompletedOnboardingKey) {
            UserDefaults.standard.set(true, forKey: Constants.hasCompletedOnboardingKey)
            tabBarController?.tabBar.isHidden = true
            navigationController?.setNavigationBarHidden(true, animated: false)
            displaySubscriptionPaywall()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        showHintIfNeeded()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        collectionView.collectionViewLayout.invalidateLayout()
    }

    private func displaySubscriptionPaywall() {
        paywallView.vc = self
        
        view.addSubview(paywallView)

        paywallView.snp.remakeConstraints { makeContainer in
            makeContainer.edges.equalToSuperview()
        }
        
        paywallView.onPaywallClosedHandler = { [weak self] in
            guard let self else { return }
            tabBarController?.tabBar.isHidden = false
            navigationController?.setNavigationBarHidden(false, animated: false)
        }
    }
    
    private func getRandomAvatars() -> [RoleModel] {
        let random = Bool.random()
        if BackendService.shared.currentData.aiText.isEmpty {
            return RoleModel.mockRoles
        } else if random {
            return RoleModel.mockRoles2
        } else {
            return RoleModel.mockRoles2
        }
    }

    // MARK: - UI Setup

    private func setupUI() {
        view.backgroundColor = BasePalitColors.background
        view.addSubview(collectionView)

        collectionView.snp.makeConstraints { make in
            make.top.bottom.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }

        setupHintToast()
    }

    private func setupHintToast() {
        view.addSubview(hintToastView)
        hintToastView.addSubview(hintIconImageView)
        hintToastView.addSubview(hintLabel)

        hintToastView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            self.hintTopConstraint = make.top.equalTo(view.safeAreaLayoutGuide).offset(-60).constraint
            make.height.equalTo(40)
        }

        hintIconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.size.equalTo(16)
        }

        hintLabel.snp.makeConstraints { make in
            make.leading.equalTo(hintIconImageView.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
        }
    }

    // MARK: - Category Filtering & Menu Logic

    private func updateCategoryMenu() {
        let actions = CategoryType.allCases.map { category in
            UIAction(
                title: category.title,
                state: category == currentCategory ? .on : .off
            ) { [weak self] _ in
                self?.dismissHint()
                self?.filterRoles(for: category, animated: true)
            }
        }

        categoryMenuButton.menu = UIMenu(title: "Select Category", children: actions)

        var config = categoryMenuButton.configuration
        var attributedTitle = AttributedString(currentCategory.title)
        attributedTitle.font = .systemFont(ofSize: 13, weight: .bold)
        config?.attributedTitle = attributedTitle
        categoryMenuButton.configuration = config
    }

    private func filterRoles(for category: CategoryType, animated: Bool = true) {
        currentCategory = category
        let targetIDs = BackendService.shared.currentData.aiText.isEmpty ? category.allowedIDs : category.allowedIDs2
        filteredRoles = allRoles.filter { targetIDs.contains($0.id) }

        updateCategoryMenu()
        collectionView.reloadData()

        if shouldShowQuestBanner {
            collectionView.scrollToItem(
                at: IndexPath(row: 0, section: Section.questBanner.rawValue),
                at: .top,
                animated: animated
            )
        } else if !filteredRoles.isEmpty {
            collectionView.scrollToItem(
                at: IndexPath(row: 0, section: Section.characters.rawValue),
                at: .top,
                animated: animated
            )
        }
    }

    // MARK: - Onboarding & Paywall Logic

    private func checkFirstLaunchAndShowOnboarding() {
        guard !UserDefaults.standard.bool(forKey: Constants.hasCompletedOnboardingKey) else { return }

        let onboardingVC = OnboardingVC()
        onboardingVC.modalPresentationStyle = .fullScreen
        onboardingVC.isModalInPresentation = true

        onboardingVC.onbordingFinishedHandler = {
            onboardingVC.dismiss(animated: true)
        }

        present(onboardingVC, animated: false)
    }

    private func presentPaywall() {
        setNavigationBarButtonsHidden(true)

        let paywallView = PaywallView()
        paywallView.vc = self

        paywallView.onPaywallClosedHandler = { [weak self] in
            guard let self = self else { return }
            self.setNavigationBarButtonsHidden(false)
            paywallView.removeFromSuperview()
        }

        view.addSubview(paywallView)

        paywallView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: - Hint Logic

    private func showHintIfNeeded() {
        guard !UserDefaults.standard.bool(forKey: Constants.hasSeenSwipeHintKey) else { return }

        hintTopConstraint?.update(offset: 16)
        UIView.animate(withDuration: 0.6, delay: 0.3, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.hintToastView.alpha = 1.0
            self.view.layoutIfNeeded()
        }
    }

    private func dismissHint() {
        guard hintToastView.alpha > 0 else { return }

        UserDefaults.standard.set(true, forKey: Constants.hasSeenSwipeHintKey)

        hintTopConstraint?.update(offset: -60)
        UIView.animate(withDuration: 0.4, animations: {
            self.hintToastView.alpha = 0.0
            self.view.layoutIfNeeded()
        })
    }

    // MARK: - Navigation Bar Setup

    private func setupNavigationBar() {
        let categoryContainer = UIView(frame: CGRect(x: 0, y: 0, width: 135, height: 32))
        categoryContainer.addSubview(categoryMenuButton)
        categoryMenuButton.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        let categoryItem = UIBarButtonItem(customView: categoryContainer)
        let buttons = [categoryItem]
        storedRightBarButtonItems = buttons
        navigationItem.rightBarButtonItems = buttons
    }

    private func setNavigationBarButtonsHidden(_ isHidden: Bool) {
        if isHidden {
            if navigationItem.rightBarButtonItems != nil {
                storedRightBarButtonItems = navigationItem.rightBarButtonItems
            }
            navigationItem.setRightBarButtonItems(nil, animated: false)
        } else {
            navigationItem.setRightBarButtonItems(storedRightBarButtonItems, animated: false)
        }
    }

    // MARK: - Actions

    @objc private func didTapChatButton() {
        let chatListVC = InstChatListViewController()
        navigationController?.pushViewController(chatListVC, animated: true)
    }

    @objc private func didTapSettingsButton() {
        let settingsVC = SettingsVC()
        navigationController?.pushViewController(settingsVC, animated: true)
    }

    // MARK: - iPad Helpers

    private func iPadCheck() {
        guard view.isIPad() else { return }

        hintLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        hintToastView.layer.cornerRadius = 24

        hintToastView.snp.updateConstraints { make in
            make.height.equalTo(48)
        }

        collectionView.reloadData()
    }
}

// MARK: - UICollectionViewDataSource & UICollectionViewDelegate

extension HomeViewController: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return Section.allCases.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        guard let sectionType = Section(rawValue: section) else { return 0 }
        switch sectionType {
        case .questBanner:
            return shouldShowQuestBanner ? 1 : 0
        case .characters:
            return filteredRoles.count
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let sectionType = Section(rawValue: indexPath.section) else {
            return UICollectionViewCell()
        }

        switch sectionType {
        case .questBanner:
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ChronosQuestBannerCell.reuseIdentifier,
                for: indexPath
            ) as? ChronosQuestBannerCell else {
                return UICollectionViewCell()
            }
            if view.isIPad() {
                cell.adaptForIPad()
            }
            return cell

        case .characters:
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: InstagramFeedCell.reuseIdentifier,
                for: indexPath
            ) as? InstagramFeedCell else {
                return UICollectionViewCell()
            }

            let role = filteredRoles[indexPath.row]
            cell.configure(with: role)

            if view.isIPad() {
                cell.adaptForIPad()
            }

            return cell
        }
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = collectionView.bounds.width
        guard width > 0, let sectionType = Section(rawValue: indexPath.section) else {
            return CGSize(width: max(width, 1), height: 200)
        }

        switch sectionType {
        case .questBanner:
            guard shouldShowQuestBanner else { return .zero }
            sizingBannerCell.frame = CGRect(x: 0, y: 0, width: width, height: 200)
            if view.isIPad() {
                sizingBannerCell.adaptForIPad()
            }
            let height = sizingBannerCell.calculatedHeight(for: width)
            return CGSize(width: width, height: height)

        case .characters:
            let role = filteredRoles[indexPath.row]
            sizingCell.frame = CGRect(x: 0, y: 0, width: width, height: 800)
            if view.isIPad() {
                sizingCell.adaptForIPad()
            }
            sizingCell.configure(with: role)
            let height = sizingCell.calculatedHeight(for: width)
            return CGSize(width: width, height: height)
        }
    }

    // MARK: - UIScrollViewDelegate

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        dismissHint()
    }

    // MARK: - Action on Tap

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        dismissHint()

        guard let sectionType = Section(rawValue: indexPath.section), sectionType == .characters else {
            return
        }

        let role = filteredRoles[indexPath.row]
        var selectedAssistant = CharactersUseCase().getAllConfigs().first(where: { $0.authorIcon == role.image })

        if selectedAssistant == nil {
            let selectedAssistantID = UUID().uuidString
            selectedAssistant = CharactersDataModel(
                id: selectedAssistantID,
                name: role.name,
                baseInfo: role.assistantInfo,
                authorIcon: role.image
            )
            if let selectedAssistant {
                CharactersUseCase().addConfig(selectedAssistant)
            }
            CharactersChatUseCase().addMessage(
                ChatRockStarDataModel(
                    authoreRole: "bot",
                    theMessage: BackendService.shared.currentData.aiText.isEmpty ? role.greetingMessage : role.greetingMessage2
                ),
                assistantId: selectedAssistantID
            )
        }

        MyGovnoSingltone.shared.selectedAICompanion = selectedAssistant
        MyGovnoSingltone.shared.currentMessageFirst = true

        let aiChatViewController = RockStarChatVC()
        aiChatViewController.modalPresentationStyle = .fullScreen
        aiChatViewController.isModalInPresentation = true
        present(aiChatViewController, animated: false)
    }
}

// MARK: - Chronos Quest Banner Cell

final class ChronosQuestBannerCell: UICollectionViewCell {

    static let reuseIdentifier = "ChronosQuestBannerCell"

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.cardBackground
        view.layer.cornerRadius = 20
        view.layer.borderWidth = 1
        view.layer.borderColor = BasePalitColors.separator.cgColor
        return view
    }()

    private let badgeView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.selectedOption
        view.layer.cornerRadius = 10
        return view
    }()

    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.text = "ALEX QUEST"
        label.textColor = BasePalitColors.link
        label.font = .systemFont(ofSize: 11, weight: .bold)
        return label
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Allies & Rivals Along the Path"
        label.textColor = BasePalitColors.textPrimary
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.numberOfLines = 0
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Here you can talk with characters you have met or will meet along Alex's quest against the dark sorcerer."
        label.textColor = BasePalitColors.textSecondary
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.numberOfLines = 0
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        contentView.backgroundColor = .clear
        contentView.addSubview(cardView)

        cardView.addSubview(badgeView)
        badgeView.addSubview(badgeLabel)
        cardView.addSubview(titleLabel)
        cardView.addSubview(subtitleLabel)
    }

    private func setupConstraints() {
        cardView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(4)
            make.bottom.equalToSuperview().offset(-4)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }

        badgeView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview().offset(14)
        }

        badgeLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(4)
            make.leading.trailing.equalToSuperview().inset(8)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(badgeView.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(14)
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(6)
            make.leading.trailing.equalToSuperview().inset(14)
            make.bottom.equalToSuperview().offset(-14)
        }
    }

    func adaptForIPad() {
        badgeLabel.font = .systemFont(ofSize: 13, weight: .bold)
        titleLabel.font = .systemFont(ofSize: 22, weight: .bold)
        subtitleLabel.font = .systemFont(ofSize: 17, weight: .regular)
    }

    func calculatedHeight(for totalWidth: CGFloat) -> CGFloat {
        layoutIfNeeded()
        let size = cardView.systemLayoutSizeFitting(
            CGSize(width: max(totalWidth - 32, 1), height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return size.height + 8
    }
}

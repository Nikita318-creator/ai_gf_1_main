import UIKit
import SnapKit

final class InstagramFeedCell: UICollectionViewCell {

    static let reuseIdentifier = "InstagramFeedCell"

    // MARK: - UI Components

    private let containerCardView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.cardBackground
        view.layer.cornerRadius = 24
        view.layer.borderWidth = 1.5
        view.layer.borderColor = BasePalitColors.separator.cgColor
        view.clipsToBounds = true
        return view
    }()

    private let mainImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = BasePalitColors.unselectedOption
        return iv
    }()

    private let detailsContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.cardBackground
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = BasePalitColors.textPrimary
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.numberOfLines = 1
        return label
    }()

    private let roleBadgeView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.selectedOption
        view.layer.cornerRadius = 10
        return view
    }()

    private let roleLabel: UILabel = {
        let label = UILabel()
        label.textColor = BasePalitColors.link
        label.font = .systemFont(ofSize: 12, weight: .semibold)
        label.numberOfLines = 1
        return label
    }()

    private let bioLabel: UILabel = {
        let label = UILabel()
        label.textColor = BasePalitColors.textSecondary
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.numberOfLines = 0
        return label
    }()

    private let actionButtonView: UIView = {
        let view = UIView()
        view.backgroundColor = BasePalitColors.primaryButtonBackground
        view.layer.cornerRadius = 14
        return view
    }()

    private let actionButtonLabel: UILabel = {
        let label = UILabel()
        label.text = !BackendService.shared.currentData.aiText.isEmpty ? "Start Chatting" : "Talk Along Quest"
        label.textColor = BasePalitColors.pureWhite
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textAlignment = .center
        return label
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        mainImageView.image = nil
        nameLabel.text = nil
        roleLabel.text = nil
        bioLabel.text = nil
    }

    // MARK: - Setup UI

    private func setupViews() {
        contentView.backgroundColor = .clear
        contentView.addSubview(containerCardView)

        containerCardView.addSubview(mainImageView)
        containerCardView.addSubview(detailsContainerView)

        detailsContainerView.addSubview(nameLabel)
        detailsContainerView.addSubview(roleBadgeView)
        roleBadgeView.addSubview(roleLabel)
        detailsContainerView.addSubview(bioLabel)
        detailsContainerView.addSubview(actionButtonView)
        actionButtonView.addSubview(actionButtonLabel)
    }

    private func setupConstraints() {
        containerCardView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.bottom.equalToSuperview().offset(-8)
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }

        mainImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(containerCardView.snp.width)
        }

        detailsContainerView.snp.makeConstraints { make in
            make.top.equalTo(mainImageView.snp.bottom)
            make.leading.trailing.bottom.equalToSuperview()
        }

        nameLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(14)
            make.leading.equalToSuperview().offset(16)
            make.trailing.lessThanOrEqualTo(roleBadgeView.snp.leading).offset(-8)
        }

        roleBadgeView.snp.makeConstraints { make in
            make.centerY.equalTo(nameLabel)
            make.trailing.equalToSuperview().offset(-16)
        }

        roleLabel.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(5)
            make.leading.trailing.equalToSuperview().inset(10)
        }

        bioLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(8)
            make.leading.trailing.equalToSuperview().inset(16)
        }

        actionButtonView.snp.makeConstraints { make in
            make.top.equalTo(bioLabel.snp.bottom).offset(14)
            make.leading.trailing.equalToSuperview().inset(16)
            make.bottom.equalToSuperview().offset(-16)
            make.height.equalTo(46)
        }

        actionButtonLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    // MARK: - Configuration & Sizing

    func configure(with role: RoleModel) {
        mainImageView.image = UIImage(named: role.image)
        nameLabel.text = role.name
        roleLabel.text = role.roleTitle.uppercased()
        bioLabel.text = role.bio
    }

    func adaptForIPad() {
        nameLabel.font = .systemFont(ofSize: 28, weight: .bold)
        roleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        bioLabel.font = .systemFont(ofSize: 18, weight: .regular)
        actionButtonLabel.font = .systemFont(ofSize: 18, weight: .bold)

        actionButtonView.snp.updateConstraints { make in
            make.height.equalTo(56)
        }
    }

    func calculatedHeight(for cardWidth: CGFloat) -> CGFloat {
        layoutIfNeeded()
        let imageHeight = cardWidth
        let textAreaSize = detailsContainerView.systemLayoutSizeFitting(
            CGSize(width: cardWidth, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        return imageHeight + textAreaSize.height + 16
    }
}

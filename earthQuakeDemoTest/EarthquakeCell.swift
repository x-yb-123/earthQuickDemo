import UIKit

/// UITableViewCell for displaying earthquake information
class EarthquakeCell: UITableViewCell {
    
    /// Reuse identifier for the cell
    static let reuseIdentifier = "EarthquakeCell"
    
    /// Label displaying earthquake magnitude
    private let magnitudeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textAlignment = .center
        label.layer.cornerRadius = 8
        label.layer.masksToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Label displaying earthquake location
    private let placeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Label displaying earthquake time
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Stack view for arranging place and time labels
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    /// Initializes the cell with style and reuse identifier
    /// - Parameters:
    ///   - style: Cell style
    ///   - reuseIdentifier: Reuse identifier string
    override init(style: UITableViewCell.CellStyle,
                  reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }
    
    /// Unavailable initializer - use init(style:reuseIdentifier:) instead
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// Configures the view hierarchy and constraints
    private func setupViews() {
        contentView.addSubview(magnitudeLabel)
        contentView.addSubview(stackView)
        stackView.addArrangedSubview(placeLabel)
        stackView.addArrangedSubview(timeLabel)
        
        NSLayoutConstraint.activate([
            magnitudeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            magnitudeLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            magnitudeLabel.widthAnchor.constraint(equalToConstant: 56),
            magnitudeLabel.heightAnchor.constraint(equalToConstant: 40),
            
            stackView.leadingAnchor.constraint(equalTo: magnitudeLabel.trailingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    /// Configures the cell with earthquake data
    /// - Parameter earthquake: EarthquakeFeature to display
    func configure(with earthquake: EarthquakeFeature) {
        let properties = earthquake.properties
        
        magnitudeLabel.text = String(format: "%.1f", properties.mag)
        
        if properties.isMajor {
            magnitudeLabel.backgroundColor = .systemRed
            magnitudeLabel.textColor = .white
            contentView.backgroundColor = UIColor.systemRed.withAlphaComponent(0.1)
        } else {
            magnitudeLabel.backgroundColor = .systemBlue
            magnitudeLabel.textColor = .white
            contentView.backgroundColor = .white
        }
        
        placeLabel.text = properties.place
        timeLabel.text = properties.formattedTime
    }
}

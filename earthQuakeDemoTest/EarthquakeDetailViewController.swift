import UIKit
import MapKit

/// View controller displaying detailed information about a single earthquake
class EarthquakeDetailViewController: UIViewController {
    
    /// The earthquake to display details for
    private let earthquake: EarthquakeFeature
    /// Map view showing earthquake location
    private let mapView = MKMapView()
    /// Container view for information labels
    private let infoView = UIView()
    
    /// Label displaying earthquake magnitude
    private let magnitudeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Label displaying earthquake location
    private let placeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.numberOfLines = 0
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
    
    /// Label displaying earthquake coordinates
    private let coordinatesLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// Initializes the detail view controller with an earthquake
    /// - Parameter earthquake: EarthquakeFeature to display
    init(earthquake: EarthquakeFeature) {
        self.earthquake = earthquake
        super.init(nibName: nil, bundle: nil)
    }
    
    /// Unavailable initializer - use init(earthquake:) instead
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    /// Called after the controller's view is loaded into memory
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        configureMap()
        configureInfoView()
    }
    
    /// Configures the view hierarchy and constraints
    private func setupViews() {
        title = "Earthquake Details"
        view.backgroundColor = .systemBackground
        
        mapView.translatesAutoresizingMaskIntoConstraints = false
        mapView.mapType = .standard
        mapView.isZoomEnabled = true
        mapView.isScrollEnabled = true
        view.addSubview(mapView)
        
        infoView.translatesAutoresizingMaskIntoConstraints = false
        infoView.backgroundColor = .systemBackground
        infoView.layer.cornerRadius = 16
        infoView.layer.shadowColor = UIColor.black.cgColor
        infoView.layer.shadowOpacity = 0.1
        infoView.layer.shadowOffset = CGSize(width: 0, height: -2)
        infoView.layer.shadowRadius = 8
        view.addSubview(infoView)
        
        infoView.addSubview(magnitudeLabel)
        infoView.addSubview(placeLabel)
        infoView.addSubview(timeLabel)
        infoView.addSubview(coordinatesLabel)
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            infoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            infoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            infoView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            infoView.heightAnchor.constraint(greaterThanOrEqualToConstant: 120),
            
            magnitudeLabel.topAnchor.constraint(equalTo: infoView.topAnchor, constant: 16),
            magnitudeLabel.leadingAnchor.constraint(equalTo: infoView.leadingAnchor, constant: 16),
            
            placeLabel.topAnchor.constraint(equalTo: magnitudeLabel.bottomAnchor, constant: 8),
            placeLabel.leadingAnchor.constraint(equalTo: infoView.leadingAnchor, constant: 16),
            placeLabel.trailingAnchor.constraint(equalTo: infoView.trailingAnchor, constant: -16),
            
            timeLabel.topAnchor.constraint(equalTo: placeLabel.bottomAnchor, constant: 4),
            timeLabel.leadingAnchor.constraint(equalTo: infoView.leadingAnchor, constant: 16),
            
            coordinatesLabel.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 4),
            coordinatesLabel.leadingAnchor.constraint(equalTo: infoView.leadingAnchor, constant: 16),
            coordinatesLabel.bottomAnchor.constraint(equalTo: infoView.bottomAnchor, constant: -16)
        ])
    }
    
    /// Configures the map view with earthquake location
    private func configureMap() {
        let coordinate = CLLocationCoordinate2D(
            latitude: earthquake.geometry.latitude,
            longitude: earthquake.geometry.longitude
        )
        
        let annotation = MKPointAnnotation()
        annotation.coordinate = coordinate
        annotation.title = earthquake.properties.place
        annotation.subtitle = String(format: "Magnitude: %.1f", earthquake.properties.mag)
        mapView.addAnnotation(annotation)
        
        let region = MKCoordinateRegion(
            center: coordinate,
            latitudinalMeters: 500000,
            longitudinalMeters: 500000
        )
        mapView.setRegion(region, animated: true)
    }
    
    /// Configures the info view with earthquake details
    private func configureInfoView() {
        let properties = earthquake.properties
        
        magnitudeLabel.text = String(format: "M %.1f", properties.mag)
        magnitudeLabel.textColor = properties.isMajor ? .systemRed : .systemBlue
        
        placeLabel.text = properties.place
        timeLabel.text = "Time: \(properties.formattedTime)"
        
        let lat = String(format: "%.4f", earthquake.geometry.latitude)
        let lon = String(format: "%.4f", earthquake.geometry.longitude)
        coordinatesLabel.text = "Coordinates: \(lat), \(lon)"
    }
}

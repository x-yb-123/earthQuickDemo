import Foundation
import Combine

/// ViewModel class managing earthquake data and state for the UI
public class EarthquakeViewModel {
    
    /// Service for fetching earthquake data
    private let service: EarthquakeServiceProtocol
    
    /// Published array of earthquake features
    @Published public private(set) var earthquakes: [EarthquakeFeature] = []
    /// Published loading state indicator
    @Published public private(set) var isLoading: Bool = false
    /// Published error state
    @Published public private(set) var error: Error?
    
    /// Initializes the ViewModel with a service
    /// - Parameter service: EarthquakeServiceProtocol implementation (defaults to EarthquakeService)
    public init(service: EarthquakeServiceProtocol = EarthquakeService()) {
        self.service = service
    }
    
    /// Triggers fetching earthquake data from the service
    public func fetchEarthquakes() {
        isLoading = true
        error = nil
        
        service.fetchEarthquakes { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let earthquakes):
                    self?.earthquakes = earthquakes
                case .failure(let error):
                    self?.error = error
                }
            }
        }
    }
    
    /// Returns the number of earthquakes
    public var numberOfEarthquakes: Int {
        earthquakes.count
    }
    
    /// Returns the earthquake at the specified index
    /// - Parameter index: Index of the earthquake to retrieve
    /// - Returns: EarthquakeFeature at the index, or nil if index is out of bounds
    public func earthquake(at index: Int) -> EarthquakeFeature? {
        guard index >= 0 && index < earthquakes.count else {
            return nil
        }
        return earthquakes[index]
    }
    
    /// Returns earthquakes sorted by magnitude in descending order
    /// - Returns: Array of EarthquakeFeature sorted by magnitude (highest first)
    public func sortedEarthquakes() -> [EarthquakeFeature] {
        earthquakes.sorted { $0.properties.mag > $1.properties.mag }
    }
}

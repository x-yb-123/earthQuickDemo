import Foundation

/// Protocol defining the interface for earthquake data fetching
public protocol EarthquakeServiceProtocol {
    /// Fetches earthquake data from the USGS API
    /// - Parameter completion: Completion handler returning result with array of EarthquakeFeature or error
    func fetchEarthquakes(completion: @escaping (Result<[EarthquakeFeature], Error>) -> Void)
}

/// Service class responsible for fetching earthquake data from USGS API
public class EarthquakeService: EarthquakeServiceProtocol {
    
    /// USGS API endpoint URL string for earthquake data
    private let urlString = "https://earthquake.usgs.gov/fdsnws/event/1/query?format=geojson&starttime=2023-01-01&endtime=2024-01-01&minmagnitude=7"
    
    /// URLSession used for network requests
    private let session: URLSession
    
    /// Initializes the service with a URLSession
    /// - Parameter session: URLSession instance (defaults to shared session)
    public init(session: URLSession = .shared) {
        self.session = session
    }
    
    /// Fetches earthquake data from the USGS API
    /// - Parameter completion: Completion handler returning result with array of EarthquakeFeature or error
    public func fetchEarthquakes(completion: @escaping (Result<[EarthquakeFeature], Error>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(NetworkError.invalidURL))
            return
        }
        
        let task = session.dataTask(with: url) { [weak self] data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.noData))
                return
            }
            
            self?.decodeResponse(data: data, completion: completion)
        }
        
        task.resume()
    }
    
    /// Decodes the JSON response data into EarthquakeResponse
    /// - Parameters:
    ///   - data: Raw data from the network response
    ///   - completion: Completion handler with decoded features or error
    private func decodeResponse(data: Data, completion: @escaping (Result<[EarthquakeFeature], Error>) -> Void) {
        do {
            let response = try JSONDecoder().decode(EarthquakeResponse.self, from: data)
            completion(.success(response.features))
        } catch {
            completion(.failure(NetworkError.decodingError))
        }
    }
}

/// Enumeration of possible network errors
public enum NetworkError: Error, Equatable {
    /// Invalid URL error
    case invalidURL
    /// No data received error
    case noData
    /// JSON decoding error
    case decodingError
    
    /// Human-readable description of the error
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .noData:
            return "No data received"
        case .decodingError:
            return "Failed to decode response"
        }
    }
}

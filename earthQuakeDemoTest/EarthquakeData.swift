import Foundation

/// Represents an earthquake feature from the USGS API response
public struct EarthquakeFeature: Codable {
    /// Feature type (usually "Feature")
    public let type: String
    /// Earthquake properties containing magnitude, location, time, etc.
    public let properties: EarthquakeProperties
    /// Geometric coordinates of the earthquake
    public let geometry: EarthquakeGeometry
    /// Unique identifier for the earthquake
    public let id: String
}

/// Contains detailed properties of an earthquake
public struct EarthquakeProperties: Codable {
    /// Magnitude of the earthquake
    public let mag: Double
    /// Location description where the earthquake occurred
    public let place: String
    /// Timestamp of the earthquake (in milliseconds since Unix epoch)
    public let time: TimeInterval
    /// URL to the USGS event page
    public let url: String
    /// URL to detailed event information
    public let detail: String
    /// Type of seismic event
    public let type: String
    
    /// Formats the timestamp into a human-readable date string
    public var formattedTime: String {
        let date = Date(timeIntervalSince1970: time / 1000)
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    /// Determines if the earthquake is considered a major event (magnitude ≥ 7.5)
    public var isMajor: Bool {
        mag >= 7.5
    }
}

/// Represents the geographic location of an earthquake
public struct EarthquakeGeometry: Codable {
    /// Geometry type (usually "Point")
    let type: String
    /// Coordinates array [longitude, latitude, depth]
    let coordinates: [Double]
    
    /// Latitude coordinate extracted from coordinates array
    public var latitude: Double {
        coordinates[1]
    }
    
    /// Longitude coordinate extracted from coordinates array
    public var longitude: Double {
        coordinates[0]
    }
}

/// Top-level response structure from the USGS earthquake API
public struct EarthquakeResponse: Codable {
    /// Response type (usually "FeatureCollection")
    public let type: String
    /// Metadata about the API response
    public let metadata: EarthquakeMetadata
    /// Array of earthquake features
    public let features: [EarthquakeFeature]
}

/// Contains metadata information about the API response
public struct EarthquakeMetadata: Codable {
    /// Timestamp when the response was generated
    let generated: TimeInterval
    /// URL of the API request
    let url: String
    /// Title of the response
    let title: String
    /// HTTP status code
    let status: Int
    /// API version
    let api: String
    /// Number of earthquake features returned
    public let count: Int
}

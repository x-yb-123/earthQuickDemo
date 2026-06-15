//
//  EarthquakeModelTests.swift
//  earthQuakeDemoTestTests
//
//  Created by gongrui on 2026/6/14.
//

import Testing
import Foundation
import earthQuakeDemoTest

/// Tests for Earthquake model types including EarthquakeProperties, EarthquakeGeometry,
/// EarthquakeFeature, EarthquakeResponse, and NetworkError.
struct EarthquakeModelTests {

    // MARK: - EarthquakeProperties Tests

    /// Tests that formattedTime property correctly formats timestamp into readable date string
    @Test
    func testFormattedTime() throws {
        let json = """
        {
            "mag": 7.5,
            "place": "Test Place",
            "time": 1704067200000,
            "url": "https://example.com",
            "detail": "https://example.com/detail",
            "type": "earthquake"
        }
        """

        let properties = try JSONDecoder().decode(EarthquakeProperties.self, from: json.data(using: .utf8)!)
        let formattedTime = properties.formattedTime

        #expect(formattedTime.contains("2024"))
    }

    /// Tests that isMajor returns false when magnitude is less than 7.5
    @Test
    func testIsMajor_WhenMagLessThan7_5() throws {
        let json = """
        {
            "mag": 7.4,
            "place": "Test Place",
            "time": 1704067200000,
            "url": "https://example.com",
            "detail": "https://example.com/detail",
            "type": "earthquake"
        }
        """

        let properties = try JSONDecoder().decode(EarthquakeProperties.self, from: json.data(using: .utf8)!)

        #expect(properties.isMajor == false)
    }

    /// Tests that isMajor returns true when magnitude equals 7.5 (boundary case)
    @Test
    func testIsMajor_WhenMagEqual7_5() throws {
        let json = """
        {
            "mag": 7.5,
            "place": "Test Place",
            "time": 1704067200000,
            "url": "https://example.com",
            "detail": "https://example.com/detail",
            "type": "earthquake"
        }
        """

        let properties = try JSONDecoder().decode(EarthquakeProperties.self, from: json.data(using: .utf8)!)

        #expect(properties.isMajor == true)
    }

    /// Tests that isMajor returns true when magnitude is greater than 7.5
    @Test
    func testIsMajor_WhenMagGreaterThan7_5() throws {
        let json = """
        {
            "mag": 8.0,
            "place": "Test Place",
            "time": 1704067200000,
            "url": "https://example.com",
            "detail": "https://example.com/detail",
            "type": "earthquake"
        }
        """

        let properties = try JSONDecoder().decode(EarthquakeProperties.self, from: json.data(using: .utf8)!)

        #expect(properties.isMajor == true)
    }

    // MARK: - EarthquakeGeometry Tests

    /// Tests that latitude and longitude computed properties return correct values from coordinates array
    @Test
    func testLatitudeAndLongitude() throws {
        let json = """
        {
            "type": "Point",
            "coordinates": [-122.4194, 37.7749]
        }
        """

        let geometry = try JSONDecoder().decode(EarthquakeGeometry.self, from: json.data(using: .utf8)!)

        #expect(geometry.latitude == 37.7749)
        #expect(geometry.longitude == -122.4194)
    }

    // MARK: - EarthquakeFeature Tests

    /// Tests that EarthquakeFeature can be decoded from valid JSON
    @Test
    func testEarthquakeFeatureDecoding() throws {
        let json = """
        {
            "type": "Feature",
            "properties": {
                "mag": 5.9,
                "place": "San Francisco Bay Area",
                "time": 1704067200000,
                "url": "https://earthquake.usgs.gov",
                "detail": "https://earthquake.usgs.gov/fdsnws/event/1/query",
                "type": "earthquake"
            },
            "geometry": {
                "type": "Point",
                "coordinates": [-122.4194, 37.7749]
            },
            "id": "usp0001"
        }
        """

        let data = json.data(using: .utf8)!
        let feature = try JSONDecoder().decode(EarthquakeFeature.self, from: data)

        #expect(feature.id == "usp0001")
        #expect(feature.properties.mag == 5.9)
        #expect(feature.properties.place == "San Francisco Bay Area")
        #expect(feature.geometry.latitude == 37.7749)
        #expect(feature.geometry.longitude == -122.4194)
    }

    // MARK: - EarthquakeResponse Tests

    /// Tests that EarthquakeResponse can be decoded from valid JSON with multiple features
    @Test
    func testEarthquakeResponseDecoding() throws {
        let json = """
        {
            "type": "FeatureCollection",
            "metadata": {
                "generated": 1704153600000,
                "url": "https://earthquake.usgs.gov",
                "title": "USGS Earthquakes",
                "status": 200,
                "api": "https://earthquake.usgs.gov/fdsnws/event/1/query",
                "count": 1
            },
            "features": [
                {
                    "type": "Feature",
                    "properties": {
                        "mag": 6.5,
                        "place": "Test Location",
                        "time": 1704067200000,
                        "url": "https://earthquake.usgs.gov",
                        "detail": "https://earthquake.usgs.gov/fdsnws/event/1/query",
                        "type": "earthquake"
                    },
                    "geometry": {
                        "type": "Point",
                        "coordinates": [-122.0, 37.0]
                    },
                    "id": "test123"
                }
            ]
        }
        """

        let data = json.data(using: .utf8)!
        let response = try JSONDecoder().decode(EarthquakeResponse.self, from: data)

        #expect(response.metadata.count == 1)
        #expect(response.features.count == 1)
        #expect(response.features[0].id == "test123")
        #expect(response.features[0].properties.mag == 6.5)
    }
}

// MARK: - NetworkError Tests

extension EarthquakeModelTests {

    /// Tests that NetworkError cases return correct localized descriptions
    @Test
    func testNetworkErrorLocalizedDescription() {
        #expect(NetworkError.invalidURL.localizedDescription == "Invalid URL")
        #expect(NetworkError.noData.localizedDescription == "No data received")
        #expect(NetworkError.decodingError.localizedDescription == "Failed to decode response")
    }

    /// Tests that NetworkError equality works correctly
    @Test
    func testNetworkErrorEquality() {
        #expect(NetworkError.invalidURL == NetworkError.invalidURL)
        #expect(NetworkError.noData == NetworkError.noData)
        #expect(NetworkError.decodingError == NetworkError.decodingError)
        #expect(NetworkError.invalidURL != NetworkError.noData)
    }
}

//
//  EarthquakeViewModelTests.swift
//  earthQuakeDemoTestTests
//
//  Created by gongrui on 2026/6/14.
//

import Testing
import Foundation
import Combine
import earthQuakeDemoTest

// MARK: - Mock EarthquakeService

/// Mock implementation of EarthquakeServiceProtocol for testing purposes
/// Allows injecting predefined results to test various scenarios
final class MockEarthquakeService: EarthquakeServiceProtocol {
    /// Predefined result to return when fetchEarthquakes is called
    var fetchEarthquakesResult: Result<[EarthquakeFeature], Error>?

    /// Simulates fetching earthquakes by returning the predefined result
    func fetchEarthquakes(completion: @escaping (Result<[EarthquakeFeature], Error>) -> Void) {
        if let result = fetchEarthquakesResult {
            completion(result)
        }
    }
}

// MARK: - Test Data Helper

/// Helper enum for generating test data
enum TestData {
    /// Creates an EarthquakeFeature instance from parameters using JSON decoding
    static func makeEarthquakeFeature(id: String, mag: Double, place: String, time: TimeInterval) throws -> EarthquakeFeature {
        let json = """
        {
            "type": "Feature",
            "properties": {
                "mag": \(mag),
                "place": "\(place)",
                "time": \(time),
                "url": "https://example.com",
                "detail": "https://example.com/detail",
                "type": "earthquake"
            },
            "geometry": {
                "type": "Point",
                "coordinates": [-122.4194, 37.7749]
            },
            "id": "\(id)"
        }
        """
        return try JSONDecoder().decode(EarthquakeFeature.self, from: json.data(using: .utf8)!)
    }

    /// Creates multiple EarthquakeFeature instances with incrementing magnitudes
    static func makeEarthquakes(count: Int) throws -> [EarthquakeFeature] {
        var earthquakes: [EarthquakeFeature] = []
        for i in 0..<count {
            let earthquake = try makeEarthquakeFeature(
                id: "\(i)",
                mag: Double(5 + i),
                place: "Location \(i)",
                time: TimeInterval(1000 * (i + 1))
            )
            earthquakes.append(earthquake)
        }
        return earthquakes
    }
}

// MARK: - EarthquakeViewModel Tests

/// Tests for EarthquakeViewModel class
struct EarthquakeViewModelTests {

    /// Tests that ViewModel initializes with empty state
    @Test
    func testInitialState() {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        #expect(viewModel.earthquakes.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }

    /// Tests successful fetch of earthquakes updates ViewModel state correctly
    @Test
    func testFetchEarthquakesSuccess() async throws {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        let mockEarthquake = try TestData.makeEarthquakeFeature(
            id: "test123",
            mag: 7.5,
            place: "Test Location",
            time: 1704067200000
        )

        mockService.fetchEarthquakesResult = .success([mockEarthquake])

        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        #expect(viewModel.earthquakes.count == 1)
        #expect(viewModel.earthquakes[0].id == "test123")
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }

    /// Tests that fetch failure updates error state correctly
    @Test
    func testFetchEarthquakesFailure() async {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        mockService.fetchEarthquakesResult = .failure(NetworkError.invalidURL)

        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        #expect(viewModel.earthquakes.isEmpty)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error as? NetworkError == NetworkError.invalidURL)
    }

    /// Tests that numberOfEarthquakes returns correct count
    @Test
    func testNumberOfEarthquakes() async throws {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        let mockEarthquakes = try TestData.makeEarthquakes(count: 2)

        mockService.fetchEarthquakesResult = .success(mockEarthquakes)
        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        #expect(viewModel.numberOfEarthquakes == 2)
    }

    /// Tests that earthquake(at:) returns correct earthquake for valid index
    @Test
    func testEarthquakeAtValidIndex() async throws {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        let mockEarthquake = try TestData.makeEarthquakeFeature(
            id: "test",
            mag: 5.5,
            place: "Test",
            time: 1000
        )

        mockService.fetchEarthquakesResult = .success([mockEarthquake])
        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        #expect(viewModel.earthquake(at: 0)?.id == "test")
    }

    /// Tests that earthquake(at:) returns nil for invalid indices
    @Test
    func testEarthquakeAtInvalidIndex() async throws {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        let mockEarthquake = try TestData.makeEarthquakeFeature(
            id: "test",
            mag: 5.5,
            place: "Test",
            time: 1000
        )

        mockService.fetchEarthquakesResult = .success([mockEarthquake])
        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        #expect(viewModel.earthquake(at: -1) == nil)
        #expect(viewModel.earthquake(at: 1) == nil)
        #expect(viewModel.earthquake(at: 100) == nil)
    }

    /// Tests that sortedEarthquakes returns earthquakes sorted by magnitude (descending)
    @Test
    func testSortedEarthquakes() async throws {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        let lowMag = try TestData.makeEarthquakeFeature(id: "low", mag: 5.0, place: "Low Mag", time: 1000)
        let highMag = try TestData.makeEarthquakeFeature(id: "high", mag: 8.0, place: "High Mag", time: 2000)
        let mediumMag = try TestData.makeEarthquakeFeature(id: "medium", mag: 6.5, place: "Medium Mag", time: 3000)

        let mockEarthquakes = [lowMag, highMag, mediumMag]

        mockService.fetchEarthquakesResult = .success(mockEarthquakes)
        viewModel.fetchEarthquakes()

        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second

        let sorted = viewModel.sortedEarthquakes()

        #expect(sorted[0].id == "high")
        #expect(sorted[1].id == "medium")
        #expect(sorted[2].id == "low")
    }

    /// Tests that isLoading state changes correctly during fetch operation
    @Test
    func testIsLoadingDuringFetch() async {
        let mockService = MockEarthquakeService()
        let viewModel = EarthquakeViewModel(service: mockService)

        // Start fetch
        mockService.fetchEarthquakesResult = .success([])
        viewModel.fetchEarthquakes()

        // isLoading should be true after fetch starts
        #expect(viewModel.isLoading == true)

        // Wait for completion
        try? await Task.sleep(nanoseconds: 200_000_000) // 0.2 second

        // isLoading should be false after completion
        #expect(viewModel.isLoading == false)
    }
}

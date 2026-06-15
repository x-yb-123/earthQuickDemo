//
//  EarthquakeServiceTests.swift
//  earthQuakeDemoTestTests
//
//  Created by gongrui on 2026/6/14.
//

import Testing
import Foundation
import earthQuakeDemoTest

// MARK: - Mock URLProtocol

/// Mock URLProtocol implementation for testing network requests
/// Allows intercepting and returning predefined responses
final class MockURLProtocol: URLProtocol {
    /// Static property to store the mock response to return
    static var mockResponse: (data: Data?, response: URLResponse?, error: Error?)?

    /// Always returns true to intercept all requests
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }

    /// Returns the request as-is
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }

    /// Handles the request by returning the predefined mock response
    override func startLoading() {
        if let error = Self.mockResponse?.error {
            client?.urlProtocol(self, didFailWithError: error)
        } else if let response = Self.mockResponse?.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            if let data = Self.mockResponse?.data {
                client?.urlProtocol(self, didLoad: data)
            }
        }
        client?.urlProtocolDidFinishLoading(self)
    }

    /// Empty implementation for stopping loading
    override func stopLoading() {}
}

// MARK: - EarthquakeService Tests

/// Tests for EarthquakeService network operations
struct EarthquakeServiceTests {
    /// Tests that valid JSON response is decoded correctly
    @Test
    func testFetchEarthquakesWithValidResponse() async throws {
        let validJSON = """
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
                        "coordinates": [-122.4194, 37.7749]
                    },
                    "id": "usp0001"
                }
            ]
        }
        """.data(using: .utf8)!

        let configuration = URLSessionConfiguration.default
        configuration.protocolClasses = [MockURLProtocol.self]
        MockURLProtocol.mockResponse = (
            data: validJSON,
            response: HTTPURLResponse(url: URL(string: "https://earthquake.usgs.gov")!, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )

        let session = URLSession(configuration: configuration)
        let service = EarthquakeService(session: session)

        let result = await withCheckedContinuation { continuation in
            service.fetchEarthquakes { result in
                continuation.resume(returning: result)
            }
        }

        let earthquakes = try result.get()
        #expect(earthquakes.count == 1)
        #expect(earthquakes[0].id == "usp0001")
        #expect(earthquakes[0].properties.mag == 6.5)
    }

    /// Tests that network errors are propagated correctly
    @Test
    func testFetchEarthquakesWithNetworkError() async {
        let configuration = URLSessionConfiguration.default
        configuration.protocolClasses = [MockURLProtocol.self]
        MockURLProtocol.mockResponse = (
            data: nil,
            response: nil,
            error: URLError(.notConnectedToInternet)
        )

        let session = URLSession(configuration: configuration)
        let service = EarthquakeService(session: session)

        let result = await withCheckedContinuation { continuation in
            service.fetchEarthquakes { result in
                continuation.resume(returning: result)
            }
        }

        guard case .failure(let error) = result else {
            Issue.record("Expected failure result")
            return
        }

        #expect(error is URLError)
    }

    /// Tests that invalid JSON response returns decoding error
    @Test
    func testFetchEarthquakesWithDecodingError() async {
        let invalidJSON = "invalid json data".data(using: .utf8)!

        let configuration = URLSessionConfiguration.default
        configuration.protocolClasses = [MockURLProtocol.self]
        MockURLProtocol.mockResponse = (
            data: invalidJSON,
            response: HTTPURLResponse(url: URL(string: "https://earthquake.usgs.gov")!, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )

        let session = URLSession(configuration: configuration)
        let service = EarthquakeService(session: session)

        let result = await withCheckedContinuation { continuation in
            service.fetchEarthquakes { result in
                continuation.resume(returning: result)
            }
        }

        guard case .failure(let error) = result else {
            Issue.record("Expected failure result")
            return
        }

        #expect((error as? NetworkError) == .decodingError)
    }

    /// Tests that empty data response returns noData error
    @Test
    func testFetchEarthquakesWithNoData() async {
        let configuration = URLSessionConfiguration.default
        configuration.protocolClasses = [MockURLProtocol.self]
        MockURLProtocol.mockResponse = (
            data: nil,
            response: HTTPURLResponse(url: URL(string: "https://earthquake.usgs.gov")!, statusCode: 200, httpVersion: nil, headerFields: nil),
            error: nil
        )

        let session = URLSession(configuration: configuration)
        let service = EarthquakeService(session: session)

        let result = await withCheckedContinuation { continuation in
            service.fetchEarthquakes { result in
                continuation.resume(returning: result)
            }
        }

        guard case .failure(let error) = result else {
            Issue.record("Expected failure result")
            return
        }

        #expect((error as? NetworkError) == .noData)
    }
}

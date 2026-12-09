//
//  MovieRemoteService.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation

protocol MovieRemoteService {
    func reviews(id: Int, page: Int) async throws -> MovieReviewsResponse
    func videos(id: Int) async throws -> MovieVideosResponse
    func getMovieGenres() async throws -> MovieGenreListResponse
    func discoverMovies(genreID: Int, page: Int) async throws -> MovieListResponse
    func getPopularMovie(page: Int) async throws -> MovieListResponse
    func getDetailMovie(id: Int) async throws -> MovieResponse
    func searchMovie(query: String, page: Int) async throws -> MovieListResponse
}

final class MovieRemoteServicelmpl: MovieRemoteService {
    
    private let apiClient: ApiClient
    
    init(apiClient: ApiClient) {
        self.apiClient = apiClient
    }
    
    func reviews(id: Int, page: Int) async throws -> MovieReviewsResponse {
        let response: MovieReviewsResponse = try await apiClient.request(
            ApiEndpoint.reviews(id: id).url, parameters: ["page": page]
        )
        return response
    }

    func videos(id: Int) async throws -> MovieVideosResponse {
        try await apiClient.request(ApiEndpoint.videos(id: id).url)
    }

    func getMovieGenres() async throws -> MovieGenreListResponse {
        try await apiClient.request(ApiEndpoint.movieGenres.url)
    }

    func discoverMovies(genreID: Int, page: Int) async throws -> MovieListResponse {
        try await apiClient.request(
            ApiEndpoint.discoverMovies.url,
            parameters: ["with_genres": genreID, "page": page, "sort_by": "popularity.desc"]
        )
    }

    func getPopularMovie(page: Int) async throws -> MovieListResponse {
        let response: MovieListResponse = try await apiClient.request(
            ApiEndpoint.popularMovies.url,
            parameters: [
                "page" : page
            ]
        )
        return response
    }
    
    func getDetailMovie(id: Int) async throws -> MovieResponse {
        let response: MovieResponse = try await apiClient.request(
            ApiEndpoint.detailMovie(id: id).url
        )
        return response
    }
    
    func searchMovie(query: String, page: Int) async throws -> MovieListResponse {
        let response: MovieListResponse = try await apiClient.request(
            ApiEndpoint.searchMovies.url,
            parameters: [
                "query": query,
                "page" : page
            ]
        )
        return response
    }
    
}

//
//  APIEndpoint.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation

enum ApiEndpoint {
    static let baseUrl = "https://api.themoviedb.org/3"
    case movieGenres
    case discoverMovies
    case popularMovies
    case detailMovie(id: Int)
    case reviews(id: Int)
    case videos(id: Int)
    case searchMovies
    
    var path: String {
        switch self {
        case .movieGenres:
            "/genre/movie/list"
        case .discoverMovies:
            "/discover/movie"
        case .popularMovies:
            "/movie/popular"
        case .detailMovie(let id):
            "/movie/\(id)"
        case .reviews(let id):
            "/movie/\(id)/reviews"
        case .videos(let id):
            "/movie/\(id)/videos"
        case .searchMovies:
            "/search/movie"
        }
    }
    
    var url: String {
        ApiEndpoint.baseUrl + path
    }
    
    
}

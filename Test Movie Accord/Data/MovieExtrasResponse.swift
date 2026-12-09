//
//  MovieExtrasResponse.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

struct MovieReviewsResponse: Decodable {
    struct Review: Decodable {
        struct AuthorDetails: Decodable {
            let rating: Double?
        }
        let id: String
        let author: String
        let content: String
        let created_at: String?
        let author_details: AuthorDetails?
    }

    let results: [Review]
    let page: Int
    let total_pages: Int
    let total_results: Int?
}

struct MovieVideosResponse: Decodable {
    struct Video: Decodable {
        let key: String
        let site: String
        let type: String
        let official: Bool?
    }

    let results: [Video]
}

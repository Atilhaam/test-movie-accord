//
//  MovieGenreListResponse.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

struct MovieGenreListResponse: Decodable {
    struct Genre: Decodable {
        let id: Int
        let name: String
    }

    let genres: [Genre]
}

//
//  APIClient.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import Foundation
import Alamofire

final class ApiClient {
    private let session: Session
    
    init(session: Session = .default) {
        self.session = session
    }
    
    func request<T:Decodable>(
        _ url: String,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil
    ) async throws -> T {
        try await session.request(
            url,
            method: method,
            parameters: parameters,
            headers: [
                .authorization(bearerToken: LocalToken.tmdbReadToken),
                .accept("application/json")
            ]
        )
        .validate()
        .serializingDecodable(T.self)
        .value
    }
    
}
enum LocalToken {
    static let tmdbReadToken = "eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiI3YTAzOTAwNTZmYzg5ZGQ2NDdhMTcwMjE3N2Y1YWRhYiIsIm5iZiI6MTYyMTM4NTc1NC43Nzc5OTk5LCJzdWIiOiI2MGE0NjIxYWY5MTgzYTAwM2Y4OWEzMTAiLCJzY29wZXMiOlsiYXBpX3JlYWQiXSwidmVyc2lvbiI6MX0.Bu6I4PLkRpNNJaSLZ8L1vBIFRSWWoFDl_gsFCP6jc9s"
}


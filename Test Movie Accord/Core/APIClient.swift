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
                .authorization(bearerToken: LocalSecrets.tmdbReadToken),
                .accept("application/json")
            ]
        )
        .validate()
        .serializingDecodable(T.self)
        .value
    }
    
}

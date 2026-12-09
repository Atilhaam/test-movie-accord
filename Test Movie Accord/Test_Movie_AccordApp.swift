//
//  Test_Movie_AccordApp.swift
//  Test Movie Accord
//
//  Created by Ilham Wibowo on 09/12/26.
//

import SwiftUI

@main
struct Test_Movie_AccordApp: App {
    @StateObject private var router: AppRouter

    @StateObject private var genresRouter: AppRouter

    init() {
        let service = MovieRemoteServicelmpl(apiClient: ApiClient())
        let repository = MovieListRepositoryImpl(service: service)
        _genresRouter = StateObject(wrappedValue: AppRouter(repository: repository))
        _router = StateObject(wrappedValue: AppRouter(repository: repository))
    }

    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack(path: $router.path) {
                    router.movieList()
                        .navigationDestination(for: AppRoute.self) { route in
                            router.destination(for: route)
                        }
                }
                .tabItem { Label("Popular", systemImage: "film") }

                NavigationStack(path: $genresRouter.path) {
                    genresRouter.genreList()
                        .navigationDestination(for: AppRoute.self) { route in
                            genresRouter.destination(for: route)
                        }
                }
                .tabItem { Label("Genres", systemImage: "list.bullet") }
            }
        }
    }
}

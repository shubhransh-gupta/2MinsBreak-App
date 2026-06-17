//
//  _MinsBreakApp.swift
//  2MinsBreak
//
//  Created by Shubhransh Gupta on 17/06/26.
//

import SwiftUI

@main
struct _MinsBreakApp: App {
    private let dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.appDependencies, dependencies)
        }
    }
}

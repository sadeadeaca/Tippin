//
//  TippinApp.swift
//  Tippin
//
//  Created by Sade Adeaca on 6/24/26.
//

import SwiftData
import SwiftUI

@main
struct TippinApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: TipRecord.self)
    }
}

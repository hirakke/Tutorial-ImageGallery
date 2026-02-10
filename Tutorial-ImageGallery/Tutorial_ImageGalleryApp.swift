//
//  Tutorial_ImageGalleryApp.swift
//  Tutorial-ImageGallery
//
//  Created by Keiju Hiramoto on 2026/02/10.
//

import SwiftUI
import SwiftData

@main
struct Tutorial_ImageGalleryApp: App {
    @StateObject var dataModel = DataModel()
    //DataMOdelをAPPが生成して所有。
    var body: some Scene {
        WindowGroup {
            NavigationStack{
                GridView()
            }
            .environmentObject(dataModel)
            .navigationViewStyle(.stack)
        }
    }
}

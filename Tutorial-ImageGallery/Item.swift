//
//  Item.swift
//  Tutorial-ImageGallery
//
//  Created by Keiju Hiramoto on 2026/02/10.
//

import SwiftUI
import SwiftData

struct Item: Identifiable{
    let id = UUID()
    let url: URL
}

extension Item: Equatable {
    static func ==(lhs: Item, rhs: Item) -> Bool{
        return lhs.id == rhs.id && lhs.id == rhs.id
    }
    //どのような作業をしている？？
}

//
//  DataModel.swift
//  Tutorial-ImageGallery
//
//  Created by Keiju Hiramoto on 2026/02/10.
//

import Foundation
import Combine

class DataModel: ObservableObject{
    @Published var items: [Item] = []
    
    init(){
        if let documentDirectory = FileManager.default.documentDirectory{
            let urls = FileManager.default.getContentsOfDirectory(documentDirectory).filter { $0.isImage}
            for url in urls{
                let item = Item(url: url)
                items.append(item)
            }
        }
        
        if let urls = Bundle.main.urls(forResourcesWithExtension: "jpg", subdirectory: nil){
            for url in urls{
                let item = Item(url: url)
                items.append(item)
            }
        }
    }
    
    func addItem(_ item: Item){
        items.insert(item, at: 0)
        //itemsの0番目のインデックスに挿入
    }
    
    func removeItem(_ item: Item){
        if let index = items.firstIndex(of:item){
            items.remove(at: index)
            FileManager.default.removeItemFromDocumentDirectory(url: item.url)
        }
    }
}


extension URL{
    var isImage: Bool {
        let imageExtensions = ["jpg", "jpeg", "png", "gif", "heic"]
        return imageExtensions.contains(self.pathExtension)
    }
}

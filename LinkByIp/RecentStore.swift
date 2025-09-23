//
//  RecentStore.swift
//  LinkByIp
//
//  Created by 임재혁 on 9/23/25.
//

import SwiftUI

enum RecentStore {
    private static let key = "recentURLs"
    
    static func load() -> [String] {
        UserDefaults.standard.stringArray(forKey: key) ?? []
    }
    
    static func saveList(_ list: [String]) {
        UserDefaults.standard.set(list, forKey: key)
    }
    
    static func push(_ urlString: String) -> [String] {
        var list = load().filter{ $0 != urlString }
        list.insert(urlString, at: 0)
        if list.count > 5 { list = Array(list.prefix(5)) }
        saveList(list)
        return list
    }
    
    static func delete(at offsets: IndexSet) -> [String] {
        var list = load()
        list.remove(atOffsets: offsets)
        saveList(list)
        return list
    }
    
    static func clear(){
        saveList([])
    }
}

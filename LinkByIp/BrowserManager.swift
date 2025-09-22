//
//  BrowserManager.swift
//  LinkByIp
//
//  Created by 임재혁 on 9/22/25.
//

import Foundation
import SwiftUI
import WebKit

extension Notification.Name {
    static let webViewGoBack = Notification.Name("webViewGoBack")
    static let webViewGoForward = Notification.Name("webViewGoForward")
    static let webViewReload = Notification.Name("webViewReload")
}

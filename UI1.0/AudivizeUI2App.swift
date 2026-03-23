//
//  audi2App.swift
//  audi2
//
//  Created by Sebastian Zimmerman and N.B.K on 2/1/26.
//

import SwiftUI
import GoogleSignIn
import GoogleSignInSwift
import UIKit
final class AppDelegate: NSObject, UIApplicationDelegate {
    static var orientationLock: UIInterfaceOrientationMask = .all

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        AppDelegate.orientationLock
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: Bundle.main.object(forInfoDictionaryKey: "GIDClientID") as! String)
        
        return true
    }
    
    
}

@main
struct AudivizeUI2App: App{
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var Login: loginClass = loginClass()
    var conversationtest = conversationTest()
    var body: some Scene {
        @State var isLoggedIn = Login.checkLogin()
        WindowGroup {
            ContentView()
        }
    }
}

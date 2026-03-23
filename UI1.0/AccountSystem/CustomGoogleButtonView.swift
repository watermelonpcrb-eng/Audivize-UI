//
//  CustomGoogleButtonView.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 3/4/26.
//


import SwiftUI
import GoogleSignIn

struct CustomGoogleSignInButtonView: View {
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        Button(action:{
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,let rootVC = windowScene.windows.first?.rootViewController else { return }
            GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) {result, error in
                guard error == nil, let user = result?.user else {return}
                // Use for firebase database at some point
                //let tokenString = user.idToken?.tokenString
                //let accessToken = user.accessToken.tokenString
                //let email = user.profile?.email
                
            }
        }) {
            HStack{
                let dark_mode_image = "ios_dark_rd_SU"
                let light_mode_image = "ios_light_rd_SU"
                Image(colorScheme == .dark ? dark_mode_image : light_mode_image)
                    .frame(width: 200, height: 42)
            }
        }
    }
}
#Preview {
    CustomGoogleSignInButtonView()
}

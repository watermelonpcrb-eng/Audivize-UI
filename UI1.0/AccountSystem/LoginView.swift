//
//  NewGoogleSignIn.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 2/26/26.
//

import GoogleSignIn
import GoogleSignInSwift
import SwiftUI
import _AuthenticationServices_SwiftUI

func googleSignInButton() -> some View {
    return GoogleSignInButton(scheme: .dark, style: .wide) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else { return }
        GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) { signInResult, error in
            guard signInResult != nil else {
                return
            }
        }
    }
}
// Should probably make this custom because if not it results in cut edges whenever working with the whiteoutline also font is a little off
func appleSignInButton() -> some View {
    @Environment(\.colorScheme) var colorScheme
    // FIX THIS: DOESN'T WORK RANDOMLY CHANGES COLORS IN A CERTAIN AMOUNT OF TIME MAY BE SOMETHING WITH THE ENVIRONMENT VARIABLE I HAVE NO CLUE
    
    return SignInWithAppleButton(.signUp) { request in
        request.requestedScopes = [.fullName, .email]
    } onCompletion: { result in
        switch result {
        case .success(_):
            guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene, let rootVC = windowScene.windows.first?.rootViewController else { return }
            
        case .failure(_):
            print("failed")
        }
    }
    .cornerRadius(25)
    .frame(width: 190, height: 46)

}
struct LoginView: View {
    @State var email: String = ""
    @State var password: String = ""
    @Environment(\.colorScheme) var colorScheme
    let width: CGFloat = 300.0
    let height: CGFloat = 100.0
   
    var body: some View {
        

        var contrastColorScheme: Color = colorScheme == .dark ? .black : .white
        var mainColorScheme: Color = colorScheme == .dark ? .black : .white
        var continueAndSignUpColorScheme: Color = colorScheme == .dark ? Color.white : Color.black
        VStack(spacing: 20) {
            if colorScheme == .dark {
                Image("banner_dark_mode1")
                    .resizable()
                    .frame(width: width, height: height)
            } else {
                Image("banner_light_mode1")
                    .resizable()
                    .frame(width: width, height: height)
            }
            Text("Login")
                .font(.system(.largeTitle, design: .monospaced))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.25, green: 0.0, blue: 1.5), Color(red: 0.2, green: 0.6, blue: 0.9), Color(red: 0.3, green: 0.6, blue: 0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(maxWidth: .infinity)
                .padding(.top, 30)
            HStack {
                VStack(spacing: 16){
                    HStack {
                        Image(systemName: "envelope")
                        TextField("Email", text: $email)
                            .textFieldStyle(.plain)
                            .autocapitalization(.none)
                            .keyboardType(.emailAddress)
                            
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(15)
                    HStack {
                        Image(systemName: "lock")
                        SecureField("Password", text: $password)
                        .textFieldStyle(.plain)
                        .autocapitalization(.none)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(15)
                }
            }
            Group {
                ZStack(alignment: .bottomTrailing) {
                    
                    Button("Continue") {
                        
                        if email != "" && password != "" {
                            print("nice")
                        }
                    }
                    .frame(width: 200, height: 30)
                    
                    .foregroundColor(colorScheme == .dark ? .white : .black)
                    .background(colorScheme == .dark ? .black : .white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(continueAndSignUpColorScheme, lineWidth: 0.5)
                    )
                }
                Text("-Or-")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.25, green: 0.0, blue: 1.5), Color(red: 0.2, green: 0.6, blue: 0.9), Color(red: 0.3, green: 0.6, blue: 0.85)], startPoint: .leading,
                                endPoint: .trailing
                        )
                    )
                    .padding(.top, 10)
                    .padding(.bottom, 10)
                Button("Sign Up") {
                    print("hello")
                }
                .frame(width: 190, height: 42)
                
                .clipShape(RoundedRectangle(cornerRadius: 25))
                .foregroundColor(colorScheme == .dark ? .white : .black)
                .background(colorScheme == .dark ? .black : .white)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(continueAndSignUpColorScheme, lineWidth: 0.5)
                )
                
                CustomGoogleSignInButtonView()
                // Wasn't working before I have no idea why this works don't change
                appleSignInButton()
                    .signInWithAppleButtonStyle((colorScheme == .dark ? .black : .white))

                    
            }
            
        }
    }
}

#Preview {
    LoginView()
}

//
//  ProfileView.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 2/4/26.
//
import SwiftUI

struct ProfileView: View {
    @State var phoneNumber: String = ""
    @State var userName: String = (UserDefaults.standard.string(forKey: "userName") ?? "")
    @Environment(\.colorScheme) var colorScheme
    @FocusState var isWritingNumber: Bool
    var body: some View {
        @State var defaultColor: Color = (colorScheme == .dark ? .white : .black)
        
        NavigationStack {
            
            VStack {
                TextField("Username: ", text: $userName)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200, height: 15)
                    .focused($isWritingNumber)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(10)
                    .padding(.horizontal)
                    .focused($isWritingNumber)
                    .onSubmit {
                        UserDefaults.standard.set(userName, forKey: "userName")
                    }
                
                CircleImage()
            }
            Spacer()
        }
    }
}
#Preview {
    ProfileView()
}

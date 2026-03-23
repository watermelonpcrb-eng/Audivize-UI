//
//  CircleImage.swift
//  audi2
//
//  Created by Sebastian Zimmerman on 2/19/26.
//

import SwiftUI
import PhotosUI

struct CircleImage: View {
    @State var selectedItem: PhotosPickerItem? = nil
    @AppStorage("profileImage") var profileImageData: Data = Data()
    @Environment(\.colorScheme) var colorScheme
    var body: some View {
        
        var profileImage: Image {
            if let uiImage = UIImage(data: profileImageData) {
                return Image(uiImage: uiImage)
            }
            return Image("image")
        }
        PhotosPicker(selection: $selectedItem, matching: .images) {
            // CircleImage view for circular image
            ZStack {
                profileImage
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .scaledToFill()
                    .frame(width: 75, height: 75)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 2))
                    .shadow(radius: 5)
                    
                
                
            }
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    profileImageData = data
                }
            }
        }
    }
}
#Preview {
    CircleImage()
}

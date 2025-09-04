/*
  RMIT University Vietnam
  Course: COSC3062|COSC3063 iPhone Software Engineering
  Semester: 2025B
  Assessment: Assignment 2
  Author: Ho Dac Quang Minh
  ID: s3893444
  Created  date: 20/08/2025
  Last modified: 20/08/2025
  Acknowledgement: Acknowledge the resources that you use here.
*/
import SwiftUI

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    @State private var bioText: String = ""
    @State private var selectedImage: UIImage?
    @State private var isShowingImagePicker = false
    
    var body: some View {
        ZStack {
            // Using the app's standard background theme
            LinearGradient(colors: [Color.blue.opacity(0.3), .purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                .edgesIgnoringSafeArea(.all)
            
            VStack {
                // MARK: - Custom Header with Back Button
                HStack {
                    Button {
                        presentationMode.wrappedValue.dismiss() // This action goes back
                    } label: {
                        Image(systemName: "chevron.left.circle.fill")
                            .font(.title)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    Spacer()
                    Text("MY PROFILE")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: "chevron.left.circle.fill").opacity(0) // Placeholder for alignment
                }
                .padding()

                ScrollView {
                    VStack(spacing: 20) {
                        // MARK: - Avatar Section
                        VStack {
                            Image(uiImage: selectedImage ?? UIImage(systemName: "person.circle.fill")!)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 120, height: 120)
                                .clipShape(Circle())
                                .foregroundColor(.gray)
                                .background(Circle().fill(.thinMaterial))
                                .overlay(Circle().stroke(Color.white, lineWidth: 3))
                                .shadow(radius: 10)
                            
                            Button {
                                isShowingImagePicker = true
                            } label: {
                                Text("Change Photo")
                                    .font(.headline)
                                    .foregroundColor(.accentColor)
                            }
                        }
                        .padding()
                        .background(.regularMaterial)
                        .cornerRadius(20)
                        
                        // MARK: - Biography Section
                        VStack(alignment: .leading) {
                            HStack {
                                Image(systemName: "pencil.and.ruler.fill")
                                Text("My Bio")
                                    .font(.headline)
                            }
                            .foregroundColor(.secondary)
                            
                            TextEditor(text: $bioText)
                                .frame(height: 120)
                                .cornerRadius(10)
                                .colorScheme(.dark)
                        }
                        .padding()
                        .background(.regularMaterial)
                        .cornerRadius(20)
                        
                        // MARK: - Save Button
                        Button(action: {
                            viewModel.saveProfile(bio: bioText, newAvatar: selectedImage)
                        }) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Profile")
                            }
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .cornerRadius(15)
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarHidden(true) // Hide the default navigation bar
        .onAppear {
            self.bioText = viewModel.userBio
        }
        .sheet(isPresented: $isShowingImagePicker) {
            ImagePicker(selectedImage: $selectedImage)
        }
        .alert(item: $viewModel.alertMessage) { message in
            Alert(title: Text("Profile"), message: Text(message), dismissButton: .default(Text("OK")))
        }
    }
}

// Helper struct to conform String to Identifiable for the .alert modifier
extension String: Identifiable {
    public var id: String { self }
}

// MARK: - Image Picker Component (Bridges to UIKit)
struct ImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = true
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        var parent: ImagePicker

        init(_ parent: ImagePicker) {
            self.parent = parent
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.editedImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
    }
}

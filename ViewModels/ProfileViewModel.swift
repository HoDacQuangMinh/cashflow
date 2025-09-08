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
import Foundation
import UIKit 
import Combine

class ProfileViewModel: ObservableObject {
    @Published var userBio: String = "Loading..."
    @Published var userAvatar: UIImage?
    @Published var alertMessage: String?
    
    private let firebaseService = FirebaseService.shared
    
    init() {
        fetchUserProfile()
    }
    
    func fetchUserProfile() {
        firebaseService.fetchUserProfile { [weak self] profileData in
            DispatchQueue.main.async {
                if let data = profileData {
                    self?.userBio = data["bio"] as? String ?? "No bio set."
                    // Logic to download image from avatarURL would go here
                }
            }
        }
    }
    
    func saveProfile(bio: String, newAvatar: UIImage?) {
        if let newAvatar = newAvatar {
            // 1. Upload the image first
            firebaseService.uploadProfileImage(newAvatar) { [weak self] result in
                switch result {
                case .success(let url):
                    // 2. If image upload is successful, save the bio and the new image URL
                    self?.firebaseService.saveUserProfile(bio: bio, avatarURL: url.absoluteString) { error in
                        if let error = error {
                            self?.alertMessage = "Error saving profile: \(error.localizedDescription)"
                        } else {
                            self?.alertMessage = "Profile saved successfully!"
                        }
                    }
                case .failure(let error):
                    self?.alertMessage = "Error uploading image: \(error.localizedDescription)"
                }
            }
        } else {
            // Save only the bio if no new image was selected
            firebaseService.saveUserProfile(bio: bio, avatarURL: nil) { [weak self] error in
                 if let error = error {
                    self?.alertMessage = "Error saving profile: \(error.localizedDescription)"
                } else {
                    self?.alertMessage = "Profile saved successfully!"
                }
            }
        }
    }
}

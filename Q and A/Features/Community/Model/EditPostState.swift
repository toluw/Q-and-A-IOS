//
//  EditPostState.swift
//  Q and A
//
//  Created by GIGL-PC on 23/12/2026.
//

import Foundation
import SwiftUI

struct EditPostState {
    var postId: String = ""
    var convertingImage: Bool = false
    var selectedImage: UIImage? = nil
    var existingImageUrl: String? = nil
    var title: String = ""
    var expiry: String? = nil
    var content: String = ""
    var link: String = ""
    var base64Image: String? = nil
    var isJobPost: Bool = false
    var showSourcePicker: Bool = false
    var showImagePicker: Bool = false
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    var toastMessage: ToastData? = nil
    var showBlockedLoader: Bool = false
    var popBackStack: Bool = false
}

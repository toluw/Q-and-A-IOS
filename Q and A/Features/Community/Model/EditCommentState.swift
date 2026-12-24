//
//  EditCommentState.swift
//  Q and A
//
//  Created by GIGL-PC on 24/12/2026.
//

import Foundation
import SwiftUI

struct EditCommentState {
    var commentId: String = ""
    var convertingImage: Bool = false
    var selectedImage: UIImage? = nil
    var existingImageUrl: String? = nil
    var content: String = ""
    var base64Image: String? = nil
    var showSourcePicker: Bool = false
    var showImagePicker: Bool = false
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    var toastMessage: ToastData? = nil
    var showBlockedLoader: Bool = false
    var popBackStack: Bool = false
}

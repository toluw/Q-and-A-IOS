//
//  CreatePostState.swift
//  Q and A
//
//  Created by GIGL-PC on 12/12/2026.
//

import Foundation
import SwiftUI

struct CreatePostState{
    
    var convertingImage: Bool = false
    var selectedImage: UIImage? = nil
    var title: String = ""
    var expiry: String? = nil
    var forumParent: ForumParent? = nil
    var forumCategory: ForumCategory? = nil
    var content: String = ""
    var link: String = ""
    var base64Image: String? = nil
    var showSourcePicker = false
    var showImagePicker = false
    var sourceType: UIImagePickerController.SourceType = .photoLibrary
    var showForumParentSheet = false
    var showForumCategorySheet = false
    var toastMessage: ToastData? = nil
    var showBlockedLoader = false
    var popBackStack = false
    
}

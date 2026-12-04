//
//  ForumArg.swift
//  Q and A
//
//  Created by GIGL-PC on 03/12/2026.
//

import Foundation

enum ForumArg{
    
    
    case mainForum
    case parentForum(ForumParent)
    case categoryForum(CategoryModel)
    
}

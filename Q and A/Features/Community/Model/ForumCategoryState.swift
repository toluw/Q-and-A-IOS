//
//  ForumCategoryState.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import Foundation

enum ForumCategoryState{
    
    case loading
    case empty
    case loaded([ForumCategory])
    case error(String)
    
}

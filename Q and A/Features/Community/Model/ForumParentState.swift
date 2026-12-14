//
//  ForumParentState.swift
//  Q and A
//
//  Created by GIGL-PC on 14/12/2026.
//

import Foundation

enum ForumParentState{
    
    case loading
    case empty
    case loaded([ForumParent])
    case error(String)
    
}

//
//  ReportScreen.swift
//  Q and A
//
//  Created by GIGL-PC on 19/12/2026.
//

import SwiftUI

struct ReportScreen: View {
    
    
    let reportType: ReportType
    @ObservedObject var navVm: MainNavViewModel
    
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    ReportScreen(reportType: .post("1"), navVm: MainNavViewModel())
}

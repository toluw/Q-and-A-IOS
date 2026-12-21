//
//  ReportState.swift
//  Q and A
//
//  Created by GIGL-PC on 20/12/2026.
//

import Foundation

enum ReportLoadState: Equatable {
    case loading
    case options([ReportOption])
    case alreadyReported(message: String, report: ReportRecord?)
    case empty
    case error(String)
}

struct ReportState: Equatable {
    var loadState: ReportLoadState = .loading
    var selectedOption: ReportOption? = nil
    var toastMessage: ToastData? = nil
    var showBlockedLoader: Bool = false
    var popBackStack: Bool = false

    var canProceed: Bool {
        if case .options = loadState {
            return selectedOption != nil && !showBlockedLoader
        }
        return false
    }
}

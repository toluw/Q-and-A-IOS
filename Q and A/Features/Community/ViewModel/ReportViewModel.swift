//
//  ReportViewModel.swift
//  Q and A
//
//  Created by GIGL-PC on 20/12/2026.
//

import Foundation

@MainActor
final class ReportViewModel: ObservableObject {

    @Published var state: ReportState

    let reportType: ReportType

    private let service: CommunityServiceProtocol
    private let emailProvider: () -> String
    private var hasLoadedOnce: Bool
    private var loadTask: Task<Void, Never>?
    private var submitTask: Task<Void, Never>?

    init(
        reportType: ReportType,
        state: ReportState = ReportState(),
        service: CommunityServiceProtocol = CommunityService(),
        emailProvider: @escaping () -> String = { UserSettings.email ?? "" }
    ) {
        self.reportType = reportType
        self.state = state
        self.service = service
        self.emailProvider = emailProvider
        self.hasLoadedOnce = state.loadState != .loading
    }

    deinit {
        loadTask?.cancel()
        submitTask?.cancel()
    }

    func initiateReportIfNeeded() {
        guard !hasLoadedOnce else { return }
        hasLoadedOnce = true
        initiateReport()
    }

    func initiateReport() {
        loadTask?.cancel()
        state.loadState = .loading
        state.selectedOption = nil

        let body = InitiateReportBody(
            email: emailProvider(),
            reportType: reportType
        )

        loadTask = Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await service.initiateReport(initiateReportBody: body)
                guard !Task.isCancelled else { return }

                guard response.status, let data = response.data else {
                    let message = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                    state.loadState = .error(
                        message.isEmpty ? "Unable to load report options." : message
                    )
                    return
                }

                if data.alreadyReported {
                    let message = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                    state.loadState = .alreadyReported(
                        message: message.isEmpty
                            ? "You have already reported this \(reportType.lowercaseItemName)."
                            : message,
                        report: data.report
                    )
                } else if data.reportContent.isEmpty {
                    state.loadState = .empty
                } else {
                    state.loadState = .options(data.reportContent)
                }
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                state.loadState = .error(error.localizedDescription)
            }
        }
    }

    func selectOption(_ option: ReportOption) {
        state.selectedOption = option
    }

    func proceedWithReport() {
        createReport()
    }

    func createReport() {
        guard let selectedOption = state.selectedOption else {
            state.toastMessage = ToastData(
                message: "Please select a reason to report this \(reportType.lowercaseItemName).",
                type: .error
            )
            return
        }

        guard !state.showBlockedLoader else { return }

        let body = CreateReportBody(
            email: emailProvider(),
            reportContent: selectedOption.content,
            reportType: reportType
        )

        submitTask?.cancel()
        state.showBlockedLoader = true

        submitTask = Task { [weak self] in
            guard let self else { return }

            do {
                let response = try await service.createReport(createReportBody: body)
                guard !Task.isCancelled else { return }

                state.showBlockedLoader = false

                let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)
                if response.status {
                    showSuccessMessage(
                        message: trimmedMessage.isEmpty ? "Report submitted successfully" : trimmedMessage,
                        actionTitle: "Continue",
                        showCancel: false
                    ) { [weak self] in
                        self?.state.popBackStack = true
                    }
                } else {
                    showErrorMessage(
                        message: trimmedMessage.isEmpty
                            ? "Unable to submit your report. Please try again."
                            : trimmedMessage,
                        actionTitle: "Retry"
                    ) { [weak self] in
                        self?.createReport()
                    }
                }
            } catch is CancellationError {
                return
            } catch {
                guard !Task.isCancelled else { return }
                state.showBlockedLoader = false
                showErrorMessage(
                    message: error.localizedDescription,
                    actionTitle: "Retry"
                ) { [weak self] in
                    self?.createReport()
                }
            }
        }
    }
}

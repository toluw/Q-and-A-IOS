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
    @StateObject private var viewModel: ReportViewModel

    init(
        reportType: ReportType,
        navVm: MainNavViewModel,
        viewModel: ReportViewModel? = nil
    ) {
        self.reportType = reportType
        self.navVm = navVm
        _viewModel = StateObject(
            wrappedValue: viewModel ?? ReportViewModel(reportType: reportType)
        )
    }

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            content

            if viewModel.state.showBlockedLoader {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(reportType.navigationTitle)
                    .font(AppFont.medium(18))
            }
        }
        .toastBanner(toast: $viewModel.state.toastMessage)
        .onAppear {
            viewModel.initiateReportIfNeeded()
        }
        .onCompatibleChange(of: viewModel.state.popBackStack) { _, shouldPop in
            if shouldPop {
                navVm.pop()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state.loadState {
        case .loading:
            loadingView

        case .options(let options):
            optionsContent(options: options)

        case .alreadyReported(let message, let report):
            AlreadyReportedView(
                message: message,
                report: report,
                reportType: reportType,
                onDismiss: {
                    navVm.pop()
                }
            )

        case .empty:
            emptyView

        case .error(let message):
            ErrorView(message: message) {
                viewModel.initiateReport()
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Loading report options...")
                .font(AppFont.regular(14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack(spacing: 20) {
            EmptyStateView(title: "No report reasons available.")
            SecondaryButton(buttonText: "Go Back") {
                navVm.pop()
            }
            .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func optionsContent(options: [ReportOption]) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Why are you reporting this \(reportType.lowercaseItemName)?")
                            .font(AppFont.semi_bold(18))
                            .foregroundColor(.black)

                        Text("Select the reason that best describes the issue. Your report helps keep the community safe.")
                            .font(AppFont.regular(14))
                            .foregroundColor(.gray)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    LazyVStack(spacing: 10) {
                        ForEach(options) { option in
                            ReportOptionRow(
                                option: option,
                                isSelected: viewModel.state.selectedOption?.id == option.id
                            ) {
                                viewModel.selectOption(option)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 24)
            }

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.gray.opacity(0.18))
                    .frame(height: 1)

                Group {
                    if viewModel.state.canProceed {
                        PrimaryButton(buttonText: "Proceed") {
                            viewModel.proceedWithReport()
                        }
                    } else {
                        DisabledButton(buttonText: "Proceed")
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .background(Color.white)
        }
    }
}

private struct ReportOptionRow: View {

    let option: ReportOption
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                Text(option.content)
                    .font(isSelected ? AppFont.medium(15) : AppFont.regular(15))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 8)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? .black : Color.gray.opacity(0.45))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.black.opacity(0.05) : Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isSelected ? Color.black : Color.gray.opacity(0.28),
                        lineWidth: isSelected ? 1.5 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct AlreadyReportedView: View {

    let message: String
    let report: ReportRecord?
    let reportType: ReportType
    let onDismiss: () -> Void

    private var normalizedStatus: String {
        (report?.status ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private var statusBadgeColor: Color {
        switch normalizedStatus {
        case "reviewed", "resolved", "approved":
            return Color(hex: "#1E7E34")
        case "pending", "open", "in_review", "under_review":
            return Color(hex: "#B26A00")
        case "rejected", "dismissed":
            return Color(hex: "#C62828")
        default:
            return Color(hex: "#185FA5")
        }
    }

    private var statusIconName: String {
        switch normalizedStatus {
        case "reviewed", "resolved", "approved":
            return "checkmark.shield.fill"
        case "pending", "open", "in_review", "under_review":
            return "clock.fill"
        default:
            return "flag.fill"
        }
    }

    private var subtitleText: String {
        switch normalizedStatus {
        case "reviewed", "resolved", "approved":
            return "Our moderation team has reviewed your report for this \(reportType.lowercaseItemName). Thank you for helping keep the community safe."
        default:
            return "You have already submitted a report for this \(reportType.lowercaseItemName). You can view the details of your report below."
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .fill(statusBadgeColor.opacity(0.12))
                            .frame(width: 72, height: 72)

                        Image(systemName: statusIconName)
                            .font(.system(size: 32))
                            .foregroundColor(statusBadgeColor)
                    }
                    .padding(.top, 24)

                    VStack(spacing: 8) {
                        Text(message)
                            .font(AppFont.semi_bold(18))
                            .foregroundColor(.black)
                            .multilineTextAlignment(.center)

                        Text(subtitleText)
                            .font(AppFont.regular(14))
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 8)

                    if let report {
                        reportDetailsCard(report)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }

            VStack(spacing: 0) {
                Rectangle()
                    .fill(Color.gray.opacity(0.18))
                    .frame(height: 1)

                PrimaryButton(buttonText: "Go Back", action: onDismiss)
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
            }
            .background(Color.white)
        }
    }

    private func reportDetailsCard(_ report: ReportRecord) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Report Details")
                .font(AppFont.semi_bold(15))
                .foregroundColor(.black)

            Rectangle()
                .fill(Color.gray.opacity(0.2))
                .frame(height: 1)

            detailRow(label: "Reason") {
                Text(report.content)
                    .font(AppFont.medium(14))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.trailing)
            }

            detailRow(label: "Status") {
                Text(formattedStatus(report.status))
                    .font(AppFont.medium(12))
                    .foregroundColor(statusBadgeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(statusBadgeColor.opacity(0.14))
                    )
            }

            detailRow(label: "Submitted") {
                Text(formattedDate(report.createdAt))
                    .font(AppFont.regular(14))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.trailing)
            }

            if let updatedAt = report.updatedAt,
               !updatedAt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
               updatedAt != report.createdAt {
                detailRow(label: "Last Updated") {
                    Text(formattedDate(updatedAt))
                        .font(AppFont.regular(14))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "#F8F8F8"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }

    private func detailRow<Content: View>(
        label: String,
        @ViewBuilder value: () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(label)
                .font(AppFont.regular(14))
                .foregroundColor(.gray)

            Spacer(minLength: 8)

            value()
        }
    }

    private func formattedStatus(_ status: String) -> String {
        status
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }

    private func formattedDate(_ rawDate: String) -> String {
        let formatted = getPatternFromDate(
            date: rawDate,
            outputPattern: "MMM dd, yyyy • hh:mm a"
        )
        return formatted.isEmpty ? rawDate : formatted
    }
}

#Preview("Report Options") {
    CompatibleNavigationView {
        ReportScreen(
            reportType: .post("111"),
            navVm: MainNavViewModel(),
            viewModel: ReportViewModel(
                reportType: .post("111"),
                state: ReportState(
                    loadState: .options(ReportOption.previewList),
                    selectedOption: ReportOption.previewList.first
                )
            )
        )
    }
}

#Preview("Already Reported") {
    CompatibleNavigationView {
        ReportScreen(
            reportType: .post("111"),
            navVm: MainNavViewModel(),
            viewModel: ReportViewModel(
                reportType: .post("111"),
                state: ReportState(
                    loadState: .alreadyReported(
                        message: "You have already reported this post",
                        report: .preview
                    )
                )
            )
        )
    }
}

#Preview("Error State") {
    CompatibleNavigationView {
        ReportScreen(
            reportType: .comment("42"),
            navVm: MainNavViewModel(),
            viewModel: ReportViewModel(
                reportType: .comment("42"),
                state: ReportState(loadState: .error("Unable to connect to the internet."))
            )
        )
    }
}

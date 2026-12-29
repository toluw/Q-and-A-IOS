//
//  EditPhoneNumberViewModel.swift
//  Q and A
//

import Foundation
import FirebaseAuth

@MainActor
final class EditPhoneNumberViewModel: ObservableObject {

    enum VerificationStep: Equatable {
        case enterPhone
        case verifyOtp
    }

    @Published var step: VerificationStep = .enterPhone
    @Published var selectedPrefix: CountryPhonePrefix
    @Published var localPhoneNumber: String
    @Published var otpCode: String = ""
    @Published var showPrefixPicker: Bool = false
    @Published var showBlockedLoader: Bool = false
    @Published var toastMessage: ToastData? = nil
    @Published var popBackStack: Bool = false
    @Published var resendCooldownSeconds: Int = 0
    @Published private(set) var pendingPhoneNumber: String = ""

    private let mainService: MainServiceProtocol
    private var verificationID: String?
    private var verifiedPhoneNumber: String?
    private var resendTimerTask: Task<Void, Never>?

    init(
        initialPhoneNumber: String,
        mainService: MainServiceProtocol = MainService()
    ) {
        let extracted = CountryPhonePrefix.extract(from: initialPhoneNumber)
        self.selectedPrefix = extracted.prefix
        self.localPhoneNumber = extracted.nationalNumber
        self.mainService = mainService
    }

    deinit {
        resendTimerTask?.cancel()
    }

    // MARK: - Computed Properties

    var formattedE164PhoneNumber: String {
        selectedPrefix.formatE164(localNumber: localPhoneNumber)
    }

    var isPhoneNumberValid: Bool {
        selectedPrefix.isValidE164(localNumber: localPhoneNumber)
    }

    var canSendVerificationCode: Bool {
        !showBlockedLoader && isPhoneNumberValid
    }

    var otpDigits: String {
        otpCode.filter(\.isNumber)
    }

    var canVerifyOtp: Bool {
        !showBlockedLoader && otpDigits.count == 6
    }

    var canResendCode: Bool {
        !showBlockedLoader && resendCooldownSeconds == 0 && !pendingPhoneNumber.isEmpty
    }

    // MARK: - Prefix & Input Actions

    func selectPrefix(_ prefix: CountryPhonePrefix) {
        selectedPrefix = prefix
        showPrefixPicker = false
    }

    func updateOtpInput(_ newValue: String) {
        let filtered = String(newValue.filter(\.isNumber).prefix(6))
        if otpCode != filtered {
            otpCode = filtered
        }
    }

    func changePhoneNumber() {
        resendTimerTask?.cancel()
        resendTimerTask = nil
        resendCooldownSeconds = 0
        otpCode = ""
        verificationID = nil
        verifiedPhoneNumber = nil
        pendingPhoneNumber = ""
        toastMessage = nil
        step = .enterPhone
    }

    // MARK: - Step 1: Send Firebase OTP

    func sendVerificationCode() {
        guard !showBlockedLoader else { return }
        toastMessage = nil

        // If user typed/pasted an international prefix directly in the phone field, extract it first.
        let trimmedInput = localPhoneNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedInput.hasPrefix("+") || trimmedInput.hasPrefix("00") {
            let extracted = CountryPhonePrefix.extract(from: trimmedInput)
            selectedPrefix = extracted.prefix
            localPhoneNumber = extracted.nationalNumber
        }

        guard isPhoneNumberValid else {
            toastMessage = ToastData(
                message: "Please enter a valid phone number",
                type: .error
            )
            return
        }

        guard let email = UserSettings.email?.trimmingCharacters(in: .whitespacesAndNewlines),
              !email.isEmpty else {
            toastMessage = ToastData(
                message: "Unable to find your account email. Please log in again.",
                type: .error
            )
            return
        }

        let targetPhoneNumber = formattedE164PhoneNumber
        requestFirebaseVerification(for: targetPhoneNumber, isResend: false)
    }

    func resendVerificationCode() {
        guard canResendCode else { return }
        toastMessage = nil
        requestFirebaseVerification(for: pendingPhoneNumber, isResend: true)
    }

    private func requestFirebaseVerification(for e164PhoneNumber: String, isResend: Bool) {
        showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let id = try await PhoneAuthProvider.provider().verifyPhoneNumber(
                    e164PhoneNumber,
                    uiDelegate: nil
                )

                self.verificationID = id
                self.pendingPhoneNumber = e164PhoneNumber
                self.otpCode = ""
                self.showBlockedLoader = false
                self.step = .verifyOtp
                self.startResendCooldown()
                self.toastMessage = ToastData(
                    message: isResend
                        ? "Verification code resent to \(e164PhoneNumber)"
                        : "Verification code sent to \(e164PhoneNumber)",
                    type: .success
                )
            } catch {
                self.showBlockedLoader = false
                self.toastMessage = ToastData(
                    message: self.friendlyFirebaseErrorMessage(error),
                    type: .error
                )
            }
        }
    }

    // MARK: - Step 2: Verify OTP & Update Backend

    func verifyOtpAndSave() {
        guard !showBlockedLoader else { return }
        toastMessage = nil

        let code = otpDigits
        guard code.count == 6 else {
            toastMessage = ToastData(
                message: "Please enter the 6-digit verification code",
                type: .error
            )
            return
        }

        guard let verificationID, !verificationID.isEmpty else {
            toastMessage = ToastData(
                message: "Verification session expired. Please request a new code.",
                type: .error
            )
            return
        }

        let phoneToSave = pendingPhoneNumber.isEmpty ? formattedE164PhoneNumber : pendingPhoneNumber
        showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }

            do {
                let credential = PhoneAuthProvider.provider().credential(
                    withVerificationID: verificationID,
                    verificationCode: code
                )

                _ = try await Auth.auth().signIn(with: credential)
                self.verifiedPhoneNumber = phoneToSave
                try? Auth.auth().signOut()

                await self.submitUpdatedPhoneNumber(phone: phoneToSave)
            } catch {
                self.showBlockedLoader = false
                self.toastMessage = ToastData(
                    message: self.friendlyFirebaseErrorMessage(error),
                    type: .error
                )
            }
        }
    }

    private func retryUpdatePhone() {
        guard let phone = verifiedPhoneNumber, !phone.isEmpty else { return }
        showBlockedLoader = true

        Task { [weak self] in
            guard let self else { return }
            await self.submitUpdatedPhoneNumber(phone: phone)
        }
    }

    private func submitUpdatedPhoneNumber(phone: String) async {
        guard let email = UserSettings.email?.trimmingCharacters(in: .whitespacesAndNewlines),
              !email.isEmpty else {
            showBlockedLoader = false
            toastMessage = ToastData(
                message: "Unable to find your account email. Please log in again.",
                type: .error
            )
            return
        }

        let body = UpdatePhoneBody(email: email, phone: phone)

        do {
            let response = try await mainService.updatePhone(updatePhoneBody: body)
            showBlockedLoader = false

            let trimmedMessage = response.message.trimmingCharacters(in: .whitespacesAndNewlines)

            if response.status {
                UserSettings.phoneNumber = phone
                resendTimerTask?.cancel()
                showSuccessMessage(
                    message: trimmedMessage.isEmpty ? "Phone number updated successfully" : trimmedMessage,
                    actionTitle: "Continue",
                    showCancel: false
                ) { [weak self] in
                    self?.popBackStack = true
                }
            } else {
                showErrorMessage(
                    message: trimmedMessage.isEmpty ? "Unable to update phone number. Please try again." : trimmedMessage,
                    actionTitle: "Retry"
                ) { [weak self] in
                    self?.retryUpdatePhone()
                }
            }
        } catch {
            showBlockedLoader = false
            showErrorMessage(
                message: error.localizedDescription,
                actionTitle: "Retry"
            ) { [weak self] in
                self?.retryUpdatePhone()
            }
        }
    }

    // MARK: - Helpers

    private func startResendCooldown(seconds: Int = 60) {
        resendTimerTask?.cancel()
        resendCooldownSeconds = seconds

        resendTimerTask = Task { [weak self] in
            guard let self else { return }
            while self.resendCooldownSeconds > 0 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard !Task.isCancelled else { return }
                self.resendCooldownSeconds = max(self.resendCooldownSeconds - 1, 0)
            }
        }
    }

    private func friendlyFirebaseErrorMessage(_ error: Error) -> String {
        let nsError = error as NSError
        if let code = AuthErrorCode(rawValue: nsError.code), nsError.domain == AuthErrorDomain {
            switch code {
            case .invalidPhoneNumber:
                return "The phone number entered is not valid. Please check the country code and number."
            case .missingPhoneNumber:
                return "Please enter a phone number."
            case .invalidVerificationCode:
                return "The verification code you entered is incorrect. Please try again."
            case .sessionExpired:
                return "The verification code has expired. Please request a new code."
            case .tooManyRequests:
                return "Too many verification attempts. Please wait a while and try again."
            case .quotaExceeded:
                return "SMS verification quota exceeded. Please try again later."
            case .networkError:
                return "Network error. Please check your internet connection and try again."
            case .captchaCheckFailed:
                return "Verification check failed. Please try again."
            case .webContextCancelled:
                return "Phone verification was cancelled."
            default:
                break
            }
        }
        return error.localizedDescription
    }
}

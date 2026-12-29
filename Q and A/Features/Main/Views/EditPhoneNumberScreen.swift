//
//  EditPhoneNumberScreen.swift
//  Q and A
//

import SwiftUI

struct EditPhoneNumberScreen: View {

    @StateObject private var viewModel: EditPhoneNumberViewModel
    @ObservedObject var navVm: MainNavViewModel
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case phone
        case otp
    }

    init(phoneNumber: String, navVm: MainNavViewModel) {
        self.navVm = navVm
        _viewModel = StateObject(
            wrappedValue: EditPhoneNumberViewModel(initialPhoneNumber: phoneNumber)
        )
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        switch viewModel.step {
                        case .enterPhone:
                            phoneInputSection
                        case .verifyOtp:
                            otpVerificationSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 24)
                }
                .compatibleScrollDismissesKeyboard(.interactively)

                Spacer(minLength: 0)

                bottomActionButton
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 30)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if viewModel.showBlockedLoader {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()

                ProgressView()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color("post_bg").ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .compatibleNavigationBarBackground(.white)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(viewModel.step == .enterPhone ? "Edit Phone Number" : "Verify Phone Number")
                    .font(AppFont.semi_bold(18))
                    .foregroundColor(.black)
            }

            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
        .sheet(isPresented: $viewModel.showPrefixPicker) {
            CountryPrefixPickerSheet(selectedPrefix: viewModel.selectedPrefix) { prefix in
                viewModel.selectPrefix(prefix)
            }
        }
        .toastBanner(toast: $viewModel.toastMessage)
        .onCompatibleChange(of: viewModel.popBackStack) { _, shouldPop in
            if shouldPop {
                navVm.pop()
            }
        }
    }

    // MARK: - Step 1: Phone Input

    private var phoneInputSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Update your phone number")
                    .font(AppFont.semi_bold(18))
                    .foregroundColor(.black)

                Text("Select your country code and enter your phone number. A verification code will be sent via SMS.")
                    .font(AppFont.regular(14))
                    .foregroundColor(Color(hex: "#788092"))
            }

            HStack(alignment: .top, spacing: 10) {
                phonePrefixSelector
                phoneNumberInputField
            }

            if viewModel.isPhoneNumberValid {
                Text("Verification code will be sent to \(viewModel.formattedE164PhoneNumber)")
                    .font(AppFont.regular(13))
                    .foregroundColor(Color(hex: "#525B6C"))
            }
        }
    }

    private var phonePrefixSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("Prefix")
                    .font(AppFont.regular(14))
                    .foregroundStyle(Color.black)

                Text("*")
                    .font(AppFont.regular(14))
                    .foregroundStyle(Color("SecColor"))
                    .accessibilityHidden(true)
            }

            Button {
                focusedField = nil
                viewModel.showPrefixPicker = true
            } label: {
                HStack(spacing: 6) {
                    Text(viewModel.selectedPrefix.flag)
                        .font(.system(size: 18))

                    Text(viewModel.selectedPrefix.dialCode)
                        .font(AppFont.medium(14))
                        .foregroundStyle(Color.black)
                        .lineLimit(1)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.gray)
                }
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.gray.opacity(0.7), lineWidth: 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: 4))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Country phone prefix")
            .accessibilityValue("\(viewModel.selectedPrefix.name) \(viewModel.selectedPrefix.dialCode)")
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var phoneNumberInputField: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text("Phone Number")
                    .font(AppFont.regular(14))
                    .foregroundStyle(Color.black)

                Text("*")
                    .font(AppFont.regular(14))
                    .foregroundStyle(Color("SecColor"))
                    .accessibilityHidden(true)
            }

            HStack(spacing: 8) {
                TextField(
                    "",
                    text: $viewModel.localPhoneNumber,
                    prompt: Text("Enter phone number").foregroundColor(Color.gray)
                )
                .font(AppFont.regular(15))
                .foregroundStyle(Color.black)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
                .focused($focusedField, equals: .phone)
                .accessibilityLabel("Phone Number, required")

                if !viewModel.localPhoneNumber.isEmpty {
                    Button {
                        viewModel.localPhoneNumber = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(Color.gray.opacity(0.8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Clear Phone Number")
                }
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(
                        focusedField == .phone ? Color.black : Color.gray.opacity(0.7),
                        lineWidth: focusedField == .phone ? 1.5 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 4))
            .onTapGesture {
                focusedField = .phone
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Step 2: OTP Verification

    private var otpVerificationSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Enter verification code")
                    .font(AppFont.semi_bold(18))
                    .foregroundColor(.black)

                Text("We sent a 6-digit SMS code to \(viewModel.pendingPhoneNumber). Enter it below to verify your phone number.")
                    .font(AppFont.regular(14))
                    .foregroundColor(Color(hex: "#788092"))

                Button {
                    focusedField = nil
                    viewModel.changePhoneNumber()
                } label: {
                    Text("Change phone number")
                        .font(AppFont.semi_bold(14))
                        .foregroundColor(Color(hex: "#00A3E0"))
                }
                .buttonStyle(.plain)
                .padding(.top, 2)
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("Verification Code")
                        .font(AppFont.regular(14))
                        .foregroundStyle(Color.black)

                    Text("*")
                        .font(AppFont.regular(14))
                        .foregroundStyle(Color("SecColor"))
                        .accessibilityHidden(true)
                }

                HStack(spacing: 8) {
                    TextField(
                        "",
                        text: Binding(
                            get: { viewModel.otpCode },
                            set: { viewModel.updateOtpInput($0) }
                        ),
                        prompt: Text("6-digit code").foregroundColor(Color.gray)
                    )
                    .font(AppFont.medium(18))
                    .foregroundStyle(Color.black)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .focused($focusedField, equals: .otp)
                    .accessibilityLabel("Verification Code, required")

                    if !viewModel.otpCode.isEmpty {
                        Button {
                            viewModel.otpCode = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(Color.gray.opacity(0.8))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Clear Verification Code")
                    }
                }
                .padding(.horizontal, 14)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.white)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(
                            focusedField == .otp ? Color.black : Color.gray.opacity(0.7),
                            lineWidth: focusedField == .otp ? 1.5 : 1
                        )
                )
                .contentShape(RoundedRectangle(cornerRadius: 4))
                .onTapGesture {
                    focusedField = .otp
                }
            }

            HStack {
                Text("Didn't receive the code?")
                    .font(AppFont.regular(14))
                    .foregroundColor(Color(hex: "#788092"))

                if viewModel.resendCooldownSeconds > 0 {
                    Text("Resend in \(viewModel.resendCooldownSeconds)s")
                        .font(AppFont.medium(14))
                        .foregroundColor(Color(hex: "#9DA3B4"))
                } else {
                    Button {
                        focusedField = nil
                        viewModel.resendVerificationCode()
                    } label: {
                        Text("Resend Code")
                            .font(AppFont.semi_bold(14))
                            .foregroundColor(Color(hex: "#00A3E0"))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Bottom Action Button

    @ViewBuilder
    private var bottomActionButton: some View {
        switch viewModel.step {
        case .enterPhone:
            if viewModel.canSendVerificationCode {
                PrimaryButton(buttonText: "Save") {
                    focusedField = nil
                    viewModel.sendVerificationCode()
                }
                .frame(maxWidth: .infinity)
            } else {
                DisabledButton(buttonText: "Save")
                    .frame(maxWidth: .infinity)
            }

        case .verifyOtp:
            if viewModel.canVerifyOtp {
                PrimaryButton(buttonText: "Verify & Save") {
                    focusedField = nil
                    viewModel.verifyOtpAndSave()
                }
                .frame(maxWidth: .infinity)
            } else {
                DisabledButton(buttonText: "Verify & Save")
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview {
    CompatibleNavigationView {
        EditPhoneNumberScreen(phoneNumber: "+2348055578829", navVm: MainNavViewModel())
    }
}

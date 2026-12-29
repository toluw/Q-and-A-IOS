//
//  MainApi.swift
//  Q and A
//
//  Created by GIGL-PC on 21/08/2026.
//

import Foundation
import Moya



enum MainApi {
    case getAccount(email: String)
    case setAccount(body: SetAccountBody)
    case getAgentPayoutHistory(email: String)
    case getCbtPayoutHistory(email: String)
    case getAgentIncome(email: String)
    case getIncome(email: String)
    case getPortalData(email: String)
   
    case getUserPayments(email: String, page: String)
    case getPaymentDetail(type: String, reference: String)
    case deactivate(deactivateBody: DeactivateBody)
    case updateToken(updateTokenBody: UpdateTokenBody)
    case initiateTransaction(paystackData: PaystackData)
    case verifyPayment(reference: String)
    case getBank
    case updateImage(updateImageBody: UpdateImageBody)
    case updatePhone(updatePhoneBody: UpdatePhoneBody)
    case getUser(email: String)
    
}


extension MainApi: TargetType{
    
    var baseURL: URL {
        return URL(string: baseUrl)!
    }
    
    var path: String {
        switch self{
        case .getAccount: return "v2/get_account.php"
        case .setAccount: return "v2/set_account.php"
        case .getAgentPayoutHistory:
            return "v2/get_agent_payout_history.php"
        case .getCbtPayoutHistory:
            return "v2/get_cbt_payout_history.php"
        case .getAgentIncome:
            return "v2/get_agent_income.php"
        case .getIncome:
            return "v2/get_income.php"
        case .getPortalData:
            return "v2/get_portal_data.php"
            
        case .getUserPayments:
            return "v2/get_user_payments.php"
        case .getPaymentDetail:
            return "v2/get_payment_details.php"
        case .deactivate:
            return "v2/deactivate.php"
        case .updateToken:
           return "v2/update_ios_token.php"
        case .initiateTransaction:
           return "v2/initialize.php"
        case .verifyPayment(reference: let reference):
            return "v2/verify.php"
        case .getBank:
           return  "v2/bank.php"
        case .updateImage:
            return "v2/update_image.php"
        case .updatePhone:
            return "v2/update_phone.php"
        case .getUser:
            return "v2/get_user.php"
        }
        
    }
    
    var method: Moya.Method {
        switch self{
        case .getAccount, .setAccount: .post
        case .getAgentPayoutHistory:
            .get
        case .getCbtPayoutHistory:
            .get
        case .getAgentIncome:
            .get
        case .getIncome:
            .get
        case .getPortalData:
            .get
            
        case .getUserPayments:
            .get
        case .getPaymentDetail:
            .get
        case .deactivate:
            .post
        case .updateToken:
            .post
        case .initiateTransaction(paystackData: let paystackData):
                .post
        case .verifyPayment(reference: let reference):
                .get
        case .getBank:
                .get
        case .updateImage:
                .post
        case .updatePhone:
                .post
        case .getUser:
                .get
        }
    }
    
    var task: Moya.Task {
        switch self{
        case .getAccount(let email):
            return .requestParameters(parameters: ["email": email], encoding: JSONEncoding.default)
        case .setAccount(let body):
            return .requestJSONEncodable(body)
        case .getAgentPayoutHistory(let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
        case .getCbtPayoutHistory(let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
        case .getAgentIncome(let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
        case .getIncome(let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
        case .getPortalData(email: let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
            
        case .getUserPayments(email: let email, page: let page):
            do{
                var params: [String: Any] = [:]
                params.addOptional(key: "email", value: email)
                params.addOptional(key: "page", value: page)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
        case .getPaymentDetail(type: let type, reference: let reference):
            do{
                var params: [String: Any] = [:]
                params.addOptional(key: "type", value: type)
                params.addOptional(key: "reference", value: reference)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
        case .deactivate(deactivateBody: let deactivateBody):
            return .requestJSONEncodable(deactivateBody)
        case .updateToken(updateTokenBody: let updateTokenBody):
            return .requestJSONEncodable(updateTokenBody)
        case .initiateTransaction(paystackData: let paystackData):
            return .requestJSONEncodable(paystackData)
        case .verifyPayment(reference: let reference):
            do{
                var params: [String: Any] = [:]
                
                params.addOptional(key: "ref", value: reference)
                
                return .requestParameters(
                    parameters: params,
                    encoding: URLEncoding.queryString
                )
            }
        case .getBank:
            return .requestPlain
        case .updateImage(let updateImageBody):
            return .requestJSONEncodable(updateImageBody)
        case .updatePhone(let updatePhoneBody):
            return .requestJSONEncodable(updatePhoneBody)
        case .getUser(let email):
            return .requestParameters(parameters: ["email": email], encoding: URLEncoding.queryString)
        }
        
    }
    
    var headers: [String : String]? {
        return ["Content-Type": "application/json", "Key": apiKey]
    }
    
    
    
}




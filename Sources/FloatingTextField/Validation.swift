//
//  Validation.swift
//  FloatingTextField
//
//  Created by Nurbek Abdulakhat on 26/8/25.
//


import Foundation

public protocol FloatingTextFieldValidating {
    func validate(_ text: String?) -> FloatingTextFieldValidationResult
}

public enum FloatingTextFieldValidationResult: Equatable {
    case success
    case failure(message: String)
}

public struct BlockValidator: FloatingTextFieldValidating {
    private let block: (String?) -> FloatingTextFieldValidationResult
    public init(_ block: @escaping (String?) -> FloatingTextFieldValidationResult) { self.block = block }
    public func validate(_ text: String?) -> FloatingTextFieldValidationResult { block(text) }
}

//
//  FloatingTextFieldTheme.swift
//  FloatingTextField
//
//  Created by Nurbek Abdulakhat on 26/8/25.
//

import UIKit

public struct FloatingTextFieldTheme: Equatable {
    public var cornerRadius: CGFloat
    public var borderWidth: CGFloat
    
    public var borderColor: UIColor
    public var borderFocusedColor: UIColor
    public var borderErrorColor: UIColor
    public var fillColor: UIColor
    
    public var textColor: UIColor
    public var placeholderColor: UIColor
    public var floatingLabelColor: UIColor
    public var floatingLabelFocusedColor: UIColor
    public var errorColor: UIColor
    public var cursorColor: UIColor?
    
    public var textFont: UIFont
    public var floatingLabelFont: UIFont
    public var errorFont: UIFont
    
    public var contentInsets: UIEdgeInsets
    public var floatingLabelInsets: UIEdgeInsets
    public var verticalSpacingToError: CGFloat
    
    public init(
        cornerRadius: CGFloat = 8,
        borderWidth: CGFloat = 1.5,
        borderColor: UIColor = UIColor(red: 223/255, green: 225/255, blue: 229/255, alpha: 1),
        borderFocusedColor: UIColor = .systemBlue,
        borderErrorColor: UIColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1),
        fillColor: UIColor = .clear,
        textColor: UIColor = .label,
        placeholderColor: UIColor = .placeholderText,
        floatingLabelColor: UIColor = .placeholderText,
        floatingLabelFocusedColor: UIColor = .secondaryLabel,
        errorColor: UIColor = UIColor(red: 239/255, green: 68/255, blue: 68/255, alpha: 1),
        cursorColor: UIColor? = nil,
        textFont: UIFont = UIFont.preferredFont(forTextStyle: .body),
        floatingLabelFont: UIFont = UIFont.preferredFont(forTextStyle: .footnote),
        errorFont: UIFont = UIFont.preferredFont(forTextStyle: .footnote),
        contentInsets: UIEdgeInsets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12),
        floatingLabelInsets: UIEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12),
        verticalSpacingToError: CGFloat = 8
    ) {
        self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth
        self.borderColor = borderColor
        self.borderFocusedColor = borderFocusedColor
        self.borderErrorColor = borderErrorColor
        self.fillColor = fillColor
        self.textColor = textColor
        self.placeholderColor = placeholderColor
        self.floatingLabelColor = floatingLabelColor
        self.floatingLabelFocusedColor = floatingLabelFocusedColor
        self.errorColor = errorColor
        self.cursorColor = cursorColor
        self.textFont = textFont
        self.floatingLabelFont = floatingLabelFont
        self.errorFont = errorFont
        self.contentInsets = contentInsets
        self.floatingLabelInsets = floatingLabelInsets
        self.verticalSpacingToError = verticalSpacingToError
    }
    
    public static var `default`: FloatingTextFieldTheme { .init() }
}

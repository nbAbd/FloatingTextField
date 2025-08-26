//
//  DelegateProxy.swift
//  FloatingTextField
//
//  Created by Nurbek Abdulakhat on 26/8/25.
//

import UIKit

// MARK: - Delegate proxy

final class DelegateProxy: NSObject, UITextFieldDelegate {
    weak var owner: FloatingTextField?
    weak var external: UITextFieldDelegate?
    
    init(owner: FloatingTextField) {
        self.owner = owner
        self.external = owner.delegate
        super.init()
    }
    
    // Keep external delegate updated if changed after setup
    override func responds(to aSelector: Selector!) -> Bool {
        if super.responds(to: aSelector) { return true }
        return (external?.responds(to: aSelector) ?? false)
    }
    
    override func forwardingTarget(for aSelector: Selector!) -> Any? {
        external
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if let should = external?.textFieldShouldBeginEditing?(textField) { return should }
        return true
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        if let should = external?.textFieldShouldEndEditing?(textField) { return should }
        return true
    }
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        external?.textFieldDidBeginEditing?(textField)
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        external?.textFieldDidEndEditing?(textField)
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let should = external?.textField?(textField, shouldChangeCharactersIn: range, replacementString: string) {
            return should
        }
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if let should = external?.textFieldShouldReturn?(textField) { return should }
        return true
    }
}

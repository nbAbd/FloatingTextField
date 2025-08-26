// The Swift Programming Language
// https://docs.swift.org/swift-book

import UIKit

public final class FloatingTextField: UIControl {
    
    // MARK: - Public API
    
    public weak var delegate: UITextFieldDelegate? {
        didSet {
            // Keep proxy installed and update its external target
            textField.delegate = delegateProxy
            delegateProxy.external = delegate
        }
    }
    
    public var theme: FloatingTextFieldTheme = .default {
        didSet { applyTheme(); setNeedsLayout() }
    }
    
    public var validator: FloatingTextFieldValidating?
    
    public var text: String? {
        get { textField.text }
        set {
            textField.text = newValue
            updateState(animated: false)
            updateFloatingLabel(animated: false)
        }
    }
    
    public var placeholder: String? {
        didSet {
            floatingLabel.text = placeholder
            accessibilityLabel = placeholder
        }
    }
    
    public var errorText: String? {
        didSet { setError(errorText, animated: true) }
    }
    
    public override var isEnabled: Bool {
        didSet { textField.isEnabled = isEnabled; updateState(animated: false) }
    }
    
    // Expose common UITextField configuration
    public var keyboardType: UIKeyboardType {
        get { textField.keyboardType }
        set { textField.keyboardType = newValue }
    }
    
    public var textContentType: UITextContentType! {
        get { textField.textContentType }
        set { textField.textContentType = newValue }
    }
    
    public var returnKeyType: UIReturnKeyType {
        get { textField.returnKeyType }
        set { textField.returnKeyType = newValue }
    }
    
    public var isSecureTextEntry: Bool {
        get { textField.isSecureTextEntry }
        set { textField.isSecureTextEntry = newValue }
    }
    
    // MARK: - Subviews
    
    private let containerView = UIView()
    private let textField = UITextField()
    private let floatingLabelContainer = UIView()
    private let floatingLabel = UILabel()
    private let errorLabel = UILabel()
    
    // MARK: - Layers
    
    private let borderLayer = CAShapeLayer()
    private let fillLayer = CAShapeLayer()
    
    // MARK: - Constraints
    
    private var errorHeightConstraint: NSLayoutConstraint!
    private var containerHeightConstraint: NSLayoutConstraint!
    
    // Floating label constraint set (mutually exclusive)
    // Resting: centered with the text
    private var labelCenterYConstraint: NSLayoutConstraint!
    // Floated: centerY aligned to the input field border (top border line)
    private var labelBorderCenterYConstraint: NSLayoutConstraint!
    
    // MARK: - State
    
    private enum ControlState {
        case normal
        case focused
        case error
        case disabled
    }
    
    private var controlState: ControlState = .normal
    private var isLabelFloated: Bool = false
    
    // MARK: - Constants (tweak if needed)
    // Label scales down when floated
    private let floatedScale: CGFloat = 0.85
    private let notchCornerRadius: CGFloat = 4
    
    // Delegate proxy to keep our delegate and still listen to events
    private lazy var delegateProxy = DelegateProxy(owner: self)
    
    // MARK: - Init
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }
    
    // MARK: - UIControl
    
    public override var isFirstResponder: Bool { textField.isFirstResponder }
    public override func becomeFirstResponder() -> Bool { textField.becomeFirstResponder() }
    public override func resignFirstResponder() -> Bool { textField.resignFirstResponder() }
    public override var canBecomeFirstResponder: Bool { textField.canBecomeFirstResponder }
    
    // MARK: - View Lifecycle
    
    public override func layoutSubviews() {
        super.layoutSubviews()
        
        // Update rounded rect layers
        let path = UIBezierPath(roundedRect: containerView.bounds, cornerRadius: theme.cornerRadius).cgPath
        borderLayer.path = path
        fillLayer.path = path
        
        // Keep the background that creates the notch in sync
        floatingLabelContainer.layer.cornerRadius = notchCornerRadius
    }
    
    public override func didMoveToSuperview() {
        super.didMoveToSuperview()
        // Make the label container match superview's background to "cut" the top border under it
        floatingLabelContainer.backgroundColor = superview?.backgroundColor ?? .systemBackground
    }
    
    public override func didMoveToWindow() {
        super.didMoveToWindow()
        floatingLabelContainer.backgroundColor = superview?.backgroundColor ?? .systemBackground
    }
    
    public override var intrinsicContentSize: CGSize {
        // Base container height + floating label top offset + error label if visible
        let base: CGFloat = 44
        let topPadding: CGFloat = 14
        let errorHeight: CGFloat = errorLabel.isHidden ? 0 : (errorLabel.font.lineHeight + theme.verticalSpacingToError)
        return CGSize(width: UIView.noIntrinsicMetric, height: topPadding + base + errorHeight)
    }
    
    public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        applyTheme() // handle dynamic colors
        applyLabelColor() // re-apply colors on appearance changes
    }
    
    // MARK: - Setup
    
    private func setup() {
        isAccessibilityElement = true
        accessibilityTraits = [.staticText, .updatesFrequently]
        
        // Container
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.addSublayer(fillLayer)
        containerView.layer.addSublayer(borderLayer)
        addSubview(containerView)
        
        // Text field
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.backgroundColor = .clear
        textField.adjustsFontForContentSizeCategory = true
        textField.clearButtonMode = .never
        textField.placeholder = nil // we use floating label instead
        textField.delegate = delegateProxy
        textField.addTarget(self, action: #selector(editingDidBegin), for: .editingDidBegin)
        textField.addTarget(self, action: #selector(editingDidEnd), for: .editingDidEnd)
        textField.addTarget(self, action: #selector(editingChanged), for: .editingChanged)
        containerView.addSubview(textField)
        
        // Floating label (sits above the container when floated, and inside when resting)
        floatingLabelContainer.translatesAutoresizingMaskIntoConstraints = false
        floatingLabelContainer.isUserInteractionEnabled = false // never intercept touches
        floatingLabelContainer.clipsToBounds = true
        addSubview(floatingLabelContainer)
        
        floatingLabel.translatesAutoresizingMaskIntoConstraints = false
        floatingLabel.setContentHuggingPriority(.required, for: .horizontal)
        floatingLabel.adjustsFontForContentSizeCategory = true
        floatingLabelContainer.addSubview(floatingLabel)
        
        // Error label
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        errorLabel.adjustsFontForContentSizeCategory = true
        errorLabel.numberOfLines = 0
        addSubview(errorLabel)
        
        // Constraints
        let topPadding: CGFloat = 14
        containerHeightConstraint = containerView.heightAnchor.constraint(equalToConstant: 44)
        
        NSLayoutConstraint.activate([
            // Container
            containerView.topAnchor.constraint(equalTo: topAnchor, constant: topPadding),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerHeightConstraint,
            
            // TextField inside container
            textField.topAnchor.constraint(equalTo: containerView.topAnchor, constant: theme.contentInsets.top),
            textField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: theme.contentInsets.left),
            textField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -theme.contentInsets.right),
            textField.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -theme.contentInsets.bottom),
            
            // Floating label, width hugs text with side insets
            floatingLabel.leadingAnchor.constraint(equalTo: floatingLabelContainer.leadingAnchor, constant: 6),
            floatingLabel.trailingAnchor.constraint(equalTo: floatingLabelContainer.trailingAnchor, constant: -6),
            floatingLabel.topAnchor.constraint(equalTo: floatingLabelContainer.topAnchor),
            floatingLabel.bottomAnchor.constraint(equalTo: floatingLabelContainer.bottomAnchor),
            
            // Error label
            errorLabel.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: theme.verticalSpacingToError),
            errorLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            errorLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
        ])
        
        // Horizontal position for the floating label container
        let labelLeading = floatingLabelContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: theme.floatingLabelInsets.left)
        labelLeading.isActive = true
        
        // Two alternative positions for the label container:
        // 1) Floated: centerY equals the input field top border line
        labelBorderCenterYConstraint = floatingLabelContainer.centerYAnchor.constraint(equalTo: containerView.topAnchor)
        // 2) Resting: inside the field, vertically centered with the text
        labelCenterYConstraint = floatingLabelContainer.centerYAnchor.constraint(equalTo: textField.centerYAnchor)
        
        // Start in resting state
        labelCenterYConstraint.isActive = true
        labelBorderCenterYConstraint.isActive = false
        
        errorHeightConstraint = errorLabel.heightAnchor.constraint(equalToConstant: 0)
        errorHeightConstraint.isActive = true
        errorLabel.isHidden = true
        
        // Tap anywhere to focus
        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tap)
        
        applyTheme()
        updateState(animated: false)
        updateFloatingLabel(animated: false)
    }
    
    // MARK: - Theming
    
    private func applyTheme() {
        containerView.backgroundColor = .clear
        fillLayer.fillColor = theme.fillColor.resolvedColor(with: traitCollection).cgColor
        borderLayer.lineWidth = theme.borderWidth
        borderLayer.fillColor = UIColor.clear.cgColor
        
        floatingLabel.font = theme.floatingLabelFont
        textField.font = theme.textFont
        errorLabel.font = theme.errorFont
        
        textField.textColor = theme.textColor
        errorLabel.textColor = theme.errorColor
        
        if let cursor = theme.cursorColor {
            textField.tintColor = cursor
        }
        
        applyLabelColor()
        setNeedsLayout()
    }
    
    // MARK: - Public behaviors
    
    public func setError(_ message: String?, animated: Bool) {
        errorLabel.text = message
        let hasError = (message?.isEmpty == false)
        
        if hasError {
            errorLabel.isHidden = false
            errorHeightConstraint.isActive = false
        } else {
            errorLabel.isHidden = true
            errorHeightConstraint.isActive = true
        }
        
        updateState(animated: animated)
        updateFloatingLabel(animated: animated)
        invalidateIntrinsicContentSize()
        
        if animated {
            UIView.animate(withDuration: 0.25) { self.layoutIfNeeded() }
        } else {
            setNeedsLayout()
        }
        
        // Accessibility
        accessibilityHint = hasError ? message : nil
    }
    
    // MARK: - Floating label
    
    private func shouldFloatLabel() -> Bool {
        // Material: float when focused OR when there is text
        if textField.isFirstResponder { return true }
        let hasText = !(textField.text?.isEmpty ?? true)
        return hasText
    }
    
    private func updateFloatingLabel(animated: Bool) {
        // Always update color first (Material changes color immediately on focus/error)
        applyLabelColor()
        
        let targetFloated = shouldFloatLabel()
        // If floating state doesn't change, still ensure color was updated, then return
        guard targetFloated != isLabelFloated else { return }
        
        isLabelFloated = targetFloated
        
        // Toggle constraints
        labelBorderCenterYConstraint.isActive = targetFloated
        labelCenterYConstraint.isActive = !targetFloated
        
        // Scale animation to emphasize float
        let applyChanges = {
            self.floatingLabel.transform = targetFloated
            ? CGAffineTransform(scaleX: self.floatedScale, y: self.floatedScale)
            : .identity
            self.layoutIfNeeded()
        }
        
        if animated {
            UIView.animate(withDuration: 0.22,
                           delay: 0,
                           usingSpringWithDamping: 0.95,
                           initialSpringVelocity: 0.2,
                           options: [.curveEaseInOut, .beginFromCurrentState]) {
                applyChanges()
            }
        } else {
            applyChanges()
        }
    }
    
    private func applyLabelColor() {
        // When label is resting and there's no text and no focus, use placeholder color.
        let restingPlaceholder = (!shouldFloatLabel())
        
        if !errorLabel.isHidden {
            floatingLabel.textColor = theme.borderErrorColor
            return
        }
        
        if !isEnabled {
            floatingLabel.textColor = theme.floatingLabelColor.withAlphaComponent(0.6)
            return
        }
        
        if textField.isFirstResponder {
            floatingLabel.textColor = theme.floatingLabelFocusedColor
            return
        }
        
        // Not focused
        floatingLabel.textColor = restingPlaceholder ? theme.placeholderColor : theme.floatingLabelColor
    }
    
    // MARK: - Events
    
    @objc private func handleTap() {
        _ = becomeFirstResponder()
        sendActions(for: .primaryActionTriggered)
        // Focus implies color change + possible float
        updateState(animated: true)
        updateFloatingLabel(animated: true)
    }
    
    @objc private func editingDidBegin() {
        updateState(animated: true)
        updateFloatingLabel(animated: true)
        sendActions(for: .editingDidBegin)
    }
    
    @objc private func editingDidEnd() {
        if let validator {
            switch validator.validate(textField.text) {
                case .success:
                    setError(nil, animated: true)
                case .failure(let msg):
                    setError(msg, animated: true)
            }
        } else {
            // Even without validator, refresh label/border for non-focused state
            updateState(animated: true)
            updateFloatingLabel(animated: true)
        }
        sendActions(for: .editingDidEnd)
    }
    
    @objc private func editingChanged() {
        sendActions(for: .editingChanged)
        // Optional: clear error on change
        if errorLabel.isHidden == false { setError(nil, animated: true) }
        // Material changes color while typing (focused color if focused)
        updateState(animated: true)
        updateFloatingLabel(animated: true)
    }
    
    // MARK: - State updates
    
    private func updateState(animated: Bool) {
        let nextState: ControlState
        if !isEnabled {
            nextState = .disabled
        } else if !errorLabel.isHidden {
            nextState = .error
        } else if textField.isFirstResponder {
            nextState = .focused
        } else {
            nextState = .normal
        }
        
        controlState = nextState
        
        let borderColor: UIColor
        
        switch controlState {
            case .normal:
                borderColor = theme.borderColor
            case .focused:
                borderColor = theme.borderFocusedColor
            case .error:
                borderColor = theme.borderErrorColor
            case .disabled:
                borderColor = theme.borderColor.withAlphaComponent(0.5)
        }
        
        borderLayer.strokeColor = borderColor.resolvedColor(with: traitCollection).cgColor
        applyLabelColor() // keep label color in sync with state
        
        if animated {
            CATransaction.begin()
            CATransaction.setAnimationDuration(0.25)
            borderLayer.removeAllAnimations()
            let animation = CABasicAnimation(keyPath: "strokeColor")
            animation.fromValue = borderLayer.presentation()?.strokeColor ?? borderLayer.strokeColor
            animation.toValue = borderLayer.strokeColor
            borderLayer.add(animation, forKey: "strokeColor")
            CATransaction.commit()
        }
    }
}

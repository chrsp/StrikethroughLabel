//
//  StrikethroughLabel.swift
//  StrikethroughLabel
//
//  Created by Charles Prado on 07/04/20.
//  Copyright © 2020 Charles Prado. All rights reserved.
//

import UIKit

open class StrikethroughLabel: UILabel {
    
    private var strikeTextLayers = [CAShapeLayer]()

    public func hideStrikeTextLayer() {
        self.strikeTextLayers.forEach { layer in layer.removeFromSuperlayer() }
    }

    public func showStrikeTextLayer() {
        self.strikeThroughText(duration: 0.0)
    }

    public func strikeThroughText(duration: TimeInterval = 0.3, lineColor: UIColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)) {
        self.strikeTextLayers.forEach { layer in layer.removeFromSuperlayer() }

        func strikeThroughText(line: Int, inLines lines: [String]) {
            let baseYPosition = (font.lineHeight * (CGFloat(line - 1) + 0.5))
            guard baseYPosition < self.frame.height else { return }

            let path = UIBezierPath()
            path.move(to: CGPoint(x: -4, y: baseYPosition))

            let attributedText = NSAttributedString(string: lines[line - 1].trimmingCharacters(in: .whitespaces),
                    attributes: [.font: self.font])
            let lineMaxX = maxXForLine(withText: attributedText,
                    labelWidth: self.bounds.width) + 4

            path.addLine(to: CGPoint(x: lineMaxX, y: baseYPosition))

            let shapeLayer = CAShapeLayer()
            shapeLayer.fillColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 0).cgColor
            shapeLayer.strokeColor = lineColor.cgColor
            shapeLayer.lineWidth = 1
            shapeLayer.path = path.cgPath

            self.layer.addSublayer(shapeLayer)
            let animation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = 0
            animation.duration = duration
            shapeLayer.add(animation, forKey: "strikeThroughTextAnimation")

            self.strikeTextLayers.append(shapeLayer)
        }

        let lines = self.lines(forLabel: self) ?? []

        for (lineIndex, line) in lines.enumerated() {
            strikeThroughText(line: lineIndex + 1, inLines: lines)
        }
    }

    private func lines(forLabel: UILabel) -> [String]? {

        guard let text = text, let font = font else { return nil }

        let attStr = NSMutableAttributedString(string: text)
        attStr.addAttribute(NSAttributedString.Key.font, value: font, range: NSRange(location: 0, length: attStr.length))

        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: CGSize(width: self.frame.width - self.contentEdgeInsets.left - self.contentEdgeInsets.right,
                height: .greatestFiniteMagnitude))
        let textStorage = NSTextStorage(attributedString: attStr)

        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = self.lineBreakMode
        textContainer.maximumNumberOfLines = 0

        layoutManager.ensureLayout(for: textContainer)

        var linesArray: [String] = []

        let textRange = NSRange(location: 0, length: attStr.length)
        layoutManager.enumerateLineFragments(in: textRange) { (fragmentRange, _, _, _) in
            let lineString = (text as NSString).substring(with: fragmentRange)
            linesArray.append(lineString)
        }

        if self.numberOfLines > 0 {
            linesArray = Array(linesArray.prefix(self.numberOfLines))
        }

        return linesArray
    }

    private func maxXForLine(withText text: NSAttributedString, labelWidth: CGFloat) -> CGFloat {
        let labelSize = CGSize(width: labelWidth, height: .infinity)
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: labelSize)
        let textStorage = NSTextStorage(attributedString: text)

        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = self.lineBreakMode
        textContainer.maximumNumberOfLines = 0

        let lastGlyphIndex = layoutManager.glyphIndexForCharacter(at: text.length - 1)
        let lastLineFragmentRect = layoutManager.lineFragmentUsedRect(forGlyphAt: lastGlyphIndex,
                effectiveRange: nil)

        return lastLineFragmentRect.maxX
    }
}

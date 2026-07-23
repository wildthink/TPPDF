//
//  PDFInlineAttachment.swift
//  TPPDF
//
//  Created by WildThink on 23.07.2026.
//  Copyright © 2016-2025 techprimate GmbH. All rights reserved.
//

import Foundation

#if os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
    import UIKit
#else
    import AppKit
#endif

/// Image content measured and drawn as part of an attributed text line.
///
/// ``ascent`` and ``descent`` position the attachment relative to the text
/// baseline. Their sum is the attachment's rendered height.
public final class PDFInlineAttachment: NSObject {
    /// Image drawn for this attachment.
    public let image: Image

    /// Horizontal advance reserved in the text line.
    public let width: CGFloat

    /// Height above the text baseline.
    public let ascent: CGFloat

    /// Height below the text baseline.
    public let descent: CGFloat

    /// Textual alternative retained with the attachment.
    public let accessibilityText: String?

    /// Creates an inline attachment with explicit typographic metrics.
    public init(
        image: Image,
        width: CGFloat,
        ascent: CGFloat,
        descent: CGFloat = 0,
        accessibilityText: String? = nil
    ) {
        precondition(width >= 0, "Attachment width must not be negative")
        precondition(ascent >= 0, "Attachment ascent must not be negative")
        precondition(descent >= 0, "Attachment descent must not be negative")

        self.image = image
        self.width = width
        self.ascent = ascent
        self.descent = descent
        self.accessibilityText = accessibilityText
    }
}

public extension NSAttributedString.Key {
    /// Attribute whose value is a ``PDFInlineAttachment``.
    static let pdfInlineAttachment = NSAttributedString.Key("techprimate.tppdf.inlineAttachment")
}

public extension NSAttributedString {
    /// Creates an attributed object-replacement character backed by `attachment`.
    static func pdfInlineAttachment(_ attachment: PDFInlineAttachment) -> NSAttributedString {
        NSAttributedString(
            string: "\u{FFFC}",
            attributes: [.pdfInlineAttachment: attachment]
        )
    }
}

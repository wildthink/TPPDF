//
//  PDFAttributedTextObject_Spec.swift
//  TPPDF
//
//  Created by Philip Niedertscheider on 11.05.2017.
//  Copyright © 2016-2025 techprimate GmbH. All rights reserved.
//

import Foundation
import CoreText
import Nimble
import Quick
@testable import TPPDF

class PDFAttributedTextObject_Spec: QuickSpec {
    override func spec() {
        describe("PDFAttributedTextObject") {
            describe("initializer") {
                let simpleText = "example"

                it("can be initialized with a simple object") {
                    let simpleTextObject = PDFSimpleText(text: simpleText)

                    let textObject = PDFAttributedTextObject(text: simpleTextObject)
                    expect(textObject.simpleText).toNot(beNil())
                    expect(textObject.attributedText).to(beNil())
                }

                it("can be initialized with a simple object") {
                    let attributedText = NSAttributedString(string: simpleText)
                    let attributedTextObject = PDFAttributedText(text: attributedText)

                    let textObject = PDFAttributedTextObject(text: attributedTextObject)
                    expect(textObject.simpleText).to(beNil())
                    expect(textObject.attributedText).toNot(beNil())
                }

                it("can not be initialized with a custom object") {
                    #if arch(x86_64)
                        class CustomTextObject: PDFText {}

                        let custom = CustomTextObject()
                        expect {
                            _ = PDFAttributedTextObject(text: custom)
                        }.to(throwAssertion())
                    #endif
                }
            }

            describe("inline attachments") {
                it("uses attachment metrics for Core Text layout") {
                    #if os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
                        let image = Image()
                    #else
                        let image = Image(size: CGSize(width: 34, height: 24))
                    #endif
                    let attachment = PDFInlineAttachment(
                        image: image,
                        width: 17,
                        ascent: 9,
                        descent: 3,
                        accessibilityText: "formula"
                    )
                    let source = NSAttributedString.pdfInlineAttachment(attachment)
                    let prepared = PDFAttributedTextObject.preparingInlineAttachments(in: source)
                    let line = CTLineCreateWithAttributedString(prepared)

                    var ascent: CGFloat = 0
                    var descent: CGFloat = 0
                    let width = CTLineGetTypographicBounds(line, &ascent, &descent, nil)

                    expect(width).to(beCloseTo(17))
                    expect(ascent).to(beCloseTo(9))
                    expect(descent).to(beCloseTo(3))
                    expect(prepared.attribute(.pdfInlineAttachment, at: 0, effectiveRange: nil) as? PDFInlineAttachment)
                        === attachment
                    expect(
                        prepared.attribute(
                            NSAttributedString.Key(kCTRunDelegateAttributeName as String),
                            at: 0,
                            effectiveRange: nil
                        )
                    ).toNot(beNil())
                }

                it("calculates an attachment frame relative to the text baseline") {
                    #if os(iOS) || os(tvOS) || os(watchOS) || os(visionOS)
                        let image = Image()
                    #else
                        let image = Image(size: CGSize(width: 34, height: 24))
                    #endif
                    let attachment = PDFInlineAttachment(
                        image: image,
                        width: 17,
                        ascent: 9,
                        descent: 3
                    )
                    let prepared = PDFAttributedTextObject.preparingInlineAttachments(
                        in: .pdfInlineAttachment(attachment)
                    )
                    let framesetter = CTFramesetterCreateWithAttributedString(prepared)
                    let path = CGPath(rect: CGRect(x: 0, y: 0, width: 100, height: 40), transform: nil)
                    let frame = CTFramesetterCreateFrame(
                        framesetter,
                        CFRange(location: 0, length: prepared.length),
                        path,
                        nil
                    )

                    let attachments = PDFAttributedTextObject.inlineAttachmentFrames(
                        in: frame,
                        documentFrame: CGRect(x: 20, y: 30, width: 100, height: 40)
                    )

                    expect(attachments.count) == 1
                    expect(attachments.first?.attachment) === attachment
                    expect(attachments.first?.frame.width).to(beCloseTo(17))
                    expect(attachments.first?.frame.height).to(beCloseTo(12))
                    expect(attachments.first?.frame.minX).to(beCloseTo(20))
                    expect(attachments.first?.frame.minY).to(beGreaterThanOrEqualTo(30))
                    expect(attachments.first?.frame.maxY).to(beLessThanOrEqualTo(70))
                }
            }
        }
    }
}

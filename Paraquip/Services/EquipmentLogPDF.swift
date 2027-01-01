import CoreGraphics
import CoreText
import CoreTransferable
import Foundation
import UniformTypeIdentifiers

// Snapshot the log on the view's context. Sharing needs neither managed objects nor private attachments.
struct EquipmentLogPDF: Transferable {
    let name: String
    let size: String
    let checks: [Date]
    let purchase: Date?

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .pdf) { log in
            try log.pdfData()
        }
        .suggestedFileName("Paraquip.pdf")
    }

    func pdfData() throws -> Data {
        let data = NSMutableData()
        var page = CGRect(x: 0, y: 0, width: 595, height: 842)
        guard let consumer = CGDataConsumer(data: data),
              let context = CGContext(consumer: consumer, mediaBox: &page, nil) else {
            throw CocoaError(.fileWriteUnknown)
        }

        var entries = checks.sorted(by: >).map { (String(localized: "Check"), $0) }
        if let purchase {
            entries.append((String(localized: "Purchase"), purchase))
        }

        let rowsPerPage = 20
        let pages = max(1, (entries.count + rowsPerPage - 1) / rowsPerPage)
        let accent = CGColor(red: 0.04, green: 0.35, blue: 0.41, alpha: 1)
        let ink = CGColor(gray: 0.14, alpha: 1)

        func label(_ text: String, x: CGFloat, y: CGFloat, points: CGFloat, color: CGColor, bold: Bool = false) {
            let font = CTFontCreateWithName((bold ? "Helvetica-Bold" : "Helvetica") as CFString, points, nil)
            let attributes: [NSAttributedString.Key: Any] = [
                NSAttributedString.Key(kCTFontAttributeName as String): font,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String): color
            ]
            let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
            let ellipsis = CTLineCreateWithAttributedString(NSAttributedString(string: "…", attributes: attributes))
            context.textPosition = CGPoint(x: x, y: y)
            CTLineDraw(CTLineCreateTruncatedLine(line, page.width - x - 48, .end, ellipsis) ?? line, context)
        }

        for index in 0..<pages {
            context.beginPDFPage(nil)
            label(String(localized: "Check Log"), x: 48, y: 782, points: 14, color: accent, bold: true)
            label(name, x: 48, y: 744, points: 24, color: ink, bold: true)
            if !size.isEmpty {
                label(String(localized: "Size \(size)"), x: 48, y: 720, points: 13, color: ink)
            }
            context.setFillColor(accent)
            context.fill(CGRect(x: 48, y: 696, width: page.width - 96, height: 2))
            let rows = entries.dropFirst(index * rowsPerPage).prefix(rowsPerPage)
            for (offset, entry) in rows.enumerated() {
                let y = 670 - CGFloat(offset) * 30
                label(entry.0, x: 48, y: y, points: 13, color: ink, bold: true)
                label(entry.1.formatted(date: .long, time: .omitted), x: 228, y: y, points: 13, color: ink)
                context.setFillColor(CGColor(gray: 0.88, alpha: 1))
                context.fill(CGRect(x: 48, y: y - 10, width: page.width - 96, height: 0.5))
            }
            label("Paraquip", x: 48, y: 42, points: 11, color: accent, bold: true)
            label("\(index + 1) / \(pages)", x: 486, y: 42, points: 11, color: ink)
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }
}

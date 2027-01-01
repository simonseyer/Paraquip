import Foundation
import PDFKit
import Testing
@testable import Paraquip

struct EquipmentLogPDFTests {
    @Test func includesEquipmentAndPurchaseWithoutChecks() throws {
        let purchase = Date(timeIntervalSince1970: 1_572_696_000)
        let log = EquipmentLogPDF(name: "Alpina 4", size: "MS", checks: [], purchase: purchase)
        let pdf = try #require(PDFDocument(data: log.pdfData()))
        #expect(pdf.pageCount == 1)
        let text = try #require(pdf.string)
        #expect(text.contains("Alpina 4"))
        #expect(text.contains("MS"))
        #expect(text.contains(String(localized: "Purchase")))
        #expect(text.contains(purchase.formatted(date: .long, time: .omitted)))
    }

    @Test func paginatesWithoutDroppingOrRepeatingChecks() throws {
        let dates = (0..<64).map { Date(timeIntervalSince1970: 1_700_000_000 + Double($0) * 86400) }
        let log = EquipmentLogPDF(name: "Éclair", size: "", checks: dates, purchase: nil)
        let pdf = try #require(PDFDocument(data: log.pdfData()))
        #expect(pdf.pageCount > 1)
        for page in 0..<pdf.pageCount {
            #expect(pdf.page(at: page)?.string?.contains("Éclair") == true)
        }
        let text = try #require(pdf.string)
        #expect(!text.contains(String(localized: "Purchase")))
        var remaining = text[...]
        for date in dates.reversed() {
            let label = date.formatted(date: .long, time: .omitted)
            #expect(text.components(separatedBy: label).count == 2)
            let match = try #require(remaining.range(of: label))
            remaining = remaining[match.upperBound...]
        }
    }
}

import SwiftUI
import CoreData

struct EquipmentLogShareLink: View {
    @ObservedObject var equipment: Equipment
    let checkLog: FetchedResults<LogEntry>

    var body: some View {
        let name = [equipment.brandName, equipment.equipmentName].filter { !$0.isEmpty }.joined(separator: " ")
        let log = EquipmentLogPDF(name: name.isEmpty ? String(localized: "Equipment") : name,
                                  size: equipment.equipmentSize,
                                  checks: checkLog.compactMap(\.date),
                                  purchase: equipment.purchaseLog?.date)
        ShareLink(item: log, preview: SharePreview(log.name, image: Image(systemName: "doc.richtext"))) {
            Label("Export log as PDF", systemImage: "square.and.arrow.up")
        }
        .disabled(log.checks.isEmpty && log.purchase == nil)
    }
}

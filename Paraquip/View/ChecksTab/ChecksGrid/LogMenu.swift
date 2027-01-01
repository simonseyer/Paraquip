//
//  LogMenu.swift
//  Paraquip
//
//  Created by Simon Seyer on 21.09.23.
//

import SwiftUI
import CoreData

struct LogMenu: View {

    enum Action {
        case create
        case edit(LogEntry)
    }

    @ObservedObject var equipment: Equipment
    let action: (Action) -> Void

    @FetchRequest
    private var checkLog: FetchedResults<LogEntry>

    init(equipment: Equipment, action: @escaping (Action) -> Void) {
        self.equipment = equipment
        self.action = action
        _checkLog = FetchRequest<LogEntry>(sortDescriptors: [SortDescriptor(\.date, order: .reverse)],
                                           predicate: NSPredicate(format: "%K == %@", #keyPath(LogEntry.equipment), equipment))
    }

    private var divider: some View {
        #if os(iOS)
        Divider()
        #else
        EmptyView()
        #endif
    }

    var body: some View {
        VStack(spacing: 0) {
            NextCheckButton(urgency: equipment.checkUrgency) {
                action(.create)
            }

            divider
            EquipmentLogShareLink(equipment: equipment, checkLog: checkLog)
                .padding()

            ForEach(checkLog) { logEntry in
                divider
                LogEntryButton(logEntry: logEntry) {
                    action(.edit(logEntry))
                }
            }

            if let logEntry = equipment.purchaseLog {
                divider
                LogEntryButton(logEntry: logEntry) {
                    action(.edit(logEntry))
                }
            }
        }
    }
}

#Preview {
    LogMenu(equipment: CoreData.fakeProfile.paraglider!) { _ in }
        .environment(\.locale, .init(identifier: "de"))
        .environment(\.managedObjectContext, .preview)
}

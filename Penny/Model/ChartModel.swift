//
//  ChartModel.swift
//  Penny
//
//  Created by Ayush Singh on 04/04/26.
//

import Foundation

struct ChartModel: Identifiable{
    var id : UUID = UUID()
    var label: TransactionType
    var value: Double
    var date: Date
}


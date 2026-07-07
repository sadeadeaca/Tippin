//
//  TippinTests.swift
//  TippinTests
//
//  Created by Sade Adeaca on 6/24/26.
//

import Foundation
import Testing
@testable import Tippin

struct TippinTests {
    @Test func monthGridIncludesLeadingBlankDays() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1

        let june2026 = try #require(calendar.date(from: DateComponents(year: 2026, month: 6, day: 1)))
        let month = TipMonth(containing: june2026, calendar: calendar)

        #expect(month.days.count == 31)
        #expect(month.days.first?.date == nil)
        #expect(month.days.compactMap(\.date).count == 30)
    }
}

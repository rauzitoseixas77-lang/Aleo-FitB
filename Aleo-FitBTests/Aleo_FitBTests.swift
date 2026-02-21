//
//  Aleo_FitBTests.swift
//  Aleo-FitBTests
//
//  Created by LEONARDO TEIXEIRA on 2/11/26.
//

import Testing
@testable import Aleo_FitB

@Suite("App Module Tests")
struct Aleo_FitBTests {

    @Test("App module imports successfully")
    func moduleImportTest() async throws {
        // Verify that the app module can be imported and basic types are accessible
        let _ = MuscleGroup.chest
        let _ = TrainingGoal.hypertrophy
        let _ = WorkoutStatus.active

        #expect(true, "Module imported successfully")
    }
}

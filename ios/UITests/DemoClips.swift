//
//  DemoClips.swift
//  OrbitUITests
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import XCTest

final class DemoClips: XCTestCase {

    // MARK: - Properties

    private var app: XCUIApplication!

    private let environment = ProcessInfo.processInfo.environment
    private let username = "selena"

    // MARK: - Setup

    override func setUp() {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchEnvironment["ORBIT_BASE_URL"] = environment["ORBIT_BASE_URL"] ?? "http://localhost:8000"
        app.launch()
        logInIfNeeded()
        _ = app.buttons["system"].waitForExistence(timeout: 10)
        pause(2)
        signal("ready")
        waitFor("go")
        pause()
    }

    override func tearDown() {
        if testRun?.hasSucceeded == false {
            dump("failure")
        }
        pause()
        signal("done")
    }

    // MARK: - Clips

    func test00Login() {
        dump("orbit")
    }

    func test01Orbit() {
        pause(5)
    }

    func test02Pulse() {
        friend("connie liu").press(forDuration: 1.2)
        pause(3)
    }

    func test03Friend() {
        openConnie()
        app.buttons["flip between connie's planet and photo"].tap()
        pause(2)
        app.buttons["flip between connie's planet and photo"].tap()
        pause()
        app.swipeUp(velocity: .slow)
        pause(2)
        app.swipeUp(velocity: .slow)
        pause(2)
        app.swipeDown(velocity: .slow)
        pause()
    }

    func test04Capsule() {
        openConnie()
        app.swipeUp()
        pause()
        app.buttons["tried it"].firstMatch.tap()
        pause()
        type("the chorus has not left my head", into: textInput())
        pause()
        app.buttons["open capsule"].tap()
        pause(3)
        app.buttons["done"].tap()
        pause()
    }

    func test05Send() {
        openEthan()
        tap(app.buttons["send"].firstMatch, until: app.textFields.firstMatch)
        pause()
        type("from the start", into: app.textFields.firstMatch)
        pause(2)
        button(containing: "From The Start").tap()
        pause()
        type("listen to this then call me", into: textInput())
        pause()
        button(startingWith: "send to").tap()
        pause(3)
    }

    func test06Log() {
        openEthan()
        tap(app.buttons["log"].firstMatch, until: app.buttons["save manual log"])
        pause()
        button(named: "call").tap()
        pause()
        app.buttons["save manual log"].tap()
        pause(2)
        app.buttons["Back"].firstMatch.tap()
        pause(3)
    }

    func test07Plans() {
        app.buttons["plans"].tap()
        pause(3)
        app.swipeUp(velocity: .slow)
        pause(2)
    }

    func test08Groups() {
        app.buttons["groups"].tap()
        pause(3)
        app.swipeUp(velocity: .slow)
        pause(2)
    }

    func test09Mood() {
        app.buttons["profile"].tap()
        pause()
        app.buttons["change"].tap()
        pause()
        button(containing: "hyped").tap()
        pause()
        app.buttons["set mood"].tap()
        pause(2)
    }

    // MARK: - Steps

    private func logInIfNeeded() {
        let field = app.textFields["username"]
        guard field.waitForExistence(timeout: 5) else { return }
        type(username, into: field)
        type(environment["ORBIT_PASSWORD"] ?? "", into: app.secureTextFields["password"])
        app.buttons["log in"].firstMatch.tap()
        pause(3)
    }

    private func openConnie() {
        friend("connie liu").tap()
        pause(2)
    }

    private func openEthan() {
        button(containing: "ethan g.r. lee").tap()
        pause(2)
    }

    // MARK: - Helpers

    private func friend(_ name: String) -> XCUIElement {
        app.otherElements[name].firstMatch
    }

    private func button(named text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label ==[c] %@", text)).firstMatch
    }

    private func button(containing text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", text)).firstMatch
    }

    private func button(startingWith text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", text)).firstMatch
    }

    private func tap(_ element: XCUIElement, until next: XCUIElement) {
        for _ in 0..<3 where !next.exists {
            element.tap()
            _ = next.waitForExistence(timeout: 2)
        }
    }

    private func textInput() -> XCUIElement {
        let view = app.textViews.firstMatch
        return view.waitForExistence(timeout: 2) ? view : app.textFields.firstMatch
    }

    private func type(_ text: String, into element: XCUIElement) {
        _ = element.waitForExistence(timeout: 5)
        element.tap()
        element.typeText(text)
    }

    private func pause(_ seconds: Double = 1) {
        Thread.sleep(forTimeInterval: seconds)
    }

    // MARK: - Recording

    private func signal(_ name: String) {
        guard let folder = environment["ORBIT_SIGNAL_DIR"] else { return }
        FileManager.default.createFile(atPath: "\(folder)/\(name)", contents: nil)
    }

    private func waitFor(_ name: String) {
        guard let folder = environment["ORBIT_SIGNAL_DIR"] else { return }
        let deadline = Date().addingTimeInterval(30)
        while !FileManager.default.fileExists(atPath: "\(folder)/\(name)"), Date() < deadline {
            pause(0.2)
        }
    }

    private func dump(_ name: String) {
        guard let folder = environment["ORBIT_SIGNAL_DIR"] else { return }
        try? app.debugDescription.write(toFile: "\(folder)/\(name).txt", atomically: true, encoding: .utf8)
    }

}

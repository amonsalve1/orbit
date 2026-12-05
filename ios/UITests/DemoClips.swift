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
    }

    override func tearDown() {
        if testRun?.hasSucceeded == false {
            dump("failure")
        }
        pause()
        signal("done")
        waitFor("stopped")
    }

    // MARK: - Clips

    func test00Login() {
        begin()
    }

    func test01Orbit() {
        begin()
        pause(10)
    }

    func test02Pulse() {
        begin()
        planet("ethan g.r. lee").press(forDuration: 1.2)
        pause(3)
    }

    func test03Friend() {
        begin()
        planet("connie liu").tap()
        pause(3.5)
        app.buttons["flip between connie's planet and photo"].tap()
        pause(1.5)
        scroll(by: 143, steps: 2)
        scroll(by: -125, steps: 1)
        scroll(by: -105, steps: 1)
    }

    func test04Capsule() {
        open("connie liu")
        app.swipeUp()
        pause()
        begin()
        app.buttons["tried it"].firstMatch.tap()
        pause()
        type("the chorus has not left my head", into: textInput())
        pause()
        app.buttons["open capsule"].tap()
        pause(4)
        app.buttons["done"].tap()
        pause()
    }

    func test05Send() {
        open("connie liu")
        begin()
        app.buttons["Back"].firstMatch.tap()
        pause(3)
        planet("ethan g.r. lee").tap()
        pause(3)
        tap(app.buttons["send"].firstMatch, until: app.textFields.firstMatch)
        pause()
        type("from the start", into: app.textFields.firstMatch)
        pause(2)
        topResult().tap()
        pause()
        type("listen to this then call me", into: textInput())
        pause()
        button(startingWith: "send to").tap()
        pause(3)
    }

    func test06Log() {
        open("ethan g.r. lee")
        begin()
        tap(app.buttons["log"].firstMatch, until: app.buttons["save manual log"])
        pause()
        button(named: "call").tap()
        pause()
        app.buttons["save manual log"].tap()
        pause(2)
        app.buttons["Back"].firstMatch.tap()
        pause(5)
    }

    func test07Plans() {
        begin()
        app.buttons["plans"].tap()
        pause(3)
        scrollDown()
        scrollDown()
        tap(planButton(for: "wyatt cox"), until: app.buttons["save plan"])
        pause()
        type("watch the packers game", into: textInput())
        pause()
        app.buttons.matching(NSPredicate(format: "label MATCHES %@", "[a-z]{3} [0-9]{1,2}")).element(boundBy: 1).tap()
        pause()
        app.buttons["save plan"].tap()
        pause(3)
    }

    func test08Groups() {
        begin()
        app.buttons["groups"].tap()
        pause(2.5)
        app.buttons["send"].firstMatch.tap()
        pause()
        app.buttons["+ tap to add photo"].tap()
        pause(2)
        pickFirstPhoto()
        pause(1.5)
        if environment["ORBIT_MEMO"] == "1" {
            button(containing: "tap to record").tap()
            pause(3)
            button(containing: "tap to stop").tap()
            pause()
        }
        button(startingWith: "send to").tap()
        pause(2.5)
        app.buttons["archive"].tap()
        pause(1.5)
        app.buttons["archive-voice"].firstMatch.tap()
        pause(3)
    }

    func test09Mood() {
        begin()
        app.buttons["profile"].tap()
        pause()
        app.buttons["change"].tap()
        pause()
        button(containing: "hyped").tap()
        pause()
        app.buttons["set mood"].tap()
        pause(2)
        app.buttons["system"].tap()
        pause(4)
    }

    func test10Shelves() {
        begin()
        app.buttons["profile"].tap()
        pause(1.5)
        scroll(by: 179, steps: 3)
        app.buttons["+ ADD"].tap()
        pause(2)
        app.swipeDown(velocity: .fast)
        pause(1.5)
        scroll(by: -259, steps: 2)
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

    private func open(_ name: String) {
        planet(name).tap()
        pause(3)
    }

    private func scroll(by distance: CGFloat, steps: Int) {
        for _ in 0..<steps {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.88, dy: distance > 0 ? 0.72 : 0.3))
            let end = start.withOffset(CGVector(dx: 0, dy: -distance))
            start.press(forDuration: 0.05, thenDragTo: end, withVelocity: 400, thenHoldForDuration: 0.3)
            pause(0.5)
        }
    }

    private func scrollDown() {
        app.swipeUp(velocity: .slow)
        pause(1.5)
    }

    private func pickFirstPhoto() {
        let photo = app.images.matching(identifier: "PXGGridLayout-Info").firstMatch
        _ = photo.waitForExistence(timeout: 5)
        photo.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
    }

    // MARK: - Helpers

    private func planet(_ name: String) -> XCUIElement {
        app.otherElements[name].firstMatch
    }

    private func topResult() -> XCUIElement {
        let top = app.staticTexts["TOP RESULT"]
        let matches = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "from the start"))
        _ = matches.firstMatch.waitForExistence(timeout: 5)
        return matches.allElementsBoundByIndex.first { $0.frame.contains(CGPoint(x: $0.frame.midX, y: top.frame.midY)) } ?? matches.firstMatch
    }

    private func planButton(for name: String) -> XCUIElement {
        let row = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", name, "days")).firstMatch
        let plans = app.buttons.matching(NSPredicate(format: "label == %@", "plan")).allElementsBoundByIndex
        return plans.min { abs($0.frame.midY - row.frame.midY) < abs($1.frame.midY - row.frame.midY) } ?? app.buttons["plan"]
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

    private func begin() {
        signal("ready")
        waitFor("go")
        pause()
    }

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

//
//  Constants.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

enum Constants {

    // MARK: - Colors

    enum Colors {

        static let accent = Color(hex: 0x9FE8C9)
        static let background = Color(hex: 0x15131B)
        static let capsule = Color(hex: 0x1C1A23)
        static let card = Color(hex: 0x28252F)
        static let cardStroke = Color(hex: 0xEBE6F1, opacity: 0.49)
        static let error = Color(hex: 0xFF7A7A)
        static let fading = Color(hex: 0xF2B48C)
        static let field = Color(hex: 0x1C1922)
        static let fieldStroke = Color(hex: 0xADADAD)
        static let fieldShadow = Color(hex: 0x08070D, opacity: 0.55)
        static let highlight = Color(hex: 0xE5E5E5)
        static let navBar = Color(hex: 0x25222C)
        static let planetDark = Color(hex: 0x15131B)
        static let planetLight = Color(hex: 0x4A4553)
        static let sphereTop = Color(hex: 0x29233B)
        static let sphereMiddle = Color(hex: 0x191623)
        static let blob = Color(hex: 0x0E0E0E)
        static let youGlow = Color(hex: 0x827EF2, opacity: 0.44)
        static let youHighlight = Color(hex: 0xA3A9F2)
        static let nebulaViolet = Color(hex: 0x827FF7, opacity: 0.18)
        static let nebulaTeal = Color(hex: 0x5E9C86, opacity: 0.16)
        static let nebulaMint = Color(hex: 0x9FE8C9, opacity: 0.1)
        static let sheet = Color(hex: 0x2E2A35)
        static let sheetFieldStroke = Color(hex: 0xEBE6F1, opacity: 0.34)
        static let secondaryBackground = Color(hex: 0x28252F)
        static let textMuted = Color(hex: 0x656565)
        static let textOnHighlight = Color(hex: 0x0E0E0E)
        static let textPrimary = Color(hex: 0xE5E5E5)
        static let textSecondary = Color(hex: 0xADADAD)

        static let moodUnknown = Color(hex: 0x656565)
        static let planetInk = Color(hex: 0xF4F2F7)
        static let skinShadow = Color(hex: 0x17161F)
        static let skinDeep = Color(hex: 0x0C0C12)
        static let placeholder = Color(hex: 0xE5E5E5, opacity: 0.08)
        static let layerBook = Color(hex: 0xA3A9F2)
        static let layerGame = Color(hex: 0xDDB476)
        static let layerMusic = Color(hex: 0xD9A3B3)
        static let layerShow = Color(hex: 0x86BFC2)
        static let haloGame = Color(hex: 0xE9A07C)
        static let haloMusic = Color(hex: 0xD795BC)
        static let ringLine = Color(hex: 0xE5E5E5, opacity: 0.3)
        static let pulse = Color(hex: 0xFFFFFF)
        static let radar = Color(hex: 0x101519)

    }

    // MARK: - Fonts

    enum Fonts {

        static let display = Font.system(size: 23, design: .monospaced)
        static let title = Font.system(size: 18, design: .monospaced)
        static let headline = Font.system(size: 14, design: .monospaced)
        static let body = Font.system(size: 12, design: .monospaced)
        static let caption = Font.system(size: 10, design: .monospaced)
        static let capsuleCaption = Font.system(size: 9, design: .monospaced)
        static let prompt = Font.system(size: 20, design: .monospaced)
        static let tabLabel = Font.system(size: 8, design: .monospaced)
        static let stateIcon = Font.system(size: 40)
        static let countdown = Font.system(size: 30, design: .monospaced)
        static let incoming = Font.system(size: 11.4, design: .monospaced)
        static let transmission = Font.system(size: 13, design: .monospaced)
        static let navTitle = UIFont.monospacedSystemFont(ofSize: 18, weight: .regular)

        static func planetInitials(_ size: CGFloat) -> Font {
            .system(size: size, weight: .medium, design: .monospaced)
        }

    }

    // MARK: - Gradients

    enum Gradients {

        static let cool = [
            Color(hex: 0xF1F1FF), Color(hex: 0xC5CDFF), Color(hex: 0x8F91F0), Color(hex: 0x615BC6), Color(hex: 0x403B86)
        ]
        static let warm = [
            Color(hex: 0xFFF0DD), Color(hex: 0xFFD1A7), Color(hex: 0xD5959C), Color(hex: 0x9A78BD), Color(hex: 0x6658A1)
        ]

    }

    // MARK: - Padding

    enum Padding {

        static let archiveIcons: CGFloat = 9.4
        static let capsuleHorizontal: CGFloat = 40
        static let card: CGFloat = 12
        static let cardSpacing: CGFloat = 6
        static let pillHorizontal: CGFloat = 10
        static let pillVertical: CGFloat = 6
        static let ringLabelHorizontal: CGFloat = 8
        static let liveDotGap: CGFloat = 2
        static let planetLabel: CGFloat = 4
        static let screenHorizontal: CGFloat = 16
        static let screenTop: CGFloat = 48
        static let section: CGFloat = 24
        static let sheetSection: CGFloat = 24
        static let stackSpacing: CGFloat = 12
        static let tabBarHorizontal: CGFloat = 6

    }

    // MARK: - Sizes

    enum Sizes {

        static let archiveIcon: CGFloat = 31.3
        static let answerPhoto: CGFloat = 96
        static let answerRecorder: CGFloat = 46
        static let badge: CGFloat = 18
        static let bannerIcon: CGFloat = 40
        static let chartHeader: CGFloat = 32
        static let capsuleAvatar: CGFloat = 20
        static let capsuleTile: CGFloat = 101
        static let capsuleTileButton: CGFloat = 153
        static let chipIconHeight: CGFloat = 12
        static let chipIconWidth: CGFloat = 22.5
        static let circleButton: CGFloat = 26
        static let countdownArc: CGFloat = 741
        static let countdownPlanet: CGFloat = 20
        static let countdownRing: CGFloat = 28
        static let editButtonCenter: CGFloat = 52
        static let grabberHeight: CGFloat = 4
        static let grabberWidth: CGFloat = 40
        static let friendGlowInner: CGFloat = 178
        static let friendGlowOuter: CGFloat = 241
        static let friendPhoto: CGFloat = 135.5
        static let friendPlanet: CGFloat = 40
        static let friendRing: CGFloat = 128
        static let hereNow: CGFloat = 58
        static let incoming: CGFloat = 65
        static let incomingDish: CGFloat = 26
        static let incomingInner: CGFloat = 41.7
        static let layerArc: CGFloat = 1291
        static let liveDot: CGFloat = 8
        static let lockedBlur: CGFloat = 7.95
        static let requestPlanet: CGFloat = 36
        static let kindIcon: CGFloat = 28
        static let messageAvatar: CGFloat = 32
        static let moodDot: CGFloat = 10
        static let moonCenter: CGFloat = 54
        static let moonGlint: CGFloat = 3
        static let moonHighlight: CGFloat = 61
        static let moonLabel: CGFloat = 84
        static let moonRimScale: CGFloat = 128 / 116
        static let moonSide: CGFloat = 47.5
        static let newDot: CGFloat = 10
        static let pagePlanet: CGFloat = 88
        static let planet: CGFloat = 44
        static let orbitPlanet: CGFloat = 46
        static let onlineDot: CGFloat = 12
        static let liveDotOuter: CGFloat = 7
        static let glowSpreadInner: CGFloat = 3
        static let glowSpreadMiddle: CGFloat = 3.8
        static let glowSpreadOuter: CGFloat = 3.8
        static let mapWidth: CGFloat = 393
        static let orbitRings: CGFloat = 336
        static let ringInner: CGFloat = 69.5
        static let ringMiddle: CGFloat = 111
        static let ringOuter: CGFloat = 168
        static let ringDot: CGFloat = 6
        static let loaderCore: CGFloat = 14
        static let pulseRingInner: CGFloat = 63.9 / 41
        static let pulseRingOuter: CGFloat = 81.7 / 41
        static let pulseWave: CGFloat = 48
        static let pulseDot: CGFloat = 10
        static let pulseDotGlow: CGFloat = 7
        static let pulsePillOffset: CGFloat = 30
        static let youSphere: CGFloat = 73
        static let youRing: CGFloat = 63
        static let youGlow: CGFloat = 190
        static let hintClearance: CGFloat = 72
        static let youTitleScale: CGFloat = 0.2
        static let moodCardPlanet: CGFloat = 44
        static let moodPickerPlanet: CGFloat = 36
        static let moodPickerHero: CGFloat = 64
        static let searchShelfCover: CGFloat = 72
        static let searchRowCover: CGFloat = 44
        static let searchTopCover: CGFloat = 72
        static let searchConfirmCover: CGFloat = 170
        static let shimmerTitle: CGFloat = 150
        static let shimmerDetail: CGFloat = 96
        static let coverGlow: CGFloat = 40
        static let carouselMoon: CGFloat = 46
        static let carouselItem: CGFloat = 110
        static let carouselFalloff: CGFloat = 125
        static let carouselHeight: CGFloat = 168
        static let youHalo: CGFloat = 85
        static let nebulaViolet: CGFloat = 111
        static let nebula: CGFloat = 459.4
        static let playButton: CGFloat = 36
        static let promptButton: CGFloat = 303
        static let promptGap: CGFloat = 72
        static let readoutArrow: CGFloat = 9
        static let sheetHeight: CGFloat = 408
        static let shelfArc: CGFloat = 636
        static let shelfCard: CGFloat = 140
        static let stageMoon: CGFloat = 21
        static let tabBar: CGFloat = 64
        static let tabGroupsIcon: CGFloat = 14
        static let tileDuration: CGFloat = 31
        static let tileHeight: CGFloat = 139
        static let tabIcon: CGFloat = 18
        static let tabSystemDot: CGFloat = 8
        static let tabHighlight: CGFloat = 52
        static let transmissionClose: CGFloat = 21.39
        static let transmissionHalo: CGFloat = 350
        static let transmissionMoonLarge: CGFloat = 5
        static let transmissionMoonSmall: CGFloat = 3
        static let transmissionMoonWarm: CGFloat = 4
        static let transmissionOrbitInner: CGFloat = 231
        static let transmissionOrbitOuter: CGFloat = 263
        static let transmissionPlanet: CGFloat = 179
        static let transmissionRing: CGFloat = 202.71
        static let transmissionSend: CGFloat = 40
        static let waveform: CGFloat = 26
        static let you: CGFloat = 64

    }

    // MARK: - Radius

    enum Radius {

        static let card: CGFloat = 14
        static let banner: CGFloat = 20
        static let field: CGFloat = 16
        static let pill: CGFloat = 200
        static let sheet: CGFloat = 26
        static let sheetField: CGFloat = 18
        static let tile: CGFloat = 13
        static let tileDuration: CGFloat = 7

    }

    // MARK: - Stroke

    enum Stroke {

        static let card: CGFloat = 1
        static let hairline: CGFloat = 0.5
        static let you: CGFloat = 3
        static let pulse: CGFloat = 2

    }

    // MARK: - Motion

    enum Motion {

        static let press = Animation.spring(duration: 0.22, bounce: 0.35)
        static let select = Animation.snappy(duration: 0.3)
        static let tab = Animation.spring(duration: 0.38, bounce: 0.22)
        static let entrance = Animation.smooth(duration: 0.5)
        static let reducedDuration: Double = 0.2
        static let reduced = Animation.easeInOut(duration: reducedDuration)
        static let draw = Animation.easeOut(duration: 0.6)
        static let moonSpring = Animation.spring(duration: 0.6, bounce: 0.25)
        static let revealLead: Double = 0.1
        static let revealScale: CGFloat = 0.85
        static let moonStartScale: CGFloat = 0.4
        static let moonSweep: Double = -40
        static let readoutRise: CGFloat = 6
        static let ambientInterval: Double = 1.0 / 30
        static let satelliteInner: Double = 48
        static let satelliteMiddle: Double = 72
        static let satelliteOuter: Double = 110
        static let breathe = Animation.easeInOut(duration: 6)
        static let nebulaBreath: CGFloat = 1.08
        static let sweep = Animation.linear(duration: 3.4).repeatForever(autoreverses: false)
        static let sweepFade: Double = 0.68
        static let wobble = Animation.easeInOut(duration: 1.25)
        static let dishWobble: Double = 8
        static let entranceRise: CGFloat = 12
        static let haloBreath = Animation.easeInOut(duration: 4)
        static let haloLow: CGFloat = 0.95
        static let haloHigh: CGFloat = 1.04
        static let ringSpin = Animation.linear(duration: 60).repeatForever(autoreverses: false)
        static let moonOrbit = Animation.linear(duration: 40).repeatForever(autoreverses: false)
        static let launchLift: CGFloat = 30
        static let launchScale: CGFloat = 0.4
        static let groupPill = "groupPill"
        static let tabUnderline = "tabUnderline"
        static let levels = Animation.linear(duration: 0.1)
        static let recordBlink = Animation.easeInOut(duration: 0.6)
        static let recordDim: Double = 0.25
        static let shake: CGFloat = 6
        static let searchTab = "searchTab"
        static let shimmer = Animation.easeInOut(duration: 0.8)
        static let shimmerLow: Double = 0.45
        static let carouselMinScale: CGFloat = 0.72
        static let carouselScaleRange: CGFloat = 0.64
        static let carouselMaxScale: CGFloat = 1.36
        static let carouselMinOpacity: Double = 0.42
        static let carouselLabelDrop: CGFloat = 5
        static let pressScale: CGFloat = 0.96
        static let pressBrightness: Double = 0.06
        static let iconPop: CGFloat = 1.18
        static let stagger: Double = 0.06
        static let cameraSpace = "orbitCamera"
        static let zoomDuration: Double = 0.78
        static let zoom = Animation.timingCurve(0.62, 0, 0.18, 1, duration: zoomDuration)
        static let zoomScale = Sizes.friendPhoto / Sizes.orbitPlanet
        static let morph = Animation.easeInOut(duration: zoomDuration)
        static let dimLift = Animation.easeOut(duration: 0.52)
        static let chromeFadeDuration: Double = 0.17
        static let chromeFade = Animation.linear(duration: chromeFadeDuration)
        static let pageReveal = Animation.easeOut(duration: 0.44).delay(0.34)
        static let reveal = Animation.easeOut(duration: 0.3)
        static let heroEntrance = Animation.spring(duration: 0.6, bounce: 0.08)
        static let flip = Animation.timingCurve(0.3, 1.35, 0.45, 1, duration: 0.9)
        static let flipDelay = Duration.milliseconds(260)
        static let unflipWait = Duration.milliseconds(560)
        static let tabBarSlide = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.4)
        static let tabBarDrop: CGFloat = 120
        static let edgeWidth: CGFloat = 24
        static let edgeDistance: CGFloat = 80
        static let pop = Animation.timingCurve(0.34, 1.56, 0.64, 1, duration: 0.6)
        static let popLead: Double = 0.15
        static let popStagger: Double = 0.07
        static let popStart: CGFloat = 0.01
        static let jellyMiddle: CGFloat = 0.04
        static let jellyOuter: CGFloat = 0.08
        static let jellyMiddlePeriod: Double = 3.4
        static let jellyOuterPeriod: Double = 2.2
        static let jellyPhase: Double = 0.37
        static let ringDrift: Double = 90
        static let ringDriftReverse: Double = -120
        static let pulseWaveDuration: Double = 1
        static let pulseWaveStagger: Double = 0.16
        static let pulseWaveStart: CGFloat = 0.4
        static let pulseWaveEnd: CGFloat = 3.2
        static let pulseWaveOpacity: Double = 0.9
        static let pulseFlight: Double = 0.52
        static let pulseFlightCurve = UnitCurve.bezier(
            startControlPoint: UnitPoint(x: 0.5, y: 0),
            endControlPoint: UnitPoint(x: 0.2, y: 1)
        )
        static let squashLow: CGFloat = 0.8
        static let squashHigh: CGFloat = 1.3
        static let squashIn: Double = 0.11
        static let squashOut: Double = 0.14
        static let squashSettle: Double = 0.27

    }

    // MARK: - Opacity

    enum Opacity {

        static let outerRing: Double = 0.4
        static let outerPlanet: Double = 0.62
        static let dimSaturation: Double = 0.35
        static let coverGlow: Double = 0.55
        static let planetGlow: Double = 0.44
        static let radarSweep: Double = 0.6
        static let radarRing: Double = 0.3

    }

}

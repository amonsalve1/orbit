//
//  LaunchChart.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct LaunchChart: View {

    // MARK: - Properties

    let rows: [Row]
    let home: ClosedRange<Double>
    let startText: String
    let endText: String

    // MARK: - Constants

    private let nameWidth: CGFloat = 64
    private let rowSpacing: CGFloat = 30
    private let barHeight: CGFloat = 4

    // MARK: - UI

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            names

            GeometryReader { proxy in
                chart(width: proxy.size.width)
            }
        }
        .frame(height: CGFloat(rows.count) * rowSpacing + Constants.Sizes.chartHeader)
        .padding(Constants.Padding.section)
        .glassCard()
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows) { row in
                Text(row.name)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .lineLimit(1)
                    .frame(height: rowSpacing, alignment: .center)
            }
        }
        .frame(width: nameWidth, alignment: .leading)
        .padding(.top, Constants.Sizes.chartHeader)
    }

    // MARK: - Supporting

    private func chart(width: CGFloat) -> some View {
        let homeStart = width * home.lowerBound
        let homeEnd = width * home.upperBound

        return ZStack(alignment: .topLeading) {
            HStack {
                Text(startText)
                Spacer()
                Text(endText)
            }
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .frame(width: homeEnd - homeStart)
            .offset(x: homeStart)

            Capsule()
                .fill(LinearGradient(colors: Constants.Gradients.warm, startPoint: .leading, endPoint: .trailing))
                .frame(width: homeEnd - homeStart, height: barHeight)
                .offset(x: homeStart, y: Constants.Sizes.chartHeader - Constants.Padding.cardSpacing)

            ForEach([homeStart, homeEnd], id: \.self) { x in
                Rectangle()
                    .fill(Constants.Colors.textMuted)
                    .frame(width: Constants.Stroke.hairline, height: CGFloat(rows.count) * rowSpacing)
                    .offset(x: x, y: Constants.Sizes.chartHeader)
            }

            ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                Capsule()
                    .fill(LinearGradient(colors: Constants.Gradients.cool, startPoint: .leading, endPoint: .trailing))
                    .frame(width: barWidth(row, in: width), height: barHeight)
                    .offset(
                        x: width * row.span.lowerBound,
                        y: Constants.Sizes.chartHeader + rowSpacing * (CGFloat(index) + 0.5) - barHeight / 2
                    )
            }
        }
    }

    private func barWidth(_ row: Row, in width: CGFloat) -> CGFloat {
        max(width * (row.span.upperBound - row.span.lowerBound), barHeight)
    }

}

extension LaunchChart {

    struct Row: Identifiable {

        let id: Int
        let name: String
        let span: ClosedRange<Double>

    }

}

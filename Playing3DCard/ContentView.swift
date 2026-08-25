//
//  ContentView.swift
//  Playing3DCard
//
//  Created by Olivia Lim on 8/25/26.
//

import RealityKit
import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var rotationY: Float = 0
    @State private var rotationX: Float = 0


    var body: some View {
        RealityView { content in
            let card = ModelEntity(
                mesh: .generateBox(size: [0.22, 0.32, 0.012]),
                materials: [
                    SimpleMaterial(color: .white, roughness: 0.35, isMetallic: true)
                ]
            )

            card.name = "card"
            content.add(card)
        } update: { content in
            guard let card = content.entities.first(where: { $0.name == "card" }) else {
                return
            }

            let y = simd_quatf(
                angle: rotationY,
                axis: [0, 1 ,0]
            )

            let x = simd_quatf(
                angle: rotationX,
                axis: [1, 0 ,0]
            )

            card.transform.rotation = x * y
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    // rotationY = horizontal drag / sensitivity
                    rotationY = Float(value.translation.width / 12)
                    rotationX = Float(value.translation.width / 12)
                }
        )
        .frame(width: 520, height: 820)
    }
}


struct Card3DView: View {
    var body: some View {
        RealityView { content in
            let card = ModelEntity(
                mesh: .generateBox(size: [0.22, 0.32, 0.012]),
                materials: [
                    SimpleMaterial(color: .white, roughness: 0.35, isMetallic: true)
                ]
            )

            card.name = "profile-card"
            content.add(card)
        }
        .frame(width: 320, height: 420)
    }
}


#Preview {
    ContentView()
}

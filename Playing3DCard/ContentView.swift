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

    @State private var dragRotation = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
    @State private var dragStart = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)

    let sizeMultiplier: CGFloat = 5

    var body: some View {
        RealityView { content in
            let card = ModelEntity(
                mesh: .generateBox(size: 0.22),
                materials: [
                    
                    SimpleMaterial(color: .white, roughness: 0.9, isMetallic: true)
                ]
            )

            card.name = "card"
            content.add(card)

            let textMesh = MeshResource.generateText(
                "Olivia",
                extrusionDepth: 0.002,
                font: .systemFont(ofSize: 0.03),
                containerFrame: .zero,
                alignment: .center,
                lineBreakMode: .byWordWrapping
            )

            let textEntity = ModelEntity(
                mesh: textMesh,
                materials: [SimpleMaterial(color: .black, isMetallic: true)]
            )

            textEntity.position = [0, 0, 0.01] // slightly in front of the card
            card.addChild(textEntity)
        } update: { content in
            guard let card = content.entities.first(where: { $0.name == "card" }) else {
                return
            }
            card.transform.rotation = dragRotation
        }
        .gesture(
            DragGesture()
                .onChanged { value in
                    
                    let horizontalDrag = Float(value.translation.width)
                    let verticalDrag = Float(value.translation.height)
                    let distance = sqrt(horizontalDrag * horizontalDrag + verticalDrag * verticalDrag)
                    
                    guard distance > 0.001 else {
                        dragRotation = dragStart
                        return
                    }
                    // x, y, z rotation
                    let axis = simd_normalize(SIMD3<Float>(verticalDrag, horizontalDrag, 0))
                    // rotation = drag / sensitivity
                    let angle = distance / 12
                    
                    dragRotation = simd_quatf(angle: angle, axis: axis) * dragStart
                    
                    
                    
        
                }
                .onEnded { _ in
                    dragStart = dragRotation
                }
        )
        .frame(width: 220 * sizeMultiplier, height: 338 * sizeMultiplier)
    }
}


#Preview {
    ContentView()
}

//
//  ContentView.swift
//  Playing3DCard
//
//  Created by Olivia Lim on 8/25/26.
//

import CoreMotion
import Observation
import RealityKit
import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var rotationY: Float = 0
    @State private var rotationX: Float = 0
    @State private var deviceMotionObserver = DeviceMotionObserver()

    let sizeMultiplier: CGFloat = 5

    var body: some View {
        VStack(alignment: .leading) {
            if deviceMotionObserver.isAvailable {
                VStack(alignment: .leading, spacing: 15) {
                    Text("X (Pitch): \(deviceMotionObserver.rotationX)")
                    Text("Y (Roll): \(deviceMotionObserver.rotationY)")
                    Text("Z (Yaw): \(deviceMotionObserver.rotationZ)")
                }
                .font(.system(.body, design: .monospaced))
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            } else {
                Text("Device Motion not available")
            }

            RealityView { content in
                let card = ModelEntity(
                    mesh: .generateBox(size: [0.22, 0.32, 0.012]),
                    materials: [
                        SimpleMaterial(color: .white, roughness: 0.35, isMetallic: true)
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

                let motionX = Float(deviceMotionObserver.rotationX)
                let motionY = Float(deviceMotionObserver.rotationY)

                let combinedX = motionX + rotationX
                let combinedY = motionY + rotationY

                let y = simd_quatf(
                    angle: Float(combinedY),
                    axis: [0, 1 ,0]
                )

                let x = simd_quatf(
                    angle: Float(combinedX),
                    axis: [1, 0 ,0]
                )

                card.transform.rotation = y * x

            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // rotationY = horizontal drag / sensitivity
                        rotationY = Float(value.translation.width / 100)
                        rotationX = Float(value.translation.height / 100)
                    }
                    .onEnded { _ in
                        rotationX = 0
                        rotationY = 0
                    }
            )
            .frame(width: 220 * sizeMultiplier, height: 338 * sizeMultiplier)
        }
        .task {
            deviceMotionObserver.startTracking()
        }
    }
}

@Observable
class DeviceMotionObserver {
    private let motionManager = CMMotionManager()

    var rotationX: Double = 0.0
    var rotationY: Double = 0.0
    var rotationZ: Double = 0.0
    var isAvailable: Bool = false
    var isTracking: Bool = false

    init() {
        // Device Motion are only available on physical devices, not the simulator
        self.isAvailable = motionManager.isDeviceMotionAvailable
    }

    func startTracking(updatesPerSecond: Double = 50.0) {
        guard isAvailable else { return }

        // Define how frequently you want updates (e.g., 50 Hz)
        motionManager.deviceMotionUpdateInterval = 1.0 / updatesPerSecond

        // Push raw rotation rate events to an asynchronous handler queue
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] data, error in
            guard let self, let data else { return }

            // X, Y, and Z represent angular velocity in radians per second
            self.rotationX = data.attitude.pitch
            self.rotationY = data.attitude.roll
            self.rotationZ = data.attitude.yaw
        }

        self.isTracking = true
    }

    func stopTracking() {
        motionManager.stopDeviceMotionUpdates()
        self.isTracking = false
    }
}

#Preview {
    ContentView()
}

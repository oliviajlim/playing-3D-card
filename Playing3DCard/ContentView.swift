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
    @State private var gyroObserver = GyroscopeObserver()

    let sizeMultiplier: CGFloat = 5

    var body: some View {
        VStack(alignment: .leading) {
            if gyroObserver.isAvailable {
                VStack(alignment: .leading, spacing: 15) {
                    Text("X (Pitch): \(gyroObserver.rotationX)")
                    Text("Y (Roll): \(gyroObserver.rotationX)")
                    Text("Z (Yaw): \(gyroObserver.rotationX)")
                }
                .font(.system(.body, design: .monospaced))
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(12)
            } else {
                Text("Gyro not available")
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

                //            let textMesh = MeshResource.generateText(
                //                "Olivia",
                //                extrusionDepth: 0.002,
                //                font: .systemFont(ofSize: 0.03),
                //                containerFrame: .zero,
                //                alignment: .center,
                //                lineBreakMode: .byWordWrapping
                //            )
                //
                //            let textEntity = ModelEntity(
                //                mesh: textMesh,
                //                materials: [SimpleMaterial(color: .black, isMetallic: true)]
                //            )
                //
                //            textEntity.position = [0, 0, 0.01] // slightly in front of the card
                //            card.addChild(textEntity)
            } update: { content in
                guard let card = content.entities.first(where: { $0.name == "card" }) else {
                    return
                }

                let y = simd_quatf(
                    angle: Float(gyroObserver.rotationY),
                    axis: [0, 1 ,0]
                )

//                let x = simd_quatf(
//                    angle: Float(gyroObserver.rotationX),
//                    axis: [1, 0 ,0]
//                )

                card.transform.rotation = y
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // rotationY = horizontal drag / sensitivity
                        rotationY = Float(value.translation.width / 12)
                        rotationX = Float(value.translation.height / 12)
                    }
            )
            .frame(width: 220 * sizeMultiplier, height: 338 * sizeMultiplier)
        }
        .task {
            gyroObserver.startTracking()
        }
    }
}

@Observable
class GyroscopeObserver {
    private let motionManager = CMMotionManager()

    // Published properties for SwiftUI to read
    var rotationX: Double = 0.0
    var rotationY: Double = 0.0
    var rotationZ: Double = 0.0
    var isAvailable: Bool = false
    var isTracking: Bool = false

    init() {
        // Gyroscopes are only available on physical devices, not the simulator
        self.isAvailable = motionManager.isGyroAvailable
    }

    func startTracking(updatesPerSecond: Double = 50.0) {
        guard motionManager.isGyroAvailable else { return }

        // Define how frequently you want updates (e.g., 30 Hz)
        motionManager.gyroUpdateInterval = 1.0 / updatesPerSecond

        // Push raw rotation rate events to an asynchronous handler queue
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] data, error in
            guard let self = self, let data = data else { return }

            // X, Y, and Z represent angular velocity in radians per second
            self.rotationX = data.attitude.pitch
            self.rotationY = data.attitude.roll
            self.rotationZ = data.attitude.yaw
        }

        self.isTracking = true
    }

    func stopTracking() {
        motionManager.stopGyroUpdates()
        self.isTracking = false
    }
}


#Preview {
    ContentView()
}

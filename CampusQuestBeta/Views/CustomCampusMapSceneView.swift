import SceneKit
import SwiftUI

/// SceneKit wrapper for the custom campus USD map.
/// This version keeps the map visible first: it strips imported cameras/lights, owns one
/// explicit camera, and maps the player onto the model's horizontal footprint.
struct CustomCampusMapSceneView: UIViewRepresentable {
    let modelResourceName: String
    let modelResourceExtension: String
    let playerPosition: CustomMapTestViewModel.NormalizedMapPosition

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.backgroundColor = UIColor(red: 0.86, green: 0.94, blue: 1.0, alpha: 1.0)
        sceneView.allowsCameraControl = false
        sceneView.autoenablesDefaultLighting = false
        sceneView.antialiasingMode = .multisampling4X
        sceneView.isUserInteractionEnabled = true

        let scene = SCNScene()
        sceneView.scene = scene
        context.coordinator.configureScene(
            scene,
            modelResourceName: modelResourceName,
            modelResourceExtension: modelResourceExtension
        )
        sceneView.pointOfView = context.coordinator.cameraNode
        context.coordinator.attachGestures(to: sceneView)
        context.coordinator.updatePlayerPosition(playerPosition)
        return sceneView
    }

    func updateUIView(_ sceneView: SCNView, context: Context) {
        if sceneView.pointOfView !== context.coordinator.cameraNode {
            sceneView.pointOfView = context.coordinator.cameraNode
        }
        context.coordinator.updatePlayerPosition(playerPosition)
    }

    final class Coordinator: NSObject {
        let cameraNode = SCNNode()

        private let mapRoot = SCNNode()
        private let playerNode = SCNNode()
        private var mapBounds = SceneBounds(minX: -5, maxX: 5, minY: -5, maxY: 5, minZ: -0.1, maxZ: 0.1)
        private var currentYaw: Float = 0
        private var panStartYaw: Float = 0
        private var zoomProgress: Float = 0.02
        private var pinchStartZoomProgress: Float = 0.02
        private weak var sceneView: SCNView?

        func configureScene(_ scene: SCNScene, modelResourceName: String, modelResourceExtension: String) {
            mapRoot.name = "Custom Campus Map"

            if let loadedScene = loadModelScene(named: modelResourceName, extension: modelResourceExtension) {
                for child in loadedScene.rootNode.childNodes {
                    let clonedChild = child.clone()
                    clonedChild.removeCameraAndLightNodes()
                    mapRoot.addChildNode(clonedChild)
                }
            } else {
                mapRoot.addChildNode(makeFallbackMapPlane())
            }

            scene.rootNode.addChildNode(mapRoot)
            mapBounds = SceneBounds(node: mapRoot).withMinimumFootprint()

            configurePlayerNode()
            scene.rootNode.addChildNode(playerNode)
            configureCamera(in: scene)
            configureLighting(in: scene)
            addSubtleBoundsFrame(to: scene.rootNode)
        }

        func updatePlayerPosition(_ normalizedPosition: CustomMapTestViewModel.NormalizedMapPosition) {
            let x = mapBounds.minX + Float(normalizedPosition.x) * mapBounds.width
            let y = mapBounds.maxY - Float(normalizedPosition.y) * mapBounds.height
            playerNode.position = SCNVector3(x, y, mapBounds.maxZ + 0.20)
            playerNode.opacity = normalizedPosition.isInsideBounds ? 1.0 : 0.45
            updateCameraFocus()
        }

        func attachGestures(to view: SCNView) {
            guard sceneView == nil else { return }
            sceneView = view

            let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
            pan.maximumNumberOfTouches = 1
            view.addGestureRecognizer(pan)

            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
            view.addGestureRecognizer(pinch)
        }

        @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = sceneView else { return }
            switch gesture.state {
            case .began:
                panStartYaw = currentYaw
            case .changed:
                let translation = gesture.translation(in: view)
                let sensitivity = Float.pi / Float(max(view.bounds.width, 1))
                currentYaw = panStartYaw - Float(translation.x) * sensitivity
                updateCameraFocus()
            default:
                break
            }
        }

        @objc private func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            switch gesture.state {
            case .began:
                pinchStartZoomProgress = zoomProgress
            case .changed:
                let zoomDelta = Float(log(Double(max(gesture.scale, 0.01)))) * 0.62
                zoomProgress = min(max(pinchStartZoomProgress - zoomDelta, 0), 1)
                updateCameraFocus()
            default:
                break
            }
        }

        private func loadModelScene(named name: String, extension fileExtension: String) -> SCNScene? {
            let bundle = Bundle.main
            let urls = [
                bundle.url(forResource: name, withExtension: fileExtension),
                bundle.url(forResource: name, withExtension: fileExtension, subdirectory: "Models"),
                bundle.url(forResource: name, withExtension: fileExtension, subdirectory: "Resources/Models")
            ]

            for url in urls.compactMap({ $0 }) {
                if let scene = try? SCNScene(url: url, options: nil) {
                    return scene
                }
            }
            return nil
        }

        private func configurePlayerNode() {
            let marker = SCNSphere(radius: 0.12)
            marker.firstMaterial?.diffuse.contents = UIColor.systemBlue
            marker.firstMaterial?.emission.contents = UIColor.systemCyan

            let ring = SCNTorus(ringRadius: 0.20, pipeRadius: 0.014)
            ring.firstMaterial?.diffuse.contents = UIColor.systemYellow
            ring.firstMaterial?.emission.contents = UIColor.systemYellow

            let markerNode = SCNNode(geometry: marker)
            let ringNode = SCNNode(geometry: ring)
            ringNode.position.z = -0.08

            playerNode.name = "Player Coordinate Marker"
            playerNode.addChildNode(markerNode)
            playerNode.addChildNode(ringNode)
        }

        private func configureCamera(in scene: SCNScene) {
            let camera = SCNCamera()
            camera.usesOrthographicProjection = true
            camera.zNear = 0.01
            camera.zFar = 1_000
            cameraNode.camera = camera
            scene.rootNode.addChildNode(cameraNode)
            updateCameraFocus()
        }

        private func updateCameraFocus() {
            let target = playerNode.position
            let largestDimension = max(mapBounds.width, mapBounds.height)
            let closeScale = max(0.16, largestDimension * 0.075)
            let farScale = max(0.82, largestDimension * 0.32)
            let closeHeight = max(0.42, largestDimension * 0.17)
            let farHeight = max(1.85, largestDimension * 0.68)
            let closeOrbitRadius = max(0.24, largestDimension * 0.10)
            let farOrbitRadius = max(0.05, largestDimension * 0.035)
            let scale = lerp(closeScale, farScale, zoomProgress)
            let height = lerp(closeHeight, farHeight, zoomProgress)
            let orbitRadius = lerp(closeOrbitRadius, farOrbitRadius, zoomProgress)

            cameraNode.camera?.orthographicScale = Double(scale)
            cameraNode.position = SCNVector3(
                target.x + sin(currentYaw) * orbitRadius,
                target.y - cos(currentYaw) * orbitRadius,
                target.z + height
            )
            cameraNode.look(
                at: target,
                up: SCNVector3(0, 0, 1),
                localFront: SCNVector3(0, 0, -1)
            )
        }

        private func lerp(_ start: Float, _ end: Float, _ progress: Float) -> Float {
            start + (end - start) * progress
        }

        private func configureLighting(in scene: SCNScene) {
            let ambient = SCNLight()
            ambient.type = .ambient
            ambient.intensity = 850
            let ambientNode = SCNNode()
            ambientNode.light = ambient
            scene.rootNode.addChildNode(ambientNode)

            let sun = SCNLight()
            sun.type = .directional
            sun.intensity = 900
            let sunNode = SCNNode()
            sunNode.light = sun
            sunNode.eulerAngles = SCNVector3(-Float.pi / 3, Float.pi / 4, 0)
            scene.rootNode.addChildNode(sunNode)
        }

        private func makeFallbackMapPlane() -> SCNNode {
            let plane = SCNPlane(width: 10, height: 10)
            plane.firstMaterial?.diffuse.contents = UIColor(red: 0.73, green: 0.88, blue: 0.73, alpha: 1.0)
            let node = SCNNode(geometry: plane)
            return node
        }

        private func addSubtleBoundsFrame(to rootNode: SCNNode) {
            let frame = SCNPlane(width: CGFloat(mapBounds.width), height: CGFloat(mapBounds.height))
            frame.firstMaterial?.diffuse.contents = UIColor.clear
            frame.firstMaterial?.isDoubleSided = true
            let frameNode = SCNNode(geometry: frame)
            frameNode.position = SCNVector3(mapBounds.centerX, mapBounds.centerY, mapBounds.maxZ + 0.01)
            rootNode.addChildNode(frameNode)
        }
    }
}

private extension SCNNode {
    func removeCameraAndLightNodes() {
        for child in childNodes {
            if child.camera != nil || child.light != nil {
                child.removeFromParentNode()
            } else {
                child.removeCameraAndLightNodes()
            }
        }
    }
}

private struct SceneBounds {
    let minX: Float
    let maxX: Float
    let minY: Float
    let maxY: Float
    let minZ: Float
    let maxZ: Float

    init(minX: Float, maxX: Float, minY: Float, maxY: Float, minZ: Float, maxZ: Float) {
        self.minX = minX
        self.maxX = maxX
        self.minY = minY
        self.maxY = maxY
        self.minZ = minZ
        self.maxZ = maxZ
    }

    init(node: SCNNode) {
        let bounds = node.boundingBox
        self.init(
            minX: bounds.min.x,
            maxX: bounds.max.x,
            minY: bounds.min.y,
            maxY: bounds.max.y,
            minZ: bounds.min.z,
            maxZ: bounds.max.z
        )
    }

    var width: Float { max(maxX - minX, 0.001) }
    var height: Float { max(maxY - minY, 0.001) }
    var centerX: Float { (minX + maxX) / 2 }
    var centerY: Float { (minY + maxY) / 2 }

    func withMinimumFootprint() -> SceneBounds {
        guard width < 0.01 || height < 0.01 else { return self }
        return SceneBounds(minX: -5, maxX: 5, minY: -5, maxY: 5, minZ: minZ, maxZ: max(maxZ, minZ + 0.001))
    }
}

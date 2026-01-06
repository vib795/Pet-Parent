// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PetParentApp",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PetParentApp",
            targets: ["PetParentApp"]
        )
    ],
    dependencies: [
        // Firebase
        .package(
            url: "https://github.com/firebase/firebase-ios-sdk.git",
            from: "10.20.0"
        )
    ],
    targets: [
        .target(
            name: "PetParentApp",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk")
            ],
            path: "PetParentApp"
        ),
        .testTarget(
            name: "PetParentAppTests",
            dependencies: ["PetParentApp"],
            path: "PetParentAppTests"
        ),
        .testTarget(
            name: "PetParentAppUITests",
            dependencies: ["PetParentApp"],
            path: "PetParentAppUITests"
        )
    ]
)

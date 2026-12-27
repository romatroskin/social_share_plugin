// swift-tools-version: 5.9

import PackageDescription

let package = Package(
  name: "social_share_plugin_ios",
  platforms: [
    .iOS("15.0")
  ],
  products: [
    .library(name: "social-share-plugin-ios", targets: ["social_share_plugin_ios"])
  ],
  dependencies: [
    .package(name: "FlutterFramework", path: "../FlutterFramework"),
    .package(url: "https://github.com/facebook/facebook-ios-sdk", from: "19.0.0"),
  ],
  targets: [
    .target(
      name: "social_share_plugin_ios",
      dependencies: [
        .product(name: "FlutterFramework", package: "FlutterFramework"),
        .product(name: "FacebookCore", package: "facebook-ios-sdk"),
        .product(name: "FacebookShare", package: "facebook-ios-sdk"),
      ]
    )
  ]
)

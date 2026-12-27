Pod::Spec.new do |s|
  s.name             = 'social_share_plugin_ios'
  s.version          = '0.2.0'
  s.summary          = 'An iOS implementation of the social_share_plugin plugin.'
  s.description      = <<-DESC
  Shares images and links to Facebook, Instagram and X from Flutter apps.
                       DESC
  s.homepage         = 'https://github.com/romatroskin/social_share_plugin'
  s.license          = { :type => 'BSD', :file => '../LICENSE' }
  s.author           = 'Roman Matroskin'
  s.source           = { :path => '.' }
  s.source_files     = 'social_share_plugin_ios/Sources/social_share_plugin_ios/**/*.swift'

  s.dependency 'Flutter'
  s.dependency 'FBSDKCoreKit', '~> 19.0'
  s.dependency 'FBSDKShareKit', '~> 19.0'

  s.platform = :ios, '15.0'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end

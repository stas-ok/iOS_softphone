# Uncomment the next line to define a global platform for your project
 platform :ios, '9.0'

target 'softphone' do
  # Comment the next line if you don't want to use dynamic frameworks
  #use_frameworks!

  # Pods for softphone

  pod 'Firebase/Core'
  pod 'Firebase/Performance'
  pod 'Fabric'
  pod 'Crashlytics'
  pod 'CocoaLumberjack'

  post_install do |installer|
      installer.pods_project.targets.each do |target|
          target.build_configurations.each do |config|
              config.build_settings['ALWAYS_EMBED_SWIFT_STANDARD_LIBRARIES'] = 'NO'
          end
      end
  end
end
